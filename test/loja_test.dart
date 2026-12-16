import 'dart:async';
import 'dart:io';

import 'package:capi_termas/core/ajudas.dart';
import 'package:capi_termas/servicos.dart';
import 'package:capi_termas/services/anuncios.dart';
import 'package:capi_termas/services/loja.dart';
import 'package:capi_termas/services/loja_lojas.dart' show LojaDasLojas;
import 'package:capi_termas/services/loja_plataforma.dart';
import 'package:capi_termas/services/progresso.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../tool/verificar_ids.dart' as verificar;

/// Uma compra como a loja a informa.
PurchaseDetails _compra(
  String produto, {
  String id = 'GPA.1',
  PurchaseStatus status = PurchaseStatus.purchased,
}) => PurchaseDetails(
  purchaseID: id,
  productID: produto,
  status: status,
  transactionDate: '0',
  verificationData: PurchaseVerificationData(
    localVerificationData: '',
    serverVerificationData: 'token-$id',
    source: 'teste',
  ),
)..pendingCompletePurchase = status != PurchaseStatus.pending;

/// A loja de mentira (Google Play ou App Store).
class _Plataforma extends InAppPurchasePlatform {
  final fluxo = StreamController<List<PurchaseDetails>>.broadcast(sync: true);

  /// O que a loja responde ao comprar (null = nada no fluxo).
  PurchaseDetails Function(String id)? aoComprar;

  /// Compras em vigor (o que volta ao restaurar).
  var ativas = <PurchaseDetails>[];
  var produtosQueVem = {for (final p in catalogo) p.id};
  bool semConexao = false;
  final concluidas = <String>[];

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => fluxo.stream;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) async =>
      ProductDetailsResponse(
        productDetails: [
          for (final id in ids.where(produtosQueVem.contains))
            ProductDetails(
              id: id,
              title: id,
              description: '',
              price: 'US\$ 1.99',
              rawPrice: 1.99,
              currencyCode: 'USD',
            ),
        ],
        notFoundIDs: [
          for (final id in ids)
            if (!produtosQueVem.contains(id)) id,
        ],
      );

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    if (semConexao) throw Exception('sem conexão');
    fluxo.add([
      for (final c in ativas)
        _compra(
          c.productID,
          id: c.purchaseID!,
          status: PurchaseStatus.restored,
        ),
    ]);
  }

  Future<bool> _comprar(PurchaseParam p) async {
    final r = aoComprar?.call(p.productDetails.id);
    if (r != null) scheduleMicrotask(() => fluxo.add([r]));
    return true;
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) =>
      _comprar(purchaseParam);

  @override
  Future<bool> buyConsumable({
    required PurchaseParam purchaseParam,
    bool autoConsume = true,
  }) => _comprar(purchaseParam);

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {
    concluidas.add(purchase.purchaseID!);
  }
}

class _Adicao extends Fake implements InAppPurchaseAndroidPlatformAddition {
  _Adicao(this.progresso);
  final Progresso progresso;
  final consumidas = <String>[];
  final dicasAoConsumir = <int>[];

  @override
  Future<BillingResultWrapper> consumePurchase(PurchaseDetails purchase) async {
    consumidas.add(purchase.purchaseID!);
    dicasAoConsumir.add(progresso.dicas);
    return const BillingResultWrapper(responseCode: BillingResponse.ok);
  }
}

