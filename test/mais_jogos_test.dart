import 'dart:io';

import 'package:capi_termas/core/mais_jogos.dart';
import 'package:capi_termas/main.dart';
import 'package:capi_termas/screens/jogo.dart';
import 'package:capi_termas/screens/vitoria.dart';
import 'package:capi_termas/servicos.dart';
import 'package:capi_termas/services/anuncios.dart';
import 'package:capi_termas/services/links.dart';
import 'package:capi_termas/services/loja.dart';
import 'package:capi_termas/services/progresso.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Anúncios que só contam os pedidos de intersticial.
class _AnunciosContados extends ServicoDeAnuncios {
  final pedidos = <int>[];

  @override
  Future<bool> mostrarPremiado({String? premio}) async => true;

  @override
  Future<void> talvezMostrarIntersticial(int faseConcluida) async {
    pedidos.add(faseConcluida);
  }
}

final _hoje = DateTime.utc(2026, 12, 20);

Future<(Servicos, _AnunciosContados)> _montar(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
}) async {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs);
  final fases = Fases.doJson(File('assets/fases.json').readAsStringSync());
  final progresso = await Progresso.carregar(relogio: () => _hoje);
  final nav = GlobalKey<NavigatorState>();
  final anuncios = _AnunciosContados();
  final s = Servicos(
    fases: fases,
    progresso: progresso,
    anuncios: anuncios,
    loja: LojaSimulada(navegador: nav, progresso: progresso),
    navegador: nav,
    relogio: () => _hoje,
  );
  await tester.pumpWidget(CapiTermasApp(servicos: s));
  await tester.pump(const Duration(milliseconds: 100));
  return (s, anuncios);
}

