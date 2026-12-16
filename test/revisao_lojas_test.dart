// O caminho que o revisor da Apple (e do Google) faz: instalação nova, em
// inglês, num iPhone e num iPad, do menu até a loja, com a loja
// respondendo tudo, nada ou só parte. Rejeições que outros apps do mesmo
// dono já levaram: compras inalcançáveis (2.1(b)), "Restaurar compras"
// escondido (3.1.1) e falta de termos/privacidade na assinatura (3.1.2).
import 'dart:async';
import 'dart:io';

import 'package:capi_termas/l10n/idioma.dart';
import 'package:capi_termas/main.dart';
import 'package:capi_termas/servicos.dart';
import 'package:capi_termas/services/anuncios.dart';
import 'package:capi_termas/services/loja.dart';
import 'package:capi_termas/services/loja_lojas.dart' show LojaDasLojas;
import 'package:capi_termas/services/progresso.dart';
import 'package:capi_termas/ui/tema.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Como a loja responde.
enum _Resposta {
  /// Todos os produtos.
  tudo,

  /// A pergunta pelos produtos nunca volta (rede travada).
  nada,

  /// Responde, mas sem produto nenhum (produtos ainda em revisão).
  vazia,

  /// Só parte dos produtos.
  parte,
}

/// A App Store de mentira.
class _Plataforma extends InAppPurchasePlatform {
  _Plataforma(this.resposta);

  _Resposta resposta;
  final fluxo = StreamController<List<PurchaseDetails>>.broadcast(sync: true);
  var consultas = 0;
  var ativas = <String>[];

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => fluxo.stream;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) {
    consultas++;
    final vem = switch (resposta) {
      _Resposta.tudo => ids,
      _Resposta.nada => null,
      _Resposta.vazia => <String>{},
      _Resposta.parte => {'clube_mensal', 'dicas_5'},
    };
    if (vem == null) return Completer<ProductDetailsResponse>().future;
    return Future.value(
      ProductDetailsResponse(
        productDetails: [
          for (final id in ids.where(vem.contains))
            ProductDetails(
              id: id,
              title: id,
              description: '',
              price: '\$1.99',
              rawPrice: 1.99,
              currencyCode: 'USD',
            ),
        ],
        notFoundIDs: [
          for (final id in ids)
            if (!vem.contains(id)) id,
        ],
      ),
    );
  }

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    fluxo.add([
      for (final (i, id) in ativas.indexed)
        PurchaseDetails(
          purchaseID: '100$i',
          productID: id,
          status: PurchaseStatus.restored,
          transactionDate: '0',
          verificationData: PurchaseVerificationData(
            localVerificationData: '',
            serverVerificationData: 'token-$i',
            source: 'teste',
          ),
        ),
    ]);
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {}
}

/// O botão cujo rótulo começa com [inicio].
Finder _botaoQueComeca(String inicio) => find.byWidgetPredicate(
  (w) => w is BotaoGrande && w.rotulo.startsWith(inicio),
);

const _telas = {'iPhone': Size(390, 844), 'iPad': Size(1024, 1366)};

