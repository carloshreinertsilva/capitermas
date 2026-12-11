import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';

import 'loja.dart';
import 'progresso.dart';

ServicoDeLoja? criarLojaDasLojas(Progresso progresso) =>
    Platform.isAndroid || Platform.isIOS ? LojaDasLojas(progresso) : null;

/// Google Play Billing no Android e StoreKit 2 no iPhone, pelo
/// `in_app_purchase` e com os mesmos ids de produto (desenho do CapiBlocks).
///
/// * As compras chegam pelo fluxo de compras (`purchaseStream`): as novas,
///   as que a loja aprovou com o jogo fechado e as que voltam ao restaurar.
///   Nada é entregue sem a loja dizer "comprado".
/// * Consumíveis: no Android são consumidos **depois** de entregues; no
///   iPhone o StoreKit consome sozinho e a compra é concluída.
/// * Não há servidor: a assinatura é conferida a cada abertura perguntando
///   à loja pelas compras ativas (`restorePurchases`: no Android a consulta
///   de compras do Play, que só traz assinaturas em vigor; no iPhone
///   `Transaction.currentEntitlements`). Se a loja respondeu e o clube não
///   veio, ele acaba. Sem resposta (sem internet), vale o prazo guardado
///   ([toleranciaDoClube]). Veja docs/compras.md.
class LojaDasLojas extends ServicoDeLoja {
  LojaDasLojas(
    this.progresso, {
    @visibleForTesting bool? android,
    @visibleForTesting Future<void> Function()? sincronizarAppStore,
  }) : _android = android ?? Platform.isAndroid,
       _sincronizar = sincronizarAppStore;

  final Progresso progresso;
  final bool _android;
  final Future<void> Function()? _sincronizar;

  /// Quanto esperar a resposta da App Store depois que a folha de compra
  /// fechou, antes de dar a compra por falha.
  static const esperaAppStore = Duration(seconds: 20);

  /// Quanto a tela espera a loja responder pelos produtos antes de sair do
  /// "Conectando à loja…" e avisar que ela não respondeu. Nada fica
  /// carregando para sempre.
  static const limiteDaConsulta = Duration(seconds: 20);

  final _iap = InAppPurchase.instance;
  final _detalhes = <String, ProductDetails>{};
  final _esperando = <String, Completer<ResultadoCompra>>{};
  final _limites = <String, Timer>{};
  StreamSubscription<List<PurchaseDetails>>? _assinatura;
  Future<void> _fila = Future.value();
  Future<void>? _consulta;
  Future<int?>? _conferindo;
  bool _conferida = false;
  String? _plano;

  /// Produtos não consumíveis e assinaturas que vieram numa conferência
  /// (null fora dela).
  Set<String>? _vistos;

  bool get _completa => catalogo.every((p) => _detalhes.containsKey(p.id));

  @override
  bool get carregando => _consulta != null;

  @override
  bool temProduto(String id) => _detalhes.containsKey(id);

  /// Sem resposta da loja, null: a tela mostra "Ver preço", nunca um valor
  /// fixo em reais.
  @override
  String? preco(Produto produto) => _detalhes[produto.id]?.price;

  @override
  String? get planoAtivo => progresso.clube ? _plano : null;

  /// A loja pode não responder na abertura (sem conexão): a tela da loja
  /// pergunta de novo ao abrir, no "Tentar de novo" e ao tocar num produto
  /// que não veio. Uma pergunta por vez, e a espera acaba em
  /// [limiteDaConsulta] mesmo que a loja não responda (o que ela trouxer
  /// depois ainda vale: [_consultar] avisa a tela ao terminar).
  @override
  Future<void> iniciar() {
    if (_completa && _conferida) return Future.value();
    return _consulta ??= _consultar()
        .timeout(limiteDaConsulta, onTimeout: () {})
        .whenComplete(() {
          _consulta = null;
          notifyListeners();
        });
  }

