import 'dart:async';
import 'dart:io';

import 'package:capi_termas/main.dart';
import 'package:capi_termas/screens/jogo.dart';
import 'package:capi_termas/servicos.dart';
import 'package:capi_termas/services/anuncios.dart';
import 'package:capi_termas/l10n/idioma.dart';
import 'package:capi_termas/services/estatisticas.dart';
import 'package:capi_termas/services/estatisticas_firebase.dart'
    show criarFirebase;
import 'package:capi_termas/services/firebase_config.dart';
import 'package:capi_termas/services/loja.dart';
import 'package:capi_termas/services/progresso.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// O SDK de anúncios de mentira: o intersticial aparece ou não.
class _Entrega implements EntregaDeAnuncios {
  bool temIntersticial = true;

  @override
  Future<void> iniciar() async {}
  @override
  bool get opcoesDePrivacidade => true;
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
  Future<bool> mostrarIntersticial() async => temIntersticial;

  // O PR 13 (revisão da madrugada) acrescenta este membro à interface:
  // assim o teste compila antes e depois de ele entrar. Depois, vale pôr
  // o @override e tirar esta linha.
  // ignore: annotate_overrides
  bool get intersticialPronto => temIntersticial;
}

/// Um destino que demora a obedecer, como o Firebase de verdade.
class _DestinoLento extends EstatisticasDeTeste {
  final pedidos = <Completer<void>>[];

  @override
  Future<void> ligar(bool sim) async {
    final c = Completer<void>();
    pedidos.add(c);
    await c.future;
    ligada = sim;
  }
}

AnunciosReais _reais(_Entrega entrega, {DateTime? agora}) {
  final inicio = DateTime(2026, 12, 15, 10);
  return AnunciosReais(
    entrega: entrega,
    navegador: GlobalKey<NavigatorState>(),
    politica: PoliticaDeAnuncios(inicioDaSessao: inicio),
    livreDeAnuncios: () => (semAnuncios: false, clube: false),
    relogio: () => agora ?? inicio.add(const Duration(minutes: 10)),
  );
}

/// Monta o app com os serviços simulados (como em telas_test.dart).
Future<Servicos> _montar(WidgetTester tester) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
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
    loja: LojaSimulada(navegador: nav, progresso: progresso),
    navegador: nav,
  );
  await tester.pumpWidget(CapiTermasApp(servicos: s));
  await tester.pump(const Duration(milliseconds: 100));
  return s;
}