Future<void> _tocar(WidgetTester tester, Object alvo) async {
  await tester.tap(
    alvo is Finder ? alvo : find.bySemanticsLabel(alvo as Pattern),
  );
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Deixa o progresso pronto para o convite: primeiro uso há dois dias e
/// cinco fases concluídas.
void _veterano(Progresso p) {
  p.primeiroDia = _hoje.subtract(const Duration(days: 2));
  for (var f = 1; f <= 5; f++) {
    p.registrarFase(f, const Duration(seconds: 30), 0);
  }
}

Future<void> _abrirVitoria(WidgetTester tester, Servicos s, int fase) async {
  s.navegador.currentState!.push(
    MaterialPageRoute<void>(
      builder: (_) => TelaVitoria(
        jogo: Jogo.fase(s.fases.campanha[fase - 1], fase),
        resultado: const ResultadoDaVitoria(
          estrelas: 3,
          melhorTempo: Duration(seconds: 30),
          novoRecorde: false,
        ),
        tempo: const Duration(seconds: 30),
      ),
    ),
  );
  for (var i = 0; i < 16; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('PoliticaDeConvite', () {
    final hoje = DateTime.utc(2026, 12, 20);
    final ontem = DateTime.utc(2026, 12, 19);
    OutroJogo? escolher({
      DateTime? primeiroDia,
      int fases = 5,
      bool livre = false,
      LojaDoAparelho loja = LojaDoAparelho.play,
      DateTime? ultimoConvite,
      DateTime? ultimoAgoraNao,
      Set<String> tocados = const {},
      int rodizio = 0,
      DateTime? dia,
    }) => PoliticaDeConvite.escolher(
      hoje: dia ?? hoje,
      primeiroDia: primeiroDia ?? ontem,
      fasesJogadas: fases,
      livreDeAnuncios: livre,
      loja: loja,
      ultimoConvite: ultimoConvite,
      ultimoAgoraNao: ultimoAgoraNao,
      tocados: tocados,
      rodizio: rodizio,
    );

    test('só a partir do 2º dia de uso', () {
      expect(escolher(primeiroDia: hoje), isNull);
      expect(escolher(primeiroDia: ontem), isNotNull);
      // Hora do dia não conta: 23h de ontem já é "ontem".
      expect(escolher(primeiroDia: DateTime(2026, 12, 19, 23, 59)), isNotNull);
    });

    test('só depois de 5 fases jogadas', () {
      expect(escolher(fases: 4), isNull);
      expect(escolher(fases: 5), isNotNull);
    });

    test('no máximo um por dia', () {
      expect(escolher(ultimoConvite: hoje), isNull);
      expect(escolher(ultimoConvite: ontem), isNotNull);
    });

    test('depois de "Agora não", só volta em 7 dias', () {
      for (var d = 0; d < 7; d++) {
        expect(
          escolher(ultimoAgoraNao: hoje.subtract(Duration(days: d))),
          isNull,
          reason: 'há $d dias',
        );
      }
      expect(
        escolher(ultimoAgoraNao: hoje.subtract(const Duration(days: 7))),
        isNotNull,
      );
    });

    test('jogo tocado sai do rodízio; todos tocados, nada', () {
      expect(escolher(tocados: {'capiblocks'})!.id, 'capiwisp');
      expect(escolher(tocados: {'capiblocks', 'capiwisp', 'capihard'}), isNull);
    });

    test('nunca para quem é livre de anúncios', () {
      expect(escolher(livre: true), isNull);
    });

    test('no iPhone, só os jogos que estão na App Store', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      expect(jogosNaLoja(LojaDoAparelho.appStore).map(Links.doJogo), [
        'https://apps.apple.com/app/id6844103334',
        'https://apps.apple.com/app/id6845837345',
      ]);
      expect(escolher(loja: LojaDoAparelho.appStore)!.id, 'capiwisp');
    });

    test('no Android, os três jogos, com link da Play Store', () {
      expect(jogosNaLoja(LojaDoAparelho.play).map((j) => j.id), [
        'capiblocks',
        'capiwisp',
        'capihard',
      ]);
      for (final j in outrosJogos) {
        expect(Links.doJogo(j), Links.naPlay(j.pacote));
      }
    });

    test('o CapiFind não se convida', () {
      expect(outrosJogos.map((j) => j.id), isNot(contains('capifind')));
      expect(
        outrosJogos.map((j) => j.pacote),
        isNot(contains('com.capifind.app')),
      );
    });

    test('rodízio entre os jogos disponíveis', () {
      var rodizio = 0;
      final vistos = <String>[];
      for (var i = 0; i < 4; i++) {
        final j = escolher(rodizio: rodizio)!;
        vistos.add(j.id);
        rodizio = PoliticaDeConvite.proximoRodizio(j);
      }
      expect(vistos, ['capiblocks', 'capiwisp', 'capihard', 'capiblocks']);
    });
  });

  test('link da Play Store com a origem do CapiFind', () {
    expect(
      Links.naPlay('com.capiblocks.app'),
      'https://play.google.com/store/apps/details?id=com.capiblocks.app'
      '&referrer=utm_source%3Dcapifind%26utm_medium%3Dapp'
      '%26utm_campaign%3Dmais_jogos',
    );
  });

  group('progresso do convite', () {
    test('guarda o primeiro dia na primeira leitura e não muda', () async {
      SharedPreferences.setMockInitialValues({});
      final p = await Progresso.carregar(relogio: () => _hoje);
      expect(p.primeiroDia, _hoje);
      final depois = await Progresso.carregar(
        relogio: () => _hoje.add(const Duration(days: 3)),
      );
      expect(depois.primeiroDia, _hoje);
    });

    test('quem já jogava (sem o dado) ganha o dia de hoje', () async {
      SharedPreferences.setMockInitialValues({
        'fases': '{"1":{"t":1000,"e":3}}',
      });
      final p = await Progresso.carregar(relogio: () => _hoje);
      expect(p.primeiroDia, _hoje);
      expect(p.fasesJogadas, 1);
      expect(p.jogosTocados, isEmpty);
      expect(p.conviteMostradoEm, isNull);
    });

    test('mostrado, recusado, tocados e rodízio ficam salvos', () async {
      SharedPreferences.setMockInitialValues({});
      final p = await Progresso.carregar(relogio: () => _hoje);
      p.registrarConviteMostrado(outrosJogos.first, _hoje);
      p.registrarConviteRecusado(_hoje);
      p.marcarJogoTocado('capiwisp');
      await Future<void>.delayed(Duration.zero);
      final q = await Progresso.carregar(relogio: () => _hoje);
      expect(q.conviteMostradoEm, _hoje);
      expect(q.conviteRecusadoEm, _hoje);
      expect(q.jogosTocados, {'capiwisp'});
      expect(q.rodizioDoConvite, 1);
    });
  });

  group('folha "Mais jogos"', () {
    testWidgets('no Android: os jogos da Play e as redes', (tester) async {
      await _montar(tester);
      await _tocar(tester, 'Mais jogos');
      expect(find.text('Já conhece nossos outros jogos?'), findsOneWidget);
      expect(find.text('CapiBlocks'), findsOneWidget);
      expect(find.text('CapiWisp!'), findsOneWidget);
      expect(find.text('CapiHard'), findsOneWidget);
      expect(find.text('CapiFind!'), findsOneWidget); // só o título do menu
      expect(find.bySemanticsLabel('Baixar CapiBlocks'), findsOneWidget);
      expect(find.bySemanticsLabel('Baixar CapiWisp!'), findsOneWidget);
      expect(find.text('Siga o Capi'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Abrir o Instagram do Capi'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Abrir o TikTok do Capi'), findsOneWidget);
      await _tocar(tester, 'Fechar');
      expect(find.text('Já conhece nossos outros jogos?'), findsNothing);

      // Também pelas configurações.
      await _tocar(tester, 'Configurações');
      await tester.scrollUntilVisible(
        find.bySemanticsLabel('Mais jogos'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await _tocar(tester, 'Mais jogos');
      expect(find.text('CapiBlocks'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('no iPhone: os jogos da App Store e as redes, sem Play Store', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        await _montar(tester);
        await _tocar(tester, 'Mais jogos');
        expect(find.text('Já conhece nossos outros jogos?'), findsOneWidget);
        expect(find.text('CapiBlocks'), findsNothing);
        expect(find.bySemanticsLabel('Baixar CapiWisp!'), findsOneWidget);
        expect(find.bySemanticsLabel('Baixar CapiHard'), findsOneWidget);
        expect(find.textContaining('Play'), findsNothing);
        expect(
          find.bySemanticsLabel('Abrir o Instagram do Capi'),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel('Abrir o TikTok do Capi'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });

  group('cartão de convite na vitória', () {
    testWidgets('quem acabou de chegar não vê, e o anúncio segue', (
      tester,
    ) async {
      final (s, anuncios) = await _montar(tester);
      for (var f = 1; f <= 5; f++) {
        s.progresso.registrarFase(f, const Duration(seconds: 30), 0);
      }
      // Primeiro dia de uso: nada de convite.
      await _abrirVitoria(tester, s, 6);
      expect(find.text('Achou todos!'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^Conhecer')), findsNothing);
      expect(s.progresso.conviteMostradoEm, isNull);
      await _tocar(tester, 'Próxima fase');
      expect(anuncios.pedidos, [6]);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('aparece uma vez por dia e, com ele, não há intersticial', (
      tester,
    ) async {
      final (s, anuncios) = await _montar(tester);
      _veterano(s.progresso);
      await _abrirVitoria(tester, s, 6);
      expect(find.text('Já conhece nossos outros jogos?'), findsOneWidget);
      expect(find.bySemanticsLabel('Conhecer CapiBlocks'), findsOneWidget);
      expect(find.bySemanticsLabel('Agora não'), findsOneWidget);
      expect(s.progresso.conviteMostradoEm, _hoje);
      expect(s.progresso.rodizioDoConvite, 1);

      // "Próxima fase": sem intersticial nesta passagem.
      await _tocar(tester, 'Próxima fase');
      expect(anuncios.pedidos, isEmpty);

      // Outra vitória no mesmo dia: sem convite, e o anúncio volta a poder.
      s.navegador.currentState!.popUntil((r) => r.isFirst);
      await tester.pump(const Duration(milliseconds: 500));
      await _abrirVitoria(tester, s, 7);
      expect(find.bySemanticsLabel(RegExp('^Conhecer')), findsNothing);
      await _tocar(tester, 'Próxima fase');
      expect(anuncios.pedidos, [7]);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('"Agora não" some com o cartão e conta os 7 dias', (
      tester,
    ) async {
      final (s, anuncios) = await _montar(tester);
      _veterano(s.progresso);
      await _abrirVitoria(tester, s, 6);
      await tester.ensureVisible(find.bySemanticsLabel('Agora não'));
      await _tocar(tester, 'Agora não');
      expect(find.text('Já conhece nossos outros jogos?'), findsNothing);
      expect(s.progresso.conviteRecusadoEm, _hoje);
      // O cartão apareceu nesta vitória: continua sem intersticial.
      await _tocar(tester, 'Próxima fase');
      expect(anuncios.pedidos, isEmpty);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('"Conhecer" tira o jogo do rodízio', (tester) async {
      final (s, _) = await _montar(tester);
      _veterano(s.progresso);
      await _abrirVitoria(tester, s, 6);
      await tester.ensureVisible(find.bySemanticsLabel('Conhecer CapiBlocks'));
      await _tocar(tester, 'Conhecer CapiBlocks');
      expect(s.progresso.jogosTocados, {'capiblocks'});
      expect(find.text('Já conhece nossos outros jogos?'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('quem é livre de anúncios não vê', (tester) async {
      final (s, _) = await _montar(tester);
      _veterano(s.progresso);
      s.progresso.definirSemAnuncios(true);
      await _abrirVitoria(tester, s, 6);
      expect(find.bySemanticsLabel(RegExp('^Conhecer')), findsNothing);
      expect(s.progresso.conviteMostradoEm, isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('no iPhone convida para um jogo da App Store', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        final (s, _) = await _montar(tester);
        _veterano(s.progresso);
        await _abrirVitoria(tester, s, 6);
        expect(find.text('Achou todos!'), findsOneWidget);
        expect(find.bySemanticsLabel('Conhecer CapiWisp!'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });
}
