import 'dart:io';

import 'package:capi_termas/core/partida.dart';
import 'package:capi_termas/main.dart';
import 'package:capi_termas/servicos.dart';
import 'package:capi_termas/services/anuncios.dart';
import 'package:capi_termas/services/loja.dart';
import 'package:capi_termas/services/progresso.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Monta o app com os serviços simulados.
Future<Servicos> montar(WidgetTester tester, Size tela) async {
  tester.view.physicalSize = tela;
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

/// Toca no elemento com o rótulo e deixa as animações andarem um pouco.
Future<void> tocar(WidgetTester tester, Object alvo, {int quadros = 6}) async {
  await tester.tap(
    alvo is Finder ? alvo : find.bySemanticsLabel(alvo as Pattern),
  );
  for (var i = 0; i < quadros; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  for (final tela in const [Size(360, 640), Size(430, 932), Size(1280, 800)]) {
    testWidgets('jogar a fase 1 inteira em ${tela.width}×${tela.height}', (
      tester,
    ) async {
      final s = await montar(tester, tela);
      await tocar(tester, 'Jogar · Fase 1');
      // Cartão das regras na primeira fase.
      expect(find.text('Bem-vindo às termas!'), findsOneWidget);
      await tocar(tester, find.text('Entendi!'));
      expect(find.text('Bem-vindo às termas!'), findsNothing);

      // O tabuleiro cabe inteiro, é quadrado e fica centralizado.
      final a = tester.getRect(find.bySemanticsLabel('casa L1 C1 livre'));
      final b = tester.getRect(find.bySemanticsLabel('casa L5 C5 livre'));
      final lado = b.right - a.left;
      expect((b.bottom - a.top - lado).abs(), lessThan(1));
      expect(a.left, greaterThanOrEqualTo(0));
      expect(b.right, lessThanOrEqualTo(tela.width));
      expect(
        tester.getRect(find.bySemanticsLabel('Reiniciar')).bottom,
        lessThanOrEqualTo(tela.height),
      );
      expect(((a.left + b.right) / 2 - tela.width / 2).abs(), lessThan(1));

      // Gotas cheias na barra de cima.
      expect(find.bySemanticsLabel('gotas 3 de 3'), findsOneWidget);

      // Toque duplo (na casa certa da linha 1): livre → vazia → capivara;
      // um desfazer volta a livre.
      await tocar(tester, 'casa L1 C3 livre', quadros: 1);
      expect(find.bySemanticsLabel('casa L1 C3 vazia'), findsOneWidget);
      await tocar(tester, 'casa L1 C3 vazia', quadros: 1);
      expect(find.bySemanticsLabel('casa L1 C3 capivara'), findsOneWidget);
      await tocar(tester, 'Desfazer', quadros: 1);
      expect(find.bySemanticsLabel('casa L1 C3 livre'), findsOneWidget);
      expect(find.bySemanticsLabel('gotas 3 de 3'), findsOneWidget);

      // Dica: aparece o cartão e "Aplicar" funciona.
      await tocar(tester, 'Dica, 3 em estoque', quadros: 3);
      expect(find.bySemanticsLabel('Aplicar'), findsOneWidget);
      expect(s.progresso.dicas, 2);
      await tocar(tester, 'Aplicar');
      expect(find.bySemanticsLabel('Aplicar'), findsNothing);

      // Completa a solução.
      final p = s.fases.campanha[0];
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
      expect(find.text('Que banho!'), findsOneWidget);
      expect(s.progresso.fases[1]!.estrelas, 2);
      expect(s.progresso.laranjas, 20);
      expect(find.bySemanticsLabel('Próxima fase'), findsOneWidget);

      // Fase 2 (sem intersticial: antes da fase 6).
      await tocar(tester, 'Próxima fase', quadros: 8);
      expect(find.text('Fase 2'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('telas de fases, loja, configurações e fase do dia abrem', (
    tester,
  ) async {
    await montar(tester, const Size(360, 640));
    for (final (botao, titulo) in [
      ('Fases', 'Primeiros banhos'),
      ('Loja', 'Clube das Termas'),
      ('Configurações', 'Marcar automático'),
    ]) {
      await tocar(tester, botao);
      expect(find.text(titulo), findsWidgets);
      await tocar(tester, 'Voltar');
    }
    await tocar(tester, RegExp('^Fase do dia'));
    expect(find.text('Últimos 7 dias'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('sem dicas: oferece anúncio premiado', (tester) async {
    final s = await montar(tester, const Size(360, 640));
    s.progresso
      ..marcarTutorial('regras')
      ..dicas = 0;
    await tocar(tester, 'Jogar · Fase 1');
    await tocar(tester, 'Dica, 0 em estoque');
    expect(find.text('Acabaram as dicas'), findsOneWidget);
    await tocar(tester, 'Ver anúncio para ganhar 1 dica');
    expect(find.text('Anúncio (simulado)'), findsOneWidget);
    for (var i = 0; i < 35; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tocar(tester, 'Fechar anúncio');
    // Ganhou a dica e já a usou: o cartão está aberto.
    expect(find.bySemanticsLabel('Aplicar'), findsOneWidget);
    expect(s.progresso.dicas, 0);
    await tester.pumpWidget(const SizedBox());
  });

  /// Erra na casa [casa] (livre → vazia → capivara errada).
  Future<void> errar(WidgetTester tester, String casa) async {
    await tocar(tester, '$casa livre', quadros: 1);
    await tocar(tester, '$casa vazia', quadros: 8);
    // A capivara não ficou: a casa segue vazia.
    expect(find.bySemanticsLabel('$casa vazia'), findsOneWidget);
  }

  testWidgets('errar 3 vezes → água esfriou → continuar com anúncio', (
    tester,
  ) async {
    final s = await montar(tester, const Size(360, 640));
    s.progresso.marcarTutorial('regras');
    await tocar(tester, 'Jogar · Fase 1');
    // Fase 1: a capivara da linha 1 fica na coluna 3.
    await tocar(tester, 'casa L1 C3 livre', quadros: 1);
    await tocar(tester, 'casa L1 C3 vazia', quadros: 1);
    expect(find.bySemanticsLabel('casa L1 C3 capivara'), findsOneWidget);

    await errar(tester, 'casa L1 C1');
    expect(find.bySemanticsLabel('gotas 2 de 3'), findsOneWidget);
    await errar(tester, 'casa L1 C2');
    expect(find.bySemanticsLabel('gotas 1 de 3'), findsOneWidget);
    await errar(tester, 'casa L1 C4');
    expect(find.bySemanticsLabel('gotas 0 de 3'), findsOneWidget);
    expect(find.text('A água esfriou!'), findsOneWidget);
    expect(find.bySemanticsLabel('Recomeçar a fase'), findsOneWidget);

    await tocar(tester, 'Ver anúncio e continuar (+1 gota)');
    expect(find.text('Anúncio (simulado)'), findsOneWidget);
    expect(find.text('Assista até o fim para ganhar 1 gota.'), findsOneWidget);
    for (var i = 0; i < 35; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tocar(tester, 'Fechar anúncio');
    expect(find.text('A água esfriou!'), findsNothing);
    expect(find.bySemanticsLabel('gotas 1 de 3'), findsOneWidget);
    // O tabuleiro ficou como estava.
    expect(find.bySemanticsLabel('casa L1 C3 capivara'), findsOneWidget);
    for (final c in ['C1', 'C2', 'C4']) {
      expect(find.bySemanticsLabel('casa L1 $c vazia'), findsOneWidget);
    }
    // E dá para continuar jogando.
    await tocar(tester, 'casa L2 C1 livre', quadros: 1);
    expect(find.bySemanticsLabel('casa L2 C1 vazia'), findsOneWidget);
    // Passada a janela do toque duplo (relógio de verdade), outro toque
    // tira a onda em vez de pôr capivara.
    await tester.runAsync(
      () => Future<void>.delayed(
        janelaDoToqueDuplo + const Duration(milliseconds: 100),
      ),
    );
    await tocar(tester, 'casa L2 C1 vazia', quadros: 1);
    expect(find.bySemanticsLabel('casa L2 C1 livre'), findsOneWidget);
    expect(find.bySemanticsLabel('gotas 1 de 3'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('clube continua sem anúncio; recomeçar zera a fase', (
    tester,
  ) async {
    final s = await montar(tester, const Size(360, 640));
    s.progresso
      ..marcarTutorial('regras')
      ..definirClube(true);
    await tocar(tester, 'Jogar · Fase 1');
    for (final c in ['C1', 'C2', 'C4']) {
      await errar(tester, 'casa L1 $c');
    }
    expect(find.text('A água esfriou!'), findsOneWidget);
    expect(find.bySemanticsLabel('Continuar (+1 gota)'), findsOneWidget);
    await tocar(tester, 'Continuar (+1 gota)');
    expect(find.text('Anúncio (simulado)'), findsNothing);
    expect(find.bySemanticsLabel('gotas 1 de 3'), findsOneWidget);

    // Mais um erro trava de novo; desta vez, recomeçar.
    await errar(tester, 'casa L1 C5');
    expect(find.text('A água esfriou!'), findsOneWidget);
    await tocar(tester, 'Recomeçar a fase');
    expect(find.text('A água esfriou!'), findsNothing);
    expect(find.bySemanticsLabel('gotas 3 de 3'), findsOneWidget);
    expect(find.bySemanticsLabel('casa L1 C1 livre'), findsOneWidget);
    expect(find.bySemanticsLabel('Tempo 0:00'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
