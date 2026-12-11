import 'dart:io';

import 'package:capi_termas/main.dart';
import 'package:capi_termas/screens/carregamento.dart';
import 'package:capi_termas/screens/inicio.dart';
import 'package:capi_termas/servicos.dart';
import 'package:capi_termas/services/anuncios.dart';
import 'package:capi_termas/services/audio.dart';
import 'package:capi_termas/services/loja.dart';
import 'package:capi_termas/services/progresso.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Serviços simulados com um motor de áudio mudo que registra as chamadas.
Future<(Servicos, MotorMudo)> servicos() async {
  final fases = Fases.doJson(File('assets/fases.json').readAsStringSync());
  final progresso = await Progresso.carregar();
  final nav = GlobalKey<NavigatorState>();
  final motor = MotorMudo();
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
    audio: Audio(progresso: progresso, motor: motor),
  );
  return (s, motor);
}

Future<void> tocar(WidgetTester tester, Object alvo, {int quadros = 6}) async {
  await tester.tap(
    alvo is Finder ? alvo : find.bySemanticsLabel(alvo as Pattern),
  );
  for (var i = 0; i < quadros; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('preferência de música: ligada por padrão e persiste', () async {
    final p = await Progresso.carregar();
    expect(p.musica, isTrue);
    p.definirMusica(false);
    await Future<void>.delayed(Duration.zero);
    final deNovo = await Progresso.carregar();
    expect(deNovo.musica, isFalse);
    expect(deNovo.som, isTrue);
  });

  group('Audio', () {
    late Progresso prog;
    late MotorMudo motor;
    late Audio audio;

    setUp(() async {
      prog = await Progresso.carregar();
      motor = MotorMudo();
      audio = Audio(progresso: prog, motor: motor, liberado: true);
    });

    test('menu fora da partida, fases dentro, sem reiniciar no mesmo '
        'grupo', () {
      expect(motor.chamadas, isEmpty);
      audio.comecar();
      expect(motor.chamadas, ['surgir:menu']);
      audio.entrarNaPartida();
      expect(motor.chamadas.sublist(1), ['sumir:menu', 'surgir:fases']);
      // A próxima fase entra antes de a anterior sair: nada muda.
      audio.entrarNaPartida();
      audio.sairDaPartida();
      expect(motor.chamadas, hasLength(3));
      audio.sairDaPartida();
      expect(motor.chamadas.sublist(3), ['sumir:fases', 'surgir:menu']);
      expect(audio.tocando, Trilha.menu);
    });

    test('interruptores de música e de som', () {
      audio.comecar();
      prog.definirMusica(false);
      expect(motor.chamadas.last, 'sumir:menu');
      expect(audio.tocando, isNull);
      // Desligada, entrar na partida não toca nada.
      audio.entrarNaPartida();
      expect(motor.chamadas.last, 'sumir:menu');
      prog.definirMusica(true);
      expect(motor.chamadas.last, 'surgir:fases');

      audio.tocar(Som.capivara);
      expect(motor.chamadas.last, 'efeito:capivara');
      prog.definirSom(false);
      final antes = motor.chamadas.length;
      audio.tocar(Som.erro);
      expect(motor.chamadas, hasLength(antes));
    });

    test('anúncio e segundo plano pausam e a música volta', () {
      audio.comecar();
      audio.emAnuncio(true);
      expect(motor.chamadas.last, 'sumir:menu');
      audio.emAnuncio(false);
      expect(motor.chamadas.last, 'surgir:menu');
      audio.emSegundoPlano(true);
      expect(motor.chamadas.last, 'sumir:menu');
      audio.emSegundoPlano(false);
      expect(motor.chamadas.last, 'surgir:menu');
    });

    test('no navegador, nada toca antes do primeiro toque', () {
      final web = Audio(progresso: prog, motor: motor, liberado: false);
      web.comecar();
      web.tocar(Som.botao);
      expect(motor.chamadas, isEmpty);
      web.liberar();
      expect(motor.chamadas, ['surgir:menu']);
    });
  });

  testWidgets('telas: menu no início, fases na partida, menu de novo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (s, motor) = await servicos();
    await tester.pumpWidget(CapiTermasApp(servicos: s));
    await tester.pump(const Duration(milliseconds: 100));
    expect(motor.chamadas, ['surgir:menu']);

    await tocar(tester, 'Jogar · Fase 1');
    expect(motor.chamadas, [
      'surgir:menu',
      'efeito:botao',
      'sumir:menu',
      'surgir:fases',
    ]);
    // Fecha os cartões das regras.
    for (var i = 0; i < 3; i++) {
      await tocar(tester, find.text('Entendi!'));
    }
    motor.chamadas.clear();

    // Uma folhinha, depois a capivara (toque duplo na casa certa).
    final p = s.fases.campanha[0];
    final casa = 'casa L1 C${p.solucao[0] + 1}';
    await tocar(tester, '$casa livre', quadros: 1);
    expect(motor.chamadas, ['efeito:toque']);
    await tocar(tester, '$casa vazia', quadros: 1);
    expect(motor.chamadas.last, 'efeito:capivara');

    // Dica.
    await tocar(tester, RegExp(r'^Dica, '), quadros: 3);
    expect(motor.chamadas.last, 'efeito:dica');

    await tocar(tester, 'Voltar', quadros: 8);
    expect(motor.chamadas.sublist(motor.chamadas.length - 2), [
      'sumir:fases',
      'surgir:menu',
    ]);

    // Configurações: o interruptor da música para a trilha; com o som
    // desligado, os botões ficam mudos.
    await tocar(tester, 'Configurações');
    await tocar(tester, 'Música ligado');
    expect(s.progresso.musica, isFalse);
    expect(motor.chamadas.last, 'sumir:menu');
    await tocar(tester, 'Som ligado');
    expect(s.progresso.som, isFalse);
    motor.chamadas.clear();
    await tocar(tester, 'Voltar');
    await tocar(tester, 'Jogar · Fase 1');
    // (As regras não aparecem de novo.)
    expect(motor.chamadas, isEmpty);
    await tocar(tester, '$casa livre', quadros: 1);
    expect(motor.chamadas, isEmpty);
  });

  group('tela de carregamento', () {
    testWidgets('aparece, some num fade e abre a tela inicial', (tester) async {
      final (s, motor) = await servicos();
      Servicos? aberto;
      await tester.pumpWidget(
        AberturaDoJogo(
          imagens: const [],
          carregar: (avancar) async {
            avancar();
            return s;
          },
          aoAbrir: (x) => aberto = x,
        ),
      );
      expect(find.text('CapiFind!'), findsOneWidget);
      expect(find.byType(Folhinhas), findsOneWidget);
      expect(find.byType(TelaInicio), findsNothing);
      // Antes da duração mínima, continua ali.
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(TelaInicio), findsNothing);
      expect(motor.chamadas, isEmpty);
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.byType(TelaInicio), findsOneWidget);
      // A música do menu começa junto com a tela inicial.
      expect(motor.chamadas, ['surgir:menu']);
      await tester.pump(const Duration(milliseconds: 100));
      expect(aberto, same(s));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(TelaDeCarregamento), findsNothing);
      expect(find.byType(TelaInicio), findsOneWidget);
    });

    testWidgets('falha: mostra "Tentar de novo", e tentar de novo abre', (
      tester,
    ) async {
      final (s, _) = await servicos();
      var tentativas = 0;
      await tester.pumpWidget(
        AberturaDoJogo(
          imagens: const [],
          carregar: (avancar) async {
            tentativas++;
            if (tentativas == 1) throw StateError('sem fases');
            return s;
          },
        ),
      );
      await tester.pump();
      expect(find.text('Não deu para carregar o jogo.'), findsOneWidget);
      expect(find.byType(Folhinhas), findsNothing);
      await tester.tap(find.bySemanticsLabel('Tentar de novo'));
      await tester.pump();
      expect(find.text('Não deu para carregar o jogo.'), findsNothing);
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pump(const Duration(milliseconds: 600));
      expect(tentativas, 2);
      expect(find.byType(TelaDeCarregamento), findsNothing);
      expect(find.byType(TelaInicio), findsOneWidget);
    });
  });
}