void main() {
  setUpAll(() {
    // Evita que o primeiro InAppPurchase.instance registre o plugin de
    // verdade, que precisa de um celular.
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    InAppPurchase.instance;
    debugDefaultTargetPlatformOverride = null;
  });

  tearDown(() => Lingua.atual.value = Idioma.pt);

  /// Instalação nova, em inglês, com a loja [plataforma].
  Future<Servicos> abrirApp(
    WidgetTester tester,
    Size tela,
    _Plataforma plataforma, {
    ServicoDeLoja Function(Progresso, GlobalKey<NavigatorState>)? loja,
  }) async {
    tester.view.physicalSize = tela;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    InAppPurchasePlatform.instance = plataforma;
    final fases = Fases.doJson(File('assets/fases.json').readAsStringSync());
    final progresso = await Progresso.carregar();
    final nav = GlobalKey<NavigatorState>();
    final s = Servicos(
      fases: fases,
      progresso: progresso,
      anuncios: AnunciosSimulados(
        navegador: nav,
        politica: PoliticaDeAnuncios(inicioDaSessao: DateTime.now()),
        livreDeAnuncios: () => (semAnuncios: false, clube: false),
      ),
      loja:
          loja?.call(progresso, nav) ??
          LojaDasLojas(
            progresso,
            android: false,
            sincronizarAppStore: () async {},
          ),
      navegador: nav,
    );
    Lingua.atual.value = Idioma.en;
    await tester.pumpWidget(CapiTermasApp(servicos: s));
    await tester.pump(const Duration(milliseconds: 100));
    return s;
  }

  Future<void> passar(WidgetTester tester, Duration tempo) async {
    final fim = tempo.inMilliseconds ~/ 100;
    for (var i = 0; i < fim; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Do menu, um toque: a loja.
  Future<void> irParaALoja(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Shop'));
    await passar(tester, const Duration(milliseconds: 600));
    expect(find.text('CapiFind Club'), findsWidgets);
  }

  BotaoGrande botao(WidgetTester tester, String inicio) {
    final f = find.byWidgetPredicate(
      (w) => w is BotaoGrande && w.rotulo.startsWith(inicio),
    );
    expect(f, findsOneWidget, reason: inicio);
    return tester.widget<BotaoGrande>(f);
  }

  /// Volta a lista ao topo.
  Future<void> topo(WidgetTester tester) async {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 5000));
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Rola a lista, do topo, até [alvo] aparecer.
  Future<void> rolarAte(WidgetTester tester, Finder alvo) async {
    await topo(tester);
    await tester.scrollUntilVisible(
      alvo,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
  }

  /// Os 6 produtos, cada um com botão ativo, os links da assinatura e o
  /// "Restore purchases" sem rolar.
  Future<void> conferirLoja(WidgetTester tester, Size tela) async {
    await topo(tester);
    final restaurar = find.bySemanticsLabel('Restore purchases');
    expect(restaurar, findsOneWidget);
    expect(tester.getRect(restaurar).bottom, lessThan(tela.height));
    expect(botao(tester, 'Restore purchases').aoTocar, isNotNull);

    for (final inicio in [
      'Subscribe to CapiFind Club · monthly',
      'Subscribe to CapiFind Club · yearly',
      'Buy No ads',
      'Buy 5 hints',
      'Buy 20 hints',
      'Buy Helper pack',
    ]) {
      final f = _botaoQueComeca(inicio);
      await rolarAte(tester, f);
      expect(botao(tester, inicio).aoTocar, isNotNull, reason: inicio);
      // Sem preço fixo em reais.
      expect(botao(tester, inicio).rotulo, isNot(contains(r'R$')));
    }
    // Plano, duração e renovação (3.1.2).
    await rolarAte(tester, find.text('Terms of Use'));
    expect(find.text('Monthly plan'), findsOneWidget);
    expect(find.text('Yearly plan'), findsOneWidget);
    expect(find.textContaining('renews automatically'), findsOneWidget);
    expect(find.bySemanticsLabel('Terms of Use'), findsOneWidget);
    expect(find.bySemanticsLabel('Privacy Policy'), findsOneWidget);
    expect(find.bySemanticsLabel('Manage subscription'), findsOneWidget);
  }

  for (final MapEntry(key: nome, value: tela) in _telas.entries) {
    testWidgets('revisor ($nome): a loja respondendo tudo', (tester) async {
      await abrirApp(tester, tela, _Plataforma(_Resposta.tudo));
      await irParaALoja(tester);
      await passar(tester, const Duration(seconds: 1));
      expect(find.text('Connecting to the store…'), findsNothing);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('\$1.99 per month'), findsOneWidget);
      await conferirLoja(tester, tela);
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('revisor ($nome): a loja sem responder', (tester) async {
      final plataforma = _Plataforma(_Resposta.nada);
      await abrirApp(tester, tela, plataforma);
      await irParaALoja(tester);
      // Enquanto espera: "Conectando à loja…", e os produtos já tocáveis.
      expect(find.text('Connecting to the store…'), findsOneWidget);
      expect(find.text('See price'), findsWidgets);
      await conferirLoja(tester, tela);
      // Nada fica carregando para sempre.
      await passar(tester, LojaDasLojas.limiteDaConsulta);
      expect(find.text('Connecting to the store…'), findsNothing);
      expect(find.bySemanticsLabel('Try again'), findsOneWidget);
      await conferirLoja(tester, tela);

      // Tocar num produto pergunta à loja de novo e avisa por cima.
      final antes = plataforma.consultas;
      final dicas = _botaoQueComeca('Buy 5 hints');
      await rolarAte(tester, dicas);
      await tester.tap(dicas);
      await tester.pump(const Duration(milliseconds: 100));
      expect(plataforma.consultas, antes + 1);
      await passar(tester, LojaDasLojas.limiteDaConsulta);
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text(
            'The store didn’t answer. Check your connection and try again.',
          ),
        ),
        findsOneWidget,
      );

      // "Tentar de novo" também pergunta; desta vez a loja responde.
      plataforma.resposta = _Resposta.tudo;
      await topo(tester);
      await tester.tap(find.bySemanticsLabel('Try again'));
      await passar(tester, const Duration(seconds: 1));
      expect(find.bySemanticsLabel('Try again'), findsNothing);
      expect(find.text('\$1.99 per month'), findsOneWidget);
      await passar(tester, const Duration(seconds: 5));
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('revisor ($nome): a loja responde sem produtos', (
      tester,
    ) async {
      final plataforma = _Plataforma(_Resposta.vazia);
      await abrirApp(tester, tela, plataforma);
      await irParaALoja(tester);
      await passar(tester, const Duration(seconds: 1));
      expect(find.bySemanticsLabel('Try again'), findsOneWidget);
      await conferirLoja(tester, tela);
      final antes = plataforma.consultas;
      final semAnuncios = _botaoQueComeca('Buy No ads');
      await rolarAte(tester, semAnuncios);
      await tester.tap(semAnuncios);
      await passar(tester, const Duration(seconds: 1));
      expect(plataforma.consultas, antes + 1);
      expect(
        find.text(
          'The store didn’t answer. Check your connection and try again.',
        ),
        findsWidgets,
      );
      await passar(tester, const Duration(seconds: 5));
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('revisor ($nome): a loja responde só parte', (tester) async {
      await abrirApp(tester, tela, _Plataforma(_Resposta.parte));
      await irParaALoja(tester);
      await passar(tester, const Duration(seconds: 1));
      expect(find.text('\$1.99 per month'), findsOneWidget);
      expect(find.bySemanticsLabel('Try again'), findsOneWidget);
      await conferirLoja(tester, tela);
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('revisor ($nome): sócio do Clube ainda vê os dois planos', (
      tester,
    ) async {
      final plataforma = _Plataforma(_Resposta.tudo)..ativas = ['clube_anual'];
      final s = await abrirApp(tester, tela, plataforma);
      await irParaALoja(tester);
      await passar(tester, const Duration(seconds: 1));
      expect(s.progresso.clube, isTrue);
      expect(
        find.text('You’re already in the club. Happy hunting!'),
        findsOneWidget,
      );
      // O anual (o que ele assina) marcado; o mensal ainda à venda.
      expect(
        find.bySemanticsLabel('CapiFind Club · yearly, your current plan'),
        findsOneWidget,
      );
      expect(find.text('Your current plan'), findsOneWidget);
      expect(
        botao(tester, 'Subscribe to CapiFind Club · monthly').aoTocar,
        isNotNull,
      );
      expect(find.bySemanticsLabel('Manage subscription'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }

  testWidgets('sócio sem plano conhecido: selo do Clube e os dois planos', (
    tester,
  ) async {
    final s = await abrirApp(
      tester,
      _telas['iPhone']!,
      _Plataforma(_Resposta.tudo),
      loja: (p, nav) => LojaSimulada(navegador: nav, progresso: p),
    );
    s.progresso.definirClube(true);
    await irParaALoja(tester);
    expect(
      find.text('You’re already in the club. Happy hunting!'),
      findsOneWidget,
    );
    expect(
      botao(tester, 'Subscribe to CapiFind Club · monthly').aoTocar,
      isNotNull,
    );
    expect(
      botao(tester, 'Subscribe to CapiFind Club · yearly').aoTocar,
      isNotNull,
    );
    // A loja simulada mantém os preços de referência.
    expect(find.text(r'R$ 9,90 per month'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