  Future<void> _consultar() async {
    notifyListeners();
    _assinatura ??= _iap.purchaseStream.listen(
      // Uma lista por vez: dois avisos da mesma compra ao mesmo tempo
      // achariam os dois que ela não foi entregue.
      (compras) => _fila = _fila.then((_) => _recebidas(compras)),
      onError: (Object _) {},
    );
    try {
      if (!await _iap.isAvailable()) return;
      if (!_completa) {
        final resposta = await _iap.queryProductDetails({
          for (final p in catalogo) p.id,
        });
        for (final d in resposta.productDetails) {
          final atual = _detalhes[d.id];
          if (atual == null || (_planoBase(d) && !_planoBase(atual))) {
            _detalhes[d.id] = d;
          }
        }
        // Os preços aparecem já, sem esperar a conferência das compras.
        notifyListeners();
      }
      if (!_conferida) _conferida = await _conferir() != null;
    } catch (_) {
      // Fica como está; a loja pergunta de novo ao abrir.
    } finally {
      notifyListeners();
    }
  }

  /// No Google Play, uma assinatura vem uma vez por plano e oferta; o
  /// preço mostrado e comprado é o do plano básico (sem oferta).
  static bool _planoBase(ProductDetails d) {
    if (d is! GooglePlayProductDetails) return false;
    final i = d.subscriptionIndex;
    final ofertas = d.productDetails.subscriptionOfferDetails;
    if (i == null || ofertas == null) return false;
    return ofertas[i].offerId == null;
  }

  /// Pergunta à loja pelas compras em vigor, entrega o que faltar e encerra
  /// o clube se a assinatura não veio. Devolve quantos produtos não
  /// consumíveis e assinaturas vieram, ou null se a loja não respondeu.
  /// Uma conferência por vez (uma consulta que passou do tempo limite pode
  /// ainda estar conferindo quando a tela pergunta de novo).
  Future<int?> _conferir() =>
      _conferindo ??= _conferirAgora().whenComplete(() => _conferindo = null);

  Future<int?> _conferirAgora() async {
    final vistos = _vistos = <String>{};
    try {
      await _iap.restorePurchases();
      // As compras restauradas chegam pelo fluxo logo depois.
      await Future<void>.delayed(const Duration(milliseconds: 300));
      Future<void> fila;
      do {
        fila = _fila;
        await fila;
      } while (!identical(fila, _fila));
      final clube = catalogo.any((p) => p.assinatura && vistos.contains(p.id));
      if (!clube) {
        progresso.encerrarClube();
        _plano = null;
      }
      return vistos.length;
    } catch (_) {
      return null;
    } finally {
      _vistos = null;
    }
  }

  @override
  Future<ResultadoCompra> comprar(String id) async {
    final produto = produtoOuNulo(id);
    if (produto == null) return ResultadoCompra.indisponivel;
    if (!_detalhes.containsKey(id)) await iniciar();
    final detalhes = _detalhes[id];
    if (detalhes == null) return ResultadoCompra.indisponivel;
    final anterior = _esperando[id];
    if (anterior != null && !anterior.isCompleted) return anterior.future;
    final espera = _esperando[id] = Completer<ResultadoCompra>();
    final param = PurchaseParam(productDetails: detalhes);
    try {
      // No Android, consumimos depois de entregar (o automático do plugin
      // consome antes). O StoreKit exige o automático.
      final iniciou = produto.consumivel
          ? await _iap.buyConsumable(
              purchaseParam: param,
              autoConsume: !_android,
            )
          : await _iap.buyNonConsumable(purchaseParam: param);
      if (!iniciou) {
        _terminar(id, ResultadoCompra.erro);
      } else if (!_android && !espera.isCompleted) {
        // No StoreKit 2 a compra já acabou quando o buy volta, e a resposta
        // já está no fluxo. Se ela nunca vier, o botão não fica girando.
        _limites[id]?.cancel();
        _limites[id] = Timer(esperaAppStore, () {
          if (identical(_esperando[id], espera)) {
            _terminar(id, ResultadoCompra.erro);
          }
        });
      }
    } catch (_) {
      _terminar(id, ResultadoCompra.erro);
    }
    return espera.future;
  }