Future<void> _tocar(WidgetTester tester, Object alvo, {int quadros = 6}) async {
  await tester.tap(
    alvo is Finder ? alvo : find.bySemanticsLabel(alvo as Pattern),
  );
  for (var i = 0; i < quadros; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Erra na casa [casa] (livre → vazia → capivara errada).
Future<void> _errar(WidgetTester tester, String casa) async {
  await _tocar(tester, '$casa livre', quadros: 1);
  await _tocar(tester, '$casa vazia', quadros: 8);
}

/// Põe as capivaras da fase [fase] nos lugares certos e espera a vitória.
Future<void> _resolver(WidgetTester tester, Servicos s, int fase) async {
  final p = s.fases.campanha[fase - 1];
  for (var r = 0; r < p.n; r++) {
    final base = 'casa L${r + 1} C${p.solucao[r] + 1}';
    for (var i = 0; i < 2; i++) {
      final f = find.bySemanticsLabel(RegExp('^$base (livre|vazia)'));
      if (f.evaluate().isEmpty) break;
      await tester.tap(f);
      await tester.pump(const Duration(milliseconds: 50));
    }
  }
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(find.text('Achou todos!'), findsOneWidget);
}

void main() {
  late EstatisticasDeTeste d;

  /// Só os nomes dos eventos, na ordem.
  List<Object?> nomes() => [for (final e in d.eventos) e['evento']];

  setUp(() {
    Estatisticas.reiniciar();
    d = EstatisticasDeTeste();
  });

  group('o serviço', () {
    test('o que aconteceu antes de o Firebase abrir não se perde', () async {
      Estatisticas.evento('abertura', {'ms': 900, 'primeira': true});
      expect(Estatisticas.existe, isFalse);
      await Estatisticas.iniciar(ligada: true, criar: () async => d);
      expect(Estatisticas.existe, isTrue);
      expect(d.ligada, isTrue);
      expect(d.eventos, [
        {'evento': 'abertura', 'ms': 900, 'primeira': '1'},
      ]);
    });

    test('desligadas, nada é registrado; ligar vale na hora', () async {
      Estatisticas.evento('antes');
      await Estatisticas.iniciar(ligada: false, criar: () async => d);
      Estatisticas.evento('durante');
      expect(d.ligada, isFalse);
      expect(d.eventos, isEmpty);
      await Estatisticas.ligar(true);
      Estatisticas.evento('depois');
      expect(d.ligada, isTrue);
      expect(d.eventos.single['evento'], 'depois');
    });

    test('a fila de espera tem limite', () async {
      for (var i = 0; i < 80; i++) {
        Estatisticas.evento('e$i');
      }
      await Estatisticas.iniciar(ligada: true, criar: () async => d);
      expect(d.eventos, hasLength(50));
    });

    test('categorias vão como texto, medidas como número', () {
      expect(
        Estatisticas.paraFirebase({
          'level': 12,
          'success': true,
          'fim': 'venceu',
          'seconds': 73,
          'erros': 2,
          'dicas': 1,
          'ms': 1500,
        }),
        {
          'level': '12',
          'success': '1',
          'fim': 'venceu',
          'seconds': 73,
          'erros': 2,
          'dicas': 1,
          'ms': 1500,
        },
      );
    });
  });

  group('sem o Firebase configurado', () {
    test('o jogo segue, sem medir nada', () async {
      await Estatisticas.iniciar(ligada: true, criar: () async => null);
      Estatisticas.evento('level_start', {'level': 1});
      await Estatisticas.ligar(false);
      expect(Estatisticas.existe, isFalse);
    });

    test('configuração vazia ou pela metade conta como nenhuma', () {
      const cheia = FirebaseOptions(
        apiKey: 'chave',
        appId: '1:1:android:abc',
        messagingSenderId: '1',
        projectId: 'p',
      );
      const semApp = FirebaseOptions(
        apiKey: 'chave',
        appId: '',
        messagingSenderId: '1',
        projectId: 'p',
      );
      const semChave = FirebaseOptions(
        apiKey: '',
        appId: '1:1:android:abc',
        messagingSenderId: '1',
        projectId: 'p',
      );
      expect(FirebaseConfig.configurado(null), isNull);
      expect(FirebaseConfig.configurado(semApp), isNull);
      expect(FirebaseConfig.configurado(semChave), isNull);
      expect(FirebaseConfig.configurado(cheia), same(cheia));
    });

    // Neste computador nunca há Firebase (não é Android nem iPhone): o
    // caminho de verdade devolve nulo sem tocar no plugin, com ou sem
    // configuração.
    test('o caminho de verdade não quebra fora do celular', () async {
      expect(await criarFirebase(), isNull);
      await Estatisticas.iniciar(ligada: true);
      Estatisticas.evento('level_start', {'level': 1});
      expect(Estatisticas.existe, isFalse);
    });

    // Sem o google_app_id nos recursos, o Analytics do Android se desliga
    // sozinho, sem aviso (aconteceu no CapiBlocks até a 1.15.2). Enquanto o
    // Firebase não estiver configurado, o arquivo não existe; depois, tem
    // de bater com FirebaseConfig.android.
    test('os recursos do Android batem com FirebaseConfig.android', () {
      final arquivo = File('android/app/src/main/res/values/firebase.xml');
      const o = FirebaseConfig.android;
      if (FirebaseConfig.configurado(o) == null) {
        expect(
          arquivo.existsSync(),
          isFalse,
          reason:
              'firebase.xml existe, mas lib/services/firebase_config.dart '
              'está vazio (docs/estatisticas.md)',
        );
        expect(FirebaseConfig.configurado(FirebaseConfig.ios), isNull);
        return;
      }
      final xml = arquivo.readAsStringSync();
      String? valor(String nome) =>
          RegExp('<string name="$nome"[^>]*>([^<]*)</string>')
              .firstMatch(xml)?[1];
      expect(valor('google_app_id'), o.appId);
      expect(valor('google_api_key'), o.apiKey);
      expect(valor('gcm_defaultSenderId'), o.messagingSenderId);
      expect(valor('project_id'), o.projectId);
    });

    test('os arquivos baixados do Firebase não entram no repositório', () {
      final ignorados = File('.gitignore').readAsStringSync();
      expect(ignorados, contains('google-services.json'));
      expect(ignorados, contains('GoogleService-Info.plist'));
    });
  });

  group('no aparelho', () {
    test('a coleta só começa quando o jogo liga, e nunca para anúncios', () {
      final manifesto = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();
      final plist = File('ios/Runner/Info.plist').readAsStringSync();
      for (final nome in [
        'firebase_analytics_collection_enabled',
        'google_analytics_default_allow_ad_storage',
        'google_analytics_default_allow_ad_user_data',
        'google_analytics_default_allow_ad_personalization_signals',
      ]) {
        expect(
          manifesto,
          matches(RegExp('android:name="$nome"\\s+android:value="false"')),
        );
        expect(
          plist,
          matches(RegExp('<key>${nome.toUpperCase()}</key>\\s+<false/>')),
        );
      }
    });
  });

  group('a chave "Estatísticas de uso"', () {
    test('nasce ligada; desligar vale na hora e fica guardado', () async {
      SharedPreferences.setMockInitialValues({});
      final progresso = await Progresso.carregar();
      expect(progresso.estatisticas, isTrue);
      await Estatisticas.iniciar(
        ligada: progresso.estatisticas,
        criar: () async => d,
      );
      expect(d.ligada, isTrue);

      progresso.definirEstatisticas(false);
      Estatisticas.evento('level_start', {'level': 1});
      expect(d.ligada, isFalse);
      expect(d.eventos, isEmpty);
      await Future<void>.delayed(Duration.zero);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('estatisticas'), isFalse);

      // Na próxima abertura o jogo lê a escolha antes de abrir o Firebase:
      // nem o que esperava na fila é registrado.
      Estatisticas.reiniciar();
      final outro = EstatisticasDeTeste();
      final relido = await Progresso.carregar();
      expect(relido.estatisticas, isFalse);
      Estatisticas.evento('abertura');
      await Estatisticas.iniciar(
        ligada: relido.estatisticas,
        criar: () async => outro,
      );
      expect(outro.ligada, isFalse);
      expect(outro.eventos, isEmpty);
    });

    test('mudar a chave enquanto o Firebase abre: vale a última', () async {
      final lento = _DestinoLento();
      final abrindo = Estatisticas.iniciar(
        ligada: true,
        criar: () async => lento,
      );
      await Future<void>.delayed(Duration.zero);
      expect(lento.pedidos, hasLength(1));
      unawaited(Estatisticas.ligar(false));
      lento.pedidos[0].complete();
      await Future<void>.delayed(Duration.zero);
      expect(lento.pedidos, hasLength(2));
      lento.pedidos[1].complete();
      await abrindo;
      expect(lento.ligada, isFalse);
      Estatisticas.evento('level_start');
      expect(lento.eventos, isEmpty);
    });

    testWidgets('sem ter para onde mandar, a chave não aparece', (
      tester,
    ) async {
      await Estatisticas.iniciar(ligada: true, criar: () async => null);
      await _montar(tester);
      await _tocar(tester, 'Configurações');
      expect(find.bySemanticsLabel('Som ligado'), findsOneWidget);
      expect(find.text('Estatísticas de uso'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    for (final idioma in Idioma.values) {
      testWidgets('nas Configurações, em ${idioma.name}: liga e desliga', (
        tester,
      ) async {
        addTearDown(() => Lingua.atual.value = Idioma.pt);
        await Estatisticas.iniciar(ligada: true, criar: () async => d);
        final s = await _montar(tester);
        await _tocar(tester, 'Configurações');
        Lingua.atual.value = idioma;
        await tester.pump();

        final titulo = tr('Estatísticas de uso');
        final ligado = tr('{titulo} ligado', {'titulo': titulo});
        final desligado = tr('{titulo} desligado', {'titulo': titulo});
        if (idioma != Idioma.pt) {
          expect(titulo, isNot('Estatísticas de uso'));
        }
        expect(find.text(titulo), findsOneWidget);
        expect(
          find.text(
            tr('Anônimas: ajudam a achar as fases em que as pessoas travam.'),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        await _tocar(tester, ligado);
        expect(find.bySemanticsLabel(desligado), findsOneWidget);
        expect(s.progresso.estatisticas, isFalse);
        expect(d.ligada, isFalse);

        await _tocar(tester, desligado);
        expect(find.bySemanticsLabel(ligado), findsOneWidget);
        expect(s.progresso.estatisticas, isTrue);
        expect(d.ligada, isTrue);
        await tester.pumpWidget(const SizedBox());
      });
    }
  });

  group('anúncios', () {
    test('intersticial mostrado conta; sem preenchimento, não', () async {
      await Estatisticas.iniciar(ligada: true, criar: () async => d);
      final entrega = _Entrega();
      final anuncios = _reais(entrega);
      // Antes da fase 6 a política não deixa: nada aparece, nada conta.
      await anuncios.talvezMostrarIntersticial(3);
      expect(d.eventos, isEmpty);

      entrega.temIntersticial = false;
      await anuncios.talvezMostrarIntersticial(8);
      expect(d.eventos, isEmpty);

      entrega.temIntersticial = true;
      await anuncios.talvezMostrarIntersticial(8);
      expect(nomes(), ['interstitial_ad']);
    });

    test('receita do anúncio: valor na moeda, como número', () async {
      await Estatisticas.iniciar(ligada: true, criar: () async => d);
      registrarReceitaDeAnuncio(
        micros: 12500,
        moeda: 'BRL',
        formato: 'recompensado',
        precisao: 'estimated',
      );
      expect(d.eventos.single, {
        'evento': 'ad_revenue',
        'value': 0.0125,
        'currency': 'BRL',
        'formato': 'recompensado',
        'precisao': 'estimated',
      });
      // Valor inválido ou sem moeda: nada sai.
      registrarReceitaDeAnuncio(
        micros: -1,
        moeda: 'BRL',
        formato: 'intersticial',
        precisao: 'precise',
      );
      registrarReceitaDeAnuncio(
        micros: 100,
        moeda: '',
        formato: 'intersticial',
        precisao: 'precise',
      );
      expect(d.eventos, hasLength(1));
      // Estatísticas desligadas: a receita também não sai.
      await Estatisticas.ligar(false);
      registrarReceitaDeAnuncio(
        micros: 100,
        moeda: 'USD',
        formato: 'intersticial',
        precisao: 'precise',
      );
      expect(d.eventos, hasLength(1));
    });

    testWidgets('vídeo premiado: conta onde foi pedido e se viu até o fim', (
      tester,
    ) async {
      await Estatisticas.iniciar(ligada: true, criar: () async => d);
      final s = await _montar(tester);
      s.progresso
        ..marcarTutorial('regras')
        ..dicas = 0;
      await _tocar(tester, 'Jogar · Fase 1');
      await _tocar(tester, 'Dica, 0 em estoque');
      await _tocar(tester, 'Ver anúncio para ganhar 1 dica');
      expect(d.eventos.where((e) => e['evento'] == 'reward_ad'), isEmpty);
      for (var i = 0; i < 35; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await _tocar(tester, 'Fechar anúncio');
      expect(d.eventos.last, {
        'evento': 'reward_ad',
        'onde': 'dica',
        'success': '1',
      });
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('acabaram as lupas: o vídeo conta como "lupa"', (tester) async {
      await Estatisticas.iniciar(ligada: true, criar: () async => d);
      final s = await _montar(tester);
      s.progresso.marcarTutorial('regras');
      await _tocar(tester, 'Jogar · Fase 1');
      for (final c in ['C1', 'C2', 'C4']) {
        await _errar(tester, 'casa L1 $c');
      }
      await _tocar(tester, 'Ver anúncio e continuar (+1 lupa)');
      for (var i = 0; i < 35; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await _tocar(tester, 'Fechar anúncio');
      expect(d.eventos.last, {
        'evento': 'reward_ad',
        'onde': 'lupa',
        'success': '1',
      });
      // Continuar não é outra tentativa: a fase segue a mesma.
      expect(nomes().where((n) => n == 'level_start'), hasLength(1));
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('fases', () {
    testWidgets('primeira fase: tutorial, começo e fim com vitória', (
      tester,
    ) async {
      await Estatisticas.iniciar(ligada: true, criar: () async => d);
      final s = await _montar(tester);
      expect(d.eventos, isEmpty);
      await _tocar(tester, 'Jogar · Fase 1');
      expect(nomes(), ['level_start', 'tutorial_begin']);
      expect(d.eventos.first, {
        'evento': 'level_start',
        'mode': 'campanha',
        'level': '1',
      });
      for (var i = 0; i < 3; i++) {
        await _tocar(tester, find.text('Entendi!'));
      }
      expect(nomes(), ['level_start', 'tutorial_begin', 'tutorial_complete']);

      await _resolver(tester, s, 1);
      expect(nomes().last, 'level_end');
      final fim = d.eventos.last;
      expect(fim['mode'], 'campanha');
      expect(fim['level'], '1');
      expect(fim['success'], '1');
      expect(fim['fim'], 'venceu');
      expect(fim['seconds'], isA<int>());
      expect(fim['erros'], 0);
      expect(fim['dicas'], 0);

      // Da vitória para a fase 2: outro começo, sem tutorial de novo e sem
      // um "saiu" da fase vencida.
      await _tocar(tester, 'Próxima fase', quadros: 8);
      expect(nomes().sublist(3), ['level_end', 'level_start']);
      expect(d.eventos.last['level'], '2');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('voltar sem terminar: fim "saiu", com erros e dicas', (
      tester,
    ) async {
      await Estatisticas.iniciar(ligada: true, criar: () async => d);
      final s = await _montar(tester);
      s.progresso.marcarTutorial('regras');
      await _tocar(tester, 'Jogar · Fase 1');
      expect(nomes(), ['level_start']);
      await _errar(tester, 'casa L1 C1');
      await _tocar(tester, 'Dica, 3 em estoque', quadros: 3);
      await _tocar(tester, 'Voltar', quadros: 10);
      expect(nomes(), ['level_start', 'level_end']);
      final fim = d.eventos.last;
      expect(fim['success'], '0');
      expect(fim['fim'], 'saiu');
      expect(fim['erros'], 1);
      expect(fim['dicas'], 1);
      await tester.pumpWidget(const SizedBox());
      // Fechar o app depois não conta outro fim.
      expect(nomes(), ['level_start', 'level_end']);
    });

    testWidgets('recomeçar sem lupas: fim "recomecou" e outro começo', (
      tester,
    ) async {
      await Estatisticas.iniciar(ligada: true, criar: () async => d);
      final s = await _montar(tester);
      s.progresso
        ..marcarTutorial('regras')
        ..definirClube(true);
      await _tocar(tester, 'Jogar · Fase 1');
      for (final c in ['C1', 'C2', 'C4']) {
        await _errar(tester, 'casa L1 $c');
      }
      await _tocar(tester, 'Recomeçar a fase');
      expect(nomes(), ['level_start', 'level_end', 'level_start']);
      expect(d.eventos[1]['fim'], 'recomecou');
      expect(d.eventos[1]['success'], '0');
      expect(d.eventos[1]['erros'], 3);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('fase do dia: sem número, modo "diaria"', (tester) async {
      await Estatisticas.iniciar(ligada: true, criar: () async => d);
      final s = await _montar(tester);
      s.progresso.marcarTutorial('regras');
      unawaited(abrirDiaria(s.navegador.currentContext!, s.hoje));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(d.eventos.first, {'evento': 'level_start', 'mode': 'diaria'});
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('sem destino (Firebase por configurar) a partida é a mesma', (
      tester,
    ) async {
      await Estatisticas.iniciar(ligada: true, criar: () async => null);
      final s = await _montar(tester);
      await _tocar(tester, 'Jogar · Fase 1');
      for (var i = 0; i < 3; i++) {
        await _tocar(tester, find.text('Entendi!'));
      }
      await _resolver(tester, s, 1);
      expect(s.progresso.fases[1], isNotNull);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
