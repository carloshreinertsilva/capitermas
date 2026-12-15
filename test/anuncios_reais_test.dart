import 'package:capi_termas/services/admob.dart';
import 'package:capi_termas/services/anuncios.dart';
import 'package:capi_termas/services/config_anuncios.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// O SDK de mentira: diz o que tem carregado e conta o que mostrou.
class _EntregaFalsa implements EntregaDeAnuncios {
  bool temPremiado = true;
  bool temIntersticial = true;
  ResultadoDoPremiado resultado = ResultadoDoPremiado.assistiu;
  int premiados = 0;
  int intersticiais = 0;
  int pedidosDeIntersticial = 0;
  int esperas = 0;

  @override
  Future<void> iniciar() async {}

  @override
  bool get opcoesDePrivacidade => false;

  @override
  Future<void> mostrarOpcoesDePrivacidade() async {}

  @override
  bool get premiadoPronto => temPremiado;

  @override
  Future<void> esperarPremiado(Duration limite) async => esperas++;

  @override
  Future<ResultadoDoPremiado> mostrarPremiado() async {
    premiados++;
    return resultado;
  }

  @override
  bool get intersticialPronto => temIntersticial;

  @override
  Future<bool> mostrarIntersticial() async {
    pedidosDeIntersticial++;
    if (!temIntersticial) return false;
    intersticiais++;
    return true;
  }
}