  /// No iPhone, pergunta antes à App Store (AppStore.sync, que pode pedir a
  /// senha do Apple ID): traz as compras da conta, não só as que o
  /// aparelho lembra. É o que a revisão da Apple espera (diretriz 3.1.1).
  @override
  Future<int?> restaurarCompras() async {
    try {
      if (_assinatura == null) await iniciar();
      if (!_android) {
        await (_sincronizar ??
            () => _iap
                .getPlatformAddition<InAppPurchaseStoreKitPlatformAddition>()
                .sync())();
      }
    } catch (_) {
      return null;
    }
    // Uma conferência que já estava andando começou antes da sincronização:
    // espera ela e confere de novo.
    await _conferindo;
    final n = await _conferir();
    if (n != null) _conferida = true;
    notifyListeners();
    return n;
  }

  Future<void> _recebidas(List<PurchaseDetails> compras) async {
    for (final compra in compras) {
      try {
        await _processar(compra);
      } catch (_) {
        // Não foi confirmada à loja: volta na próxima consulta.
        _terminar(compra.productID, ResultadoCompra.erro);
      }
    }
    notifyListeners();
  }

  /// No Android, restaurar diz "restaurada" até para um Pix ainda não pago:
  /// quem diz a verdade é o estado da própria compra.
  static bool _aindaPendente(PurchaseDetails compra) =>
      compra.status == PurchaseStatus.pending ||
      (compra is GooglePlayPurchaseDetails &&
          compra.billingClientPurchase.purchaseState ==
              PurchaseStateWrapper.pending);

  Future<void> _processar(PurchaseDetails compra) async {
    final id = compra.productID;
    if (id.isEmpty) {
      // Quando a resposta do Google Play não traz compra (cancelada, item
      // já comprado...), o plugin avisa sem produto. A loja vende uma coisa
      // por vez: o aviso é de quem está esperando. Nada a entregar.
      _terminarTodas(
        compra.status == PurchaseStatus.canceled
            ? ResultadoCompra.cancelada
            : ResultadoCompra.erro,
      );
      return;
    }
    if (_aindaPendente(compra)) {
      _terminar(id, ResultadoCompra.pendente);
      return;
    }
    switch (compra.status) {
      case PurchaseStatus.purchased || PurchaseStatus.restored:
        final produto = produtoOuNulo(id);
        if (produto != null) {
          if (!produto.consumivel) _vistos?.add(id);
          if (produto.assinatura) _plano = id;
          entregarProduto(progresso, produto, compraId: _idDaCompra(compra));
        }
        _terminar(id, ResultadoCompra.ok);
        await _confirmar(compra, produto);
      case PurchaseStatus.canceled:
        _terminar(id, ResultadoCompra.cancelada);
        await _encerrar(compra);
      case PurchaseStatus.error:
        _terminar(id, ResultadoCompra.erro);
        await _encerrar(compra);
      case PurchaseStatus.pending:
        break;
    }
  }

  /// Uma compra pode vir sem número de pedido no Android (código
  /// promocional): o token é único lá. No iPhone o StoreKit sempre dá o id
  /// da transação.
  static String _idDaCompra(PurchaseDetails compra) {
    final id = compra.purchaseID;
    if (id != null && id.isNotEmpty) return id;
    return compra.verificationData.serverVerificationData;
  }

  /// Avisa a loja que foi entregue; sem isso o Google Play devolve o
  /// dinheiro em alguns dias.
  Future<void> _confirmar(PurchaseDetails compra, Produto? produto) async {
    if (_android && (produto?.consumivel ?? false)) {
      // Consumir também confirma, e deixa comprar de novo.
      await _iap
          .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
          .consumePurchase(compra);
      return;
    }
    await _encerrar(compra);
  }

  Future<void> _encerrar(PurchaseDetails compra) async {
    if (compra.pendingCompletePurchase) await _iap.completePurchase(compra);
  }

  void _terminar(String id, ResultadoCompra resultado) {
    _limites.remove(id)?.cancel();
    final espera = _esperando.remove(id);
    if (espera != null && !espera.isCompleted) espera.complete(resultado);
  }

  void _terminarTodas(ResultadoCompra resultado) {
    for (final id in _esperando.keys.toList()) {
      _terminar(id, resultado);
    }
  }

  @override
  void dispose() {
    _assinatura?.cancel();
    for (final t in _limites.values) {
      t.cancel();
    }
    super.dispose();
  }
}