void main() {
  late Progresso progresso;
  late _Plataforma loja;
  late _Adicao adicao;
  late DateTime agora;

  setUpAll(() {
    // Evita que o primeiro InAppPurchase.instance registre o plugin de
    // verdade, que precisa de um celular.
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    InAppPurchase.instance;
    debugDefaultTargetPlatformOverride = null;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({'versao_compras': 2});
    agora = DateTime(2026, 12, 9, 10);
    progresso = await Progresso.carregar(relogio: () => agora);
    loja = _Plataforma();
    InAppPurchasePlatform.instance = loja;
    adicao = _Adicao(progresso);
    InAppPurchasePlatformAddition.instance = adicao;
  });

  Future<LojaDasLojas> abrir({bool android = true}) async {
    final l = LojaDasLojas(
      progresso,
      android: android,
      sincronizarAppStore: () async {},
    );
    await l.iniciar();
    await pumpEventQueue();
    return l;
  }

  test('mostra o preço que a loja devolve; o do código é só reserva', () async {
    loja.produtosQueVem = {'dicas_5'};
    final l = await abrir();
    expect(l.preco(produtoPorId('dicas_5')), 'US\$ 1.99');
    expect(l.temProduto('dicas_5'), isTrue);
    // Produto que a loja não devolveu: sem preço (a tela mostra "Ver
    // preço", nunca o valor fixo em reais) e indisponível.
    expect(l.preco(produtoPorId('sem_anuncios')), isNull);
    expect(l.temProduto('sem_anuncios'), isFalse);
    expect(await l.comprar('sem_anuncios'), ResultadoCompra.indisponivel);
    expect(progresso.semAnuncios, isFalse);
  });

  test('compra confirmada entrega e conclui na loja', () async {
    final l = await abrir();
    loja.aoComprar = (id) => _compra(id, id: 'GPA.7');
    expect(await l.comprar('sem_anuncios'), ResultadoCompra.ok);
    expect(progresso.semAnuncios, isTrue);
    expect(loja.concluidas, ['GPA.7']);
  });

  test('compra cancelada, com erro ou pendente não entrega', () async {
    final l = await abrir();
    loja.aoComprar = (id) => _compra(id, status: PurchaseStatus.canceled);
    expect(await l.comprar('sem_anuncios'), ResultadoCompra.cancelada);
    loja.aoComprar = (id) => _compra(id, status: PurchaseStatus.error);
    expect(await l.comprar('clube_mensal'), ResultadoCompra.erro);
    loja.aoComprar = (id) => _compra(id, status: PurchaseStatus.pending);
    expect(await l.comprar('dicas_5'), ResultadoCompra.pendente);
    expect(progresso.semAnuncios, isFalse);
    expect(progresso.clube, isFalse);
    expect(progresso.dicas, Progresso.dicasIniciais);
    expect(adicao.consumidas, isEmpty);
  });

  test('cancelada no Google Play (aviso sem produto) não entrega', () async {
    final l = await abrir();
    loja.aoComprar = (_) => _compra('', status: PurchaseStatus.canceled);
    expect(await l.comprar('dicas_20'), ResultadoCompra.cancelada);
    expect(progresso.dicas, Progresso.dicasIniciais);
  });

  test('consumível soma dicas uma vez só e é consumido depois', () async {
    final l = await abrir();
    loja.aoComprar = (id) => _compra(id, id: 'GPA.20');
    expect(await l.comprar('dicas_20'), ResultadoCompra.ok);
    expect(progresso.dicas, Progresso.dicasIniciais + 20);
    // Consumido no Android só depois de entregue.
    expect(adicao.consumidas, ['GPA.20']);
    expect(adicao.dicasAoConsumir, [Progresso.dicasIniciais + 20]);
    // A mesma compra avisada de novo (o jogo fechou antes de consumir) não
    // dá dicas outra vez.
    loja.fluxo.add([_compra('dicas_20', id: 'GPA.20')]);
    await pumpEventQueue();
    expect(progresso.dicas, Progresso.dicasIniciais + 20);
    // Outra compra soma.
    loja.aoComprar = (id) => _compra(id, id: 'GPA.21');
    expect(await l.comprar('dicas_5'), ResultadoCompra.ok);
    expect(progresso.dicas, Progresso.dicasIniciais + 25);
  });

  test('pacote de ajudas: 5 de cada, uma vez por compra', () async {
    final l = await abrir();
    loja.aoComprar = (id) => _compra(id, id: 'GPA.30');
    expect(await l.comprar('ajudas_5'), ResultadoCompra.ok);
    // A mesma compra avisada outra vez não soma.
    loja.fluxo.add([_compra('ajudas_5', id: 'GPA.30')]);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    for (final a in Ajuda.values) {
      expect(progresso.ajudas[a], a.inicial + 5);
    }
    expect(progresso.dicas, Progresso.dicasIniciais);
    expect(adicao.consumidas, isNotEmpty);
  });

  test('no iPhone o consumível é concluído (o StoreKit consome)', () async {
    final l = await abrir(android: false);
    loja.aoComprar = (id) => _compra(id, id: '2000');
    expect(await l.comprar('dicas_5'), ResultadoCompra.ok);
    expect(progresso.dicas, Progresso.dicasIniciais + 5);
    expect(adicao.consumidas, isEmpty);
    expect(loja.concluidas, ['2000']);
  });

  test('restaurar devolve o "Sem anúncios"', () async {
    final l = await abrir(android: false);
    expect(progresso.semAnuncios, isFalse);
    loja.ativas = [_compra('sem_anuncios', id: '1000')];
    expect(await l.restaurarCompras(), 1);
    expect(progresso.semAnuncios, isTrue);
  });

  test('restaurar sem conexão avisa (null) e não mexe em nada', () async {
    final l = await abrir();
    loja.semConexao = true;
    expect(await l.restaurarCompras(), isNull);
  });

  test(
    'assinatura ativa ao abrir o app liga o clube e desliga os anúncios',
    () async {
      loja.ativas = [_compra('clube_anual', id: 'GPA.9')];
      await abrir();
      expect(progresso.clube, isTrue);

      // O intersticial não aparece para o clube, mesmo com tudo liberado.
      final nav = GlobalKey<NavigatorState>();
      var mostrados = 0;
      final anuncios = AnunciosReais(
        entrega: _EntregaQueConta(() => mostrados++),
        navegador: nav,
        politica: PoliticaDeAnuncios(
          inicioDaSessao: agora.subtract(const Duration(hours: 1)),
        ),
        livreDeAnuncios: () =>
            (semAnuncios: progresso.semAnuncios, clube: progresso.clube),
        relogio: () => agora,
      );
      await anuncios.talvezMostrarIntersticial(30);
      expect(mostrados, 0);
      progresso.encerrarClube();
      await anuncios.talvezMostrarIntersticial(30);
      expect(mostrados, 1);
    },
  );

  test('assinatura que a loja não traz mais encerra o clube', () async {
    loja.ativas = [_compra('clube_mensal', id: 'GPA.3')];
    await abrir();
    expect(progresso.clube, isTrue);
    // Venceu ou foi cancelada: a loja respondeu sem ela.
    loja.ativas = [];
    await abrir();
    expect(progresso.clube, isFalse);
  });

  test('sem conexão, o clube vale até a tolerância e depois acaba', () async {
    loja.ativas = [_compra('clube_mensal', id: 'GPA.3')];
    await abrir();
    loja.semConexao = true;
    agora = agora.add(toleranciaDoClube - const Duration(hours: 1));
    await abrir();
    expect(progresso.clube, isTrue);
    agora = agora.add(const Duration(hours: 2));
    expect(progresso.clube, isFalse);
  });

  test('o que a loja simulada "vendeu" na 0.1.x não vale mais', () async {
    SharedPreferences.setMockInitialValues({
      'sem_anuncios': true,
      'clube': true,
      'dicas': 7,
    });
    final p = await Progresso.carregar();
    expect(p.semAnuncios, isFalse);
    expect(p.clube, isFalse);
    expect(p.dicas, 7);
  });

  test('fora dos celulares não há loja de verdade', () {
    expect(criarLojaDasLojas(progresso), isNull);
  });

  test('a versão nas configurações é a do pubspec', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('version: $versaoDoJogo+'));
  });

  test(
    'verificar_ids passa com os IDs de verdade e lista cada um que falta',
    () {
      // O repositório já tem os IDs do CapiFind! no AdMob.
      expect(verificar.pendencias(Directory.current.path), isEmpty);

      // Uma cópia com marcadores e IDs de teste acusa cada pendência.
      final tmp = Directory.systemTemp.createTempSync('capifind_ids');
      addTearDown(() => tmp.deleteSync(recursive: true));
      void copiar(String caminho, String Function(String) trocar) {
        final f = File('${tmp.path}/$caminho')..createSync(recursive: true);
        f.writeAsStringSync(trocar(File(caminho).readAsStringSync()));
      }

      copiar(
        'lib/services/config_anuncios.dart',
        (s) => s
            .replaceAll("editor/8855757546", "editor/TODO_PREMIADO_ANDROID")
            .replaceAll("editor/4916512536", "editor/TODO_INTERSTICIAL_ANDROID")
            .replaceAll("editor/8400461976", "editor/TODO_PREMIADO_IOS")
            .replaceAll("editor/9570073417", "editor/TODO_INTERSTICIAL_IOS"),
      );
      copiar(
        'android/app/src/main/AndroidManifest.xml',
        (s) => s.replaceAll(
          'ca-app-pub-2477171262502738~5237570021',
          'ca-app-pub-3940256099942544~3347511713',
        ),
      );
      copiar(
        'ios/Runner/Info.plist',
        (s) => s.replaceAll(
          'ca-app-pub-2477171262502738~6421165890',
          'ca-app-pub-3940256099942544~1458002511',
        ),
      );
      copiar('web/app-ads.txt', (s) => s);
      final falta = verificar.pendencias(tmp.path);
      expect(falta.where((f) => f.contains('TODO')), hasLength(4));
      expect(falta.where((f) => f.contains('ID de teste')), hasLength(2));
      expect(falta, hasLength(6));
    },
  );
}

class _EntregaQueConta implements EntregaDeAnuncios {
  _EntregaQueConta(this.aoMostrar);
  final void Function() aoMostrar;

  @override
  Future<void> iniciar() async {}
  @override
  bool get opcoesDePrivacidade => false;
  @override
  Future<void> mostrarOpcoesDePrivacidade() async {}
  @override
  bool get premiadoPronto => true;
  @override
  Future<void> esperarPremiado(Duration limite) async {}
  @override
  Future<ResultadoDoPremiado> mostrarPremiado() async =>
      ResultadoDoPremiado.assistiu;
  @override
  bool get intersticialPronto => true;
  @override
  Future<bool> mostrarIntersticial() async {
    aoMostrar();
    return true;
  }
}