void main() {
  final inicio = DateTime(2026, 12, 9, 10);
  late DateTime agora;
  late _EntregaFalsa entrega;
  late PoliticaDeAnuncios politica;
  late ({bool semAnuncios, bool clube}) livre;
  late GlobalKey<NavigatorState> nav;
  late AnunciosReais anuncios;

  setUp(() {
    agora = inicio;
    entrega = _EntregaFalsa();
    politica = PoliticaDeAnuncios(inicioDaSessao: inicio);
    livre = (semAnuncios: false, clube: false);
    nav = GlobalKey<NavigatorState>();
    anuncios = AnunciosReais(
      entrega: entrega,
      navegador: nav,
      politica: politica,
      livreDeAnuncios: () => livre,
      relogio: () => agora,
    );
  });

  Future<void> montar(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      navigatorKey: nav,
      home: const Scaffold(body: SizedBox()),
    ),
  );

  group('a política continua valendo com a entrega de verdade', () {
    test('nada antes da fase 6 nem nos primeiros 5 minutos', () async {
      agora = inicio.add(const Duration(minutes: 10));
      await anuncios.talvezMostrarIntersticial(5);
      expect(entrega.intersticiais, 0);

      agora = inicio.add(const Duration(minutes: 4));
      await anuncios.talvezMostrarIntersticial(8);
      expect(entrega.intersticiais, 0);

      agora = inicio.add(const Duration(minutes: 5));
      await anuncios.talvezMostrarIntersticial(8);
      expect(entrega.intersticiais, 1);
    });

    test('6 minutos entre anúncios de tela cheia', () async {
      agora = inicio.add(const Duration(minutes: 6));
      await anuncios.talvezMostrarIntersticial(6);
      expect(entrega.intersticiais, 1);
      agora = agora.add(const Duration(minutes: 5, seconds: 59));
      await anuncios.talvezMostrarIntersticial(7);
      expect(entrega.intersticiais, 1);
      agora = agora.add(const Duration(seconds: 1));
      await anuncios.talvezMostrarIntersticial(8);
      expect(entrega.intersticiais, 2);
    });

    test('nunca para quem comprou sem anúncios ou é do clube', () async {
      agora = inicio.add(const Duration(hours: 1));
      livre = (semAnuncios: true, clube: false);
      await anuncios.talvezMostrarIntersticial(20);
      livre = (semAnuncios: false, clube: true);
      await anuncios.talvezMostrarIntersticial(20);
      expect(entrega.intersticiais, 0);
    });

    test(
      'intersticial sem preenchimento não aparece nem zera o relógio',
      () async {
        agora = inicio.add(const Duration(minutes: 10));
        entrega.temIntersticial = false;
        await anuncios.talvezMostrarIntersticial(10);
        expect(entrega.intersticiais, 0);
        expect(politica.ultimoTelaCheia, isNull);
        // O próximo, já carregado, pode aparecer logo.
        entrega.temIntersticial = true;
        await anuncios.talvezMostrarIntersticial(11);
        expect(entrega.intersticiais, 1);
      },
    );
  });

  test('sem intersticial carregado, a música não é pausada à toa', () async {
    // "Próxima fase" sem internet: nada abre em tela cheia. Avisar a música
    // (pausa e volta no mesmo instante) a deixava muda pelo resto da fase.
    final avisos = <bool>[];
    anuncios.aoTelaCheia = avisos.add;
    agora = inicio.add(const Duration(minutes: 10));
    entrega.temIntersticial = false;
    await anuncios.talvezMostrarIntersticial(10);
    expect(avisos, isEmpty);
    // A entrega ainda é chamada, para pedir outro para a próxima vez.
    expect(entrega.pedidosDeIntersticial, 1);
    // Com um carregado, a música abaixa e volta em torno do anúncio.
    entrega.temIntersticial = true;
    await anuncios.talvezMostrarIntersticial(11);
    expect(avisos, [true, false]);
    expect(entrega.intersticiais, 1);
  });

  testWidgets('premiado assistido até o fim dá a recompensa e zera o relógio', (
    tester,
  ) async {
    await montar(tester);
    expect(await anuncios.mostrarPremiado(), isTrue);
    expect(politica.ultimoTelaCheia, agora);
  });

  testWidgets('premiado fechado antes do fim não dá a recompensa', (
    tester,
  ) async {
    await montar(tester);
    entrega.resultado = ResultadoDoPremiado.fechou;
    expect(await anuncios.mostrarPremiado(), isFalse);
  });

  testWidgets('premiado sem preenchimento: avisa e não entrega', (
    tester,
  ) async {
    await montar(tester);
    entrega.temPremiado = false;
    late bool ganhou;
    await tester.runAsync(() async {
      ganhou = await anuncios.mostrarPremiado();
    });
    await tester.pump();
    expect(ganhou, isFalse);
    expect(entrega.esperas, 1);
    expect(entrega.premiados, 0);
    expect(politica.ultimoTelaCheia, isNull);
    expect(
      find.text('Nenhum vídeo disponível agora. Tente de novo daqui a pouco.'),
      findsOneWidget,
    );
    // A rodinha de espera já fechou.
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('premiado que falha ao abrir também avisa e não entrega', (
    tester,
  ) async {
    await montar(tester);
    entrega.resultado = ResultadoDoPremiado.falhou;
    expect(await anuncios.mostrarPremiado(), isFalse);
    await tester.pump();
    expect(
      find.text('Nenhum vídeo disponível agora. Tente de novo daqui a pouco.'),
      findsOneWidget,
    );
  });

  test(
    'site sem anúncios: nenhum intersticial, recompensa sem vídeo',
    () async {
      final off = AnunciosDesligados();
      expect(off.temVideos, isFalse);
      expect(await off.mostrarPremiado(), isTrue);
    },
  );

  group('IDs', () {
    test('depuração usa os blocos de teste do Google', () {
      expect(ConfigDeAnuncios.usarTeste, isTrue);
      expect(ConfigDeAnuncios.ativo, isTrue);
      expect(ConfigDeAnuncios.premiado, ConfigDeAnuncios.testePremiadoAndroid);
      expect(
        ConfigDeAnuncios.intersticial,
        ConfigDeAnuncios.testeIntersticialAndroid,
      );
    });

    test('iPhone tem os seus blocos de teste', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        expect(ConfigDeAnuncios.premiado, ConfigDeAnuncios.testePremiadoIos);
        expect(
          ConfigDeAnuncios.intersticial,
          ConfigDeAnuncios.testeIntersticialIos,
        );
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    test('os blocos de produção são do editor da CHS TECH', () {
      for (final id in [
        ConfigDeAnuncios.premiadoAndroid,
        ConfigDeAnuncios.intersticialAndroid,
        ConfigDeAnuncios.premiadoIos,
        ConfigDeAnuncios.intersticialIos,
      ]) {
        expect(id, startsWith('ca-app-pub-2477171262502738/'));
      }
    });

    test('o AdMob só roda nos celulares', () {
      expect(criarEntregaAdMob(), isNull);
    });
  });
}
