import 'dart:io';

import 'package:capi_termas/core/partida.dart';
import 'package:capi_termas/main.dart';
import 'package:capi_termas/screens/jogo.dart';
import 'package:capi_termas/ui/desenhos.dart';
import 'package:capi_termas/ui/tabuleiro.dart';
import 'package:capi_termas/ui/festa_do_tabuleiro.dart';
import 'package:capi_termas/servicos.dart';
import 'package:capi_termas/services/anuncios.dart';
import 'package:capi_termas/services/loja.dart';
import 'package:capi_termas/services/progresso.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
      // Cartões das regras na primeira fase: o objetivo e os dois toques.
      expect(find.text('Cadê as capivaras?'), findsOneWidget);
      await tocar(tester, find.text('Entendi!'));
      expect(find.text('Cadê as capivaras?'), findsNothing);
      Finder noCartao(String t) =>
          find.descendant(of: find.byType(Dialog), matching: find.text(t));
      expect(noCartao('1 toque: aqui não tem capi'), findsOneWidget);
      await tocar(tester, find.text('Entendi!'));
      expect(noCartao('2 toques: achei o capi!'), findsOneWidget);
      await tocar(tester, find.text('Entendi!'));
      expect(find.text('Entendi!'), findsNothing);
      expect(s.progresso.viuTutorial('regras'), isTrue);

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

      // Lupas inteiras na barra de cima.
      expect(find.bySemanticsLabel('lupas 3 de 3'), findsOneWidget);

      // Toque duplo (na casa certa da linha 1): livre → vazia → capivara;
      // um desfazer volta a livre.
      await tocar(tester, 'casa L1 C3 livre', quadros: 1);
      expect(find.bySemanticsLabel('casa L1 C3 vazia'), findsOneWidget);
      await tocar(tester, 'casa L1 C3 vazia', quadros: 1);
      expect(find.bySemanticsLabel('casa L1 C3 capivara'), findsOneWidget);
      await tocar(tester, 'Desfazer', quadros: 1);
      expect(find.bySemanticsLabel('casa L1 C3 livre'), findsOneWidget);
      expect(find.bySemanticsLabel('lupas 3 de 3'), findsOneWidget);

      // Dica: aparece o cartão e "Aplicar" funciona.
      await tocar(tester, 'Dica, 1 em estoque', quadros: 3);
      expect(find.bySemanticsLabel('Aplicar'), findsOneWidget);
      expect(s.progresso.dicas, 0);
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
      expect(find.text('Achou todos!'), findsOneWidget);
      expect(s.progresso.fases[1]!.estrelas, 2);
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
      ('Fases', 'Quintal'),
      ('Loja', 'Clube CapiFind'),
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

  testWidgets('ajudas: explica, usa, e sem estoque só oferece o vídeo', (
    tester,
  ) async {
    final s = await montar(tester, const Size(360, 640));
    s.progresso.marcarTutorial('regras');
    await tocar(tester, 'Jogar · Fase 1');
    // Sem erro, "Voltar erro" não gasta nada.
    await tocar(tester, 'Voltar erro, 1 em estoque');
    expect(
      find.text('Nenhum erro para apagar. Continue assim!'),
      findsOneWidget,
    );
    // Primeira vez: o cartão explica; "Agora não" não gasta.
    await tocar(tester, 'Achar capi, 1 em estoque');
    await tocar(tester, 'Agora não');
    expect(find.bySemanticsLabel('Achar capi, 1 em estoque'), findsOneWidget);
    await tocar(tester, 'Achar capi, 1 em estoque');
    await tocar(tester, 'Usar agora');
    expect(find.bySemanticsLabel(RegExp('^casa .* capivara')), findsOneWidget);
    // Sem estoque: vídeo.
    await tocar(tester, 'Achar capi, 0 em estoque');
    // "Ir à loja" abre a loja com o pacote; voltar não gasta nada.
    await tocar(tester, 'Ir à loja');
    expect(find.text('Dicas e ajudas', skipOffstage: false), findsOneWidget);
    await tocar(tester, 'Voltar');
    await tocar(tester, 'Achar capi, 0 em estoque');
    await tocar(tester, 'Ver anúncio e usar');
    for (var i = 0; i < 35; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tocar(tester, 'Fechar anúncio');
    expect(
      find.bySemanticsLabel(RegExp('^casa .* capivara')),
      findsNWidgets(2),
    );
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

  testWidgets('errar 3 vezes → acabaram as lupas → continuar com anúncio', (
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
    expect(find.bySemanticsLabel('lupas 2 de 3'), findsOneWidget);
    await errar(tester, 'casa L1 C2');
    expect(find.bySemanticsLabel('lupas 1 de 3'), findsOneWidget);
    await errar(tester, 'casa L1 C4');
    expect(find.bySemanticsLabel('lupas 0 de 3'), findsOneWidget);
    expect(find.text('Acabaram as lupas!'), findsOneWidget);
    expect(find.bySemanticsLabel('Recomeçar a fase'), findsOneWidget);

    await tocar(tester, 'Ver anúncio e continuar (+1 lupa)');
    expect(find.text('Anúncio (simulado)'), findsOneWidget);
    expect(find.text('Assista até o fim para ganhar 1 lupa.'), findsOneWidget);
    for (var i = 0; i < 35; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tocar(tester, 'Fechar anúncio');
    expect(find.text('Acabaram as lupas!'), findsNothing);
    expect(find.bySemanticsLabel('lupas 1 de 3'), findsOneWidget);
    // O tabuleiro ficou como estava.
    expect(find.bySemanticsLabel('casa L1 C3 capivara'), findsOneWidget);
    for (final c in ['C1', 'C2', 'C4']) {
      expect(find.bySemanticsLabel('casa L1 $c vazia'), findsOneWidget);
    }
    // E dá para continuar jogando.
    await tocar(tester, 'casa L2 C1 livre', quadros: 1);
    expect(find.bySemanticsLabel('casa L2 C1 vazia'), findsOneWidget);
    // Passada a janela do toque duplo (relógio de verdade), outro toque
    // tira a folhinha em vez de pôr capivara.
    await tester.runAsync(
      () => Future<void>.delayed(
        janelaDoToqueDuplo + const Duration(milliseconds: 100),
      ),
    );
    await tocar(tester, 'casa L2 C1 vazia', quadros: 1);
    expect(find.bySemanticsLabel('casa L2 C1 livre'), findsOneWidget);
    expect(find.bySemanticsLabel('lupas 1 de 3'), findsOneWidget);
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
    expect(find.text('Acabaram as lupas!'), findsOneWidget);
    expect(find.bySemanticsLabel('Continuar (+1 lupa)'), findsOneWidget);
    await tocar(tester, 'Continuar (+1 lupa)');
    expect(find.text('Anúncio (simulado)'), findsNothing);
    expect(find.bySemanticsLabel('lupas 1 de 3'), findsOneWidget);

    // Mais um erro trava de novo; desta vez, recomeçar.
    await errar(tester, 'casa L1 C5');
    expect(find.text('Acabaram as lupas!'), findsOneWidget);
    await tocar(tester, 'Recomeçar a fase');
    expect(find.text('Acabaram as lupas!'), findsNothing);
    expect(find.bySemanticsLabel('lupas 3 de 3'), findsOneWidget);
    expect(find.bySemanticsLabel('casa L1 C1 livre'), findsOneWidget);
    expect(find.bySemanticsLabel('Tempo 0:00'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('tutorial dos toques: a casa de exemplo responde ao jogador', (
    tester,
  ) async {
    await montar(tester, const Size(360, 640));
    await tocar(tester, 'Jogar · Fase 1');
    await tocar(tester, find.text('Entendi!'));
    // 1 toque: folhinha; outro toque tira.
    expect(find.byType(DemoDoToque), findsOneWidget);
    await tester.tap(find.byType(DemoDoToque));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('folha')), findsOneWidget);
    await tester.runAsync(
      () => Future<void>.delayed(
        janelaDoToqueDuplo + const Duration(milliseconds: 50),
      ),
    );
    await tester.tap(find.byType(DemoDoToque));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('folha')), findsNothing);
    await tocar(tester, find.text('Entendi!'));
    // 2 toques rápidos: a capivara aparece.
    await tester.tap(find.byType(DemoDoToque));
    await tester.pump(const Duration(milliseconds: 40));
    await tester.tap(find.byType(DemoDoToque));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('capi')), findsOneWidget);
    await tocar(tester, find.text('Entendi!'));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('primeira vitória guiada: aponta até vencer e não volta', (
    tester,
  ) async {
    final s = await montar(tester, const Size(360, 640));
    s.progresso.marcarTutorial('regras');
    await tocar(tester, 'Jogar · Fase 1');
    final p = s.fases.campanha[0];
    expect(
      find.text('Cor azul: só sobrou esta casa. Toque 2 vezes nela!'),
      findsOneWidget,
    );
    // Com uma dica aberta, só a dica aparece.
    await tocar(tester, 'Dica, 1 em estoque', quadros: 3);
    expect(find.byType(DestaqueDaGuia), findsNothing);
    await tocar(tester, 'Fechar dica');
    // Segue o brilho com toques lentos (relógio de verdade).
    for (var i = 0; i < p.n; i++) {
      expect(find.byType(DestaqueDaGuia), findsOneWidget);
      await tester.tapAt(tester.getCenter(find.byType(DestaqueDaGuia)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.text('Isso! Agora toque de novo na mesma casa.'),
        findsOneWidget,
      );
      await tester.runAsync(
        () => Future<void>.delayed(
          janelaDoToqueDuplo + const Duration(milliseconds: 50),
        ),
      );
      await tester.tapAt(tester.getCenter(find.byType(DestaqueDaGuia)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Achou todos!'), findsOneWidget);
    // Na fase 2 não há guia, nem na fase 1 jogada de novo.
    await tocar(tester, 'Próxima fase', quadros: 8);
    expect(find.text('Fase 2'), findsOneWidget);
    expect(find.byType(DestaqueDaGuia), findsNothing);
    await tester.pumpWidget(const SizedBox());
    expect(partidaGuiada(fase: 1, venceuAFase1: false), isTrue);
    expect(partidaGuiada(fase: 1, venceuAFase1: true), isFalse);
    expect(partidaGuiada(fase: 2, venceuAFase1: false), isFalse);
    expect(partidaGuiada(venceuAFase1: false), isFalse);
  });

  test('legenda dos toques: só nas primeiras fases', () {
    for (final f in [1, 2, 3]) {
      expect(mostrarLegendaDosToques(fase: f, concluidas: 40), isTrue);
    }
    expect(mostrarLegendaDosToques(fase: 4, concluidas: 0), isFalse);
    expect(mostrarLegendaDosToques(fase: 30, concluidas: 29), isFalse);
    // Fase do dia: depende de quantas fases o jogador já fez.
    expect(mostrarLegendaDosToques(concluidas: 0), isTrue);
    expect(mostrarLegendaDosToques(concluidas: 3), isFalse);
  });

  testWidgets('legenda dos toques aparece na fase 2 e some na fase 4', (
    tester,
  ) async {
    final s = await montar(tester, const Size(360, 640));
    s.progresso.marcarTutorial('regras');
    for (var f = 1; f <= 3; f++) {
      s.progresso.registrarFase(f, const Duration(seconds: 30), 0, erros: 0);
    }
    await tester.pump();
    await tocar(tester, 'Fases');
    await tocar(tester, RegExp(r'^Fase 2,'));
    expect(find.text('1 toque: aqui não tem capi'), findsOneWidget);
    expect(find.text('2 toques: achei o capi!'), findsOneWidget);
    expect(find.byType(IconeDoToque), findsNWidgets(2));
    // Pôr uma capivara não tira a legenda.
    await tocar(tester, 'Voltar');
    await tocar(tester, RegExp(r'^Fase 4,'));
    expect(find.text('1 toque: aqui não tem capi'), findsNothing);
    expect(
      find.text('Uma capivara por linha, coluna e cor, sem encostar.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('erro: balão perto da casa, sem cobrir os botões, e anúncio', (
    tester,
  ) async {
    final anuncios = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (msg) async {
        anuncios.add(msg);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(
            SystemChannels.accessibility,
            null,
          ),
    );
    final s = await montar(tester, const Size(360, 640));
    s.progresso.marcarTutorial('regras');
    await tocar(tester, 'Jogar · Fase 1');
    // Linha 3, coluna 1: não é a capivara da fase 1.
    await tocar(tester, 'casa L3 C1 livre', quadros: 1);
    await tocar(tester, 'casa L3 C1 vazia', quadros: 2);
    final balao = find.text('Não tem capi aqui!');
    expect(balao, findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    // Perto da casa errada e dentro do tabuleiro.
    final casa = tester.getRect(find.bySemanticsLabel('casa L3 C1 vazia'));
    final r = tester.getRect(find.byType(BalaoDeErro));
    final canto = tester.getRect(find.bySemanticsLabel('casa L1 C1 livre'));
    final fim = tester.getRect(find.bySemanticsLabel('casa L5 C5 livre'));
    expect(r.bottom, lessThanOrEqualTo(casa.top));
    expect(casa.top - r.bottom, lessThan(20));
    expect(r.left, greaterThanOrEqualTo(canto.left));
    expect(r.right, lessThanOrEqualTo(fim.right));
    expect(r.top, greaterThanOrEqualTo(canto.top));
    // Não bloqueia toques: a casa embaixo do balão continua respondendo.
    final debaixo = tester.getRect(find.bySemanticsLabel('casa L2 C1 livre'));
    expect(r.overlaps(debaixo), isTrue);
    await tester.tapAt(r.center);
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.bySemanticsLabel(RegExp(r'^casa L2 C[12] vazia')),
      findsOneWidget,
    );
    // O leitor de tela ouviu o aviso.
    expect(anuncios.toString(), contains('Não tem capi aqui!'));
    // Some sozinho.
    await tester.pump(duracaoDoBalao);
    await tester.pump(const Duration(milliseconds: 100));
    expect(balao, findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('erro na primeira linha: o balão fica embaixo da casa', (
    tester,
  ) async {
    final s = await montar(tester, const Size(360, 640));
    s.progresso.marcarTutorial('regras');
    await tocar(tester, 'Jogar · Fase 1');
    await tocar(tester, 'casa L1 C1 livre', quadros: 1);
    await tocar(tester, 'casa L1 C1 vazia', quadros: 2);
    final casa = tester.getRect(find.bySemanticsLabel('casa L1 C1 vazia'));
    final r = tester.getRect(find.byType(BalaoDeErro));
    expect(r.top, greaterThanOrEqualTo(casa.bottom));
    expect(r.left, greaterThanOrEqualTo(casa.left - 1));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('sem animações, o balão aparece inteiro e também some', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final s = await montar(tester, const Size(360, 640));
    s.progresso.marcarTutorial('regras');
    await tocar(tester, 'Jogar · Fase 1');
    await tocar(tester, 'casa L3 C1 livre', quadros: 1);
    await tocar(tester, 'casa L3 C1 vazia', quadros: 1);
    final opacidade = tester.widget<Opacity>(
      find
          .ancestor(
            of: find.byType(BalaoDeErro),
            matching: find.byType(Opacity),
          )
          .first,
    );
    expect(opacidade.opacity, 1);
    await tester.pump(duracaoDoBalao);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(BalaoDeErro), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  group('festa do tabuleiro na vitória', () {
    /// Abre a fase 1 e acha todas as capivaras.
    Future<void> vencer(WidgetTester tester) async {
      final s = await montar(tester, const Size(360, 640));
      s.progresso.marcarTutorial('regras');
      await tocar(tester, 'Jogar · Fase 1');
      final p = s.fases.campanha[0];
      for (var r = 0; r < p.n; r++) {
        final casa = 'casa L${r + 1} C${p.solucao[r] + 1}';
        await tocar(tester, '$casa livre', quadros: 1);
        await tocar(tester, '$casa vazia', quadros: 1);
      }
    }

    testWidgets('os quadradinhos viram e depois vem a comemoração', (
      tester,
    ) async {
      await vencer(tester);
      expect(find.byType(FestaDoTabuleiro), findsOneWidget);
      expect(find.text('Achou todos!'), findsNothing);
      await tester.pump(const Duration(milliseconds: 900));
      expect(find.text('Achou todos!'), findsNothing);
      await tester.pump(duracaoDaFesta);
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Achou todos!'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('um toque pula a festa, mas não logo no começo', (
      tester,
    ) async {
      await vencer(tester);
      await tester.tap(find.byType(FestaDoTabuleiro));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Achou todos!'), findsNothing);
      await tester.tap(find.byType(FestaDoTabuleiro));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Achou todos!'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('com "reduzir movimento", o tabuleiro fica parado', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await vencer(tester);
      expect(find.byType(FestaDoTabuleiro), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Achou todos!'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('marcar automático do Clube', () {
    /// Libera as fases até [fase] e já mostra os tutoriais.
    void prepararAte(Servicos s, int fase) {
      s.progresso.marcarTutorial('regras');
      for (var f = 1; f < fase; f++) {
        s.progresso.registrarFase(f, const Duration(seconds: 30), 0, erros: 0);
      }
    }

    Future<void> abrir(WidgetTester tester, int fase) async {
      await tester.pump();
      await tocar(tester, 'Fases');
      await tocar(tester, RegExp('^Fase $fase,'));
      expect(find.text('Fase $fase'), findsOneWidget);
    }

    final cadeado = find.byKey(const ValueKey('cadeado'));

    testWidgets('fase grátis: liga sem anúncio, sem cadeado', (tester) async {
      final s = await montar(tester, const Size(360, 640));
      prepararAte(s, 5);
      s.progresso.definirMarcarAutomatico(true);
      await abrir(tester, 5);
      expect(find.bySemanticsLabel('Marcar automático ligado'), findsOneWidget);
      expect(cadeado, findsNothing);
      await tocar(tester, 'Marcar automático ligado');
      await tocar(tester, 'Marcar automático desligado');
      expect(find.text('Anúncio (simulado)'), findsNothing);
      expect(find.bySemanticsLabel('Marcar automático ligado'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
      'bloqueado → anúncio → liberado na partida, e só nela; a preferência '
      'fica guardada',
      (tester) async {
        final s = await montar(tester, const Size(360, 640));
        prepararAte(s, 6);
        // Preferência ligada (de quando era do Clube) e "Sem anúncios":
        // nada disso liga o Automático na fase 6.
        s.progresso
          ..definirMarcarAutomatico(true)
          ..definirSemAnuncios(true);
        await abrir(tester, 6);
        final bloqueado = find.bySemanticsLabel(
          'Marcar automático, recurso do Clube',
        );
        expect(bloqueado, findsOneWidget);
        expect(cadeado, findsOneWidget);
        expect(s.progresso.marcarAutomatico, isTrue);

        // "Agora não": continua bloqueado.
        await tocar(tester, bloqueado);
        expect(find.text('Marcar automático'), findsOneWidget);
        expect(find.bySemanticsLabel('Conhecer o Clube'), findsOneWidget);
        await tocar(tester, 'Agora não');
        expect(bloqueado, findsOneWidget);

        // Anúncio assistido até o fim: liga.
        await tocar(tester, bloqueado);
        await tocar(tester, 'Ver anúncio e liberar o Automático nesta fase');
        expect(find.text('Anúncio (simulado)'), findsOneWidget);
        expect(
          find.text('Assista até o fim para ganhar o Automático nesta fase.'),
          findsOneWidget,
        );
        for (var i = 0; i < 35; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tocar(tester, 'Fechar anúncio');
        expect(
          find.bySemanticsLabel('Marcar automático ligado'),
          findsOneWidget,
        );
        expect(cadeado, findsNothing);
        expect(find.text('Automático liberado nesta fase!'), findsOneWidget);

        // O aviso some sozinho (ele fica sobre a barra de botões).
        await tester.pump(const Duration(seconds: 3));
        await tester.pump(const Duration(seconds: 1));

        // Desliga e liga de novo na mesma partida: sem outro anúncio.
        await tocar(tester, 'Marcar automático ligado');
        expect(cadeado, findsNothing);
        await tocar(tester, 'Marcar automático desligado');
        expect(find.text('Anúncio (simulado)'), findsNothing);
        expect(
          find.bySemanticsLabel('Marcar automático ligado'),
          findsOneWidget,
        );

        // Outra partida da fase 6: volta a ficar bloqueado.
        await tocar(tester, 'Voltar');
        await tocar(tester, RegExp('^Fase 6,'));
        expect(bloqueado, findsOneWidget);
        expect(s.progresso.marcarAutomatico, isTrue);
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets('Clube: começa ligado pela preferência, em qualquer fase', (
      tester,
    ) async {
      final s = await montar(tester, const Size(360, 640));
      prepararAte(s, 6);
      s.progresso
        ..definirMarcarAutomatico(true)
        ..definirClube(true);
      await abrir(tester, 6);
      expect(find.bySemanticsLabel('Marcar automático ligado'), findsOneWidget);
      expect(cadeado, findsNothing);
      // Deixou de ser do Clube: a próxima partida respeita a regra.
      s.progresso.definirClube(false);
      await tocar(tester, 'Voltar');
      await tocar(tester, RegExp('^Fase 6,'));
      expect(
        find.bySemanticsLabel('Marcar automático, recurso do Clube'),
        findsOneWidget,
      );
      expect(s.progresso.marcarAutomatico, isTrue);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('"Conhecer o Clube" leva à loja', (tester) async {
      final s = await montar(tester, const Size(360, 640));
      prepararAte(s, 6);
      await abrir(tester, 6);
      await tocar(tester, 'Marcar automático, recurso do Clube');
      await tocar(tester, 'Conhecer o Clube', quadros: 8);
      expect(find.text('Clube CapiFind'), findsOneWidget);
      expect(
        find.text(
          'Sem anúncios · dicas e ajudas ilimitadas · marcar automático · '
          'todas as fases do dia anteriores',
        ),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
    });
  });
}
