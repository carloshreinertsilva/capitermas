import 'dart:io';

import 'package:capi_termas/core/ajudas.dart';
import 'package:capi_termas/core/mais_jogos.dart';
import 'package:capi_termas/core/puzzle.dart';
import 'package:capi_termas/core/solver.dart';
import 'package:capi_termas/screens/jogo.dart';
import 'package:capi_termas/screens/vitoria.dart';
import 'package:capi_termas/ui/tema.dart';
import 'package:capi_termas/l10n/de.dart';
import 'package:capi_termas/l10n/en.dart';
import 'package:capi_termas/l10n/es.dart';
import 'package:capi_termas/l10n/fr.dart';
import 'package:capi_termas/l10n/it.dart';
import 'package:capi_termas/l10n/idioma.dart';
import 'package:capi_termas/main.dart';
import 'package:capi_termas/servicos.dart';
import 'package:capi_termas/services/anuncios.dart';
import 'package:capi_termas/services/loja.dart';
import 'package:capi_termas/services/progresso.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Todo texto que o código passa a `tr`/`trN` (e que o resolvedor marca
/// com `textoTr`), como escrito (em português).
Set<String> textosNoCodigo() {
  final literal = RegExp(
    "'(?:[^'\\\\]|\\\\.)*'"
    r'|"(?:[^"\\]|\\.)*"',
  );
  final chamada = RegExp(r'\b(?:trN?|textoTr)\(');
  final out = <String>{};
  for (final f in Directory('lib').listSync(recursive: true)) {
    if (f is! File || !f.path.endsWith('.dart')) continue;
    if (f.path.contains(
      '${Platform.pathSeparator}l10n${Platform.pathSeparator}',
    )) {
      continue;
    }
    final src = f.readAsStringSync();
    for (final m in chamada.allMatches(src)) {
      // Os argumentos de texto logo depois da chamada (trN tem dois), cada
      // um possivelmente partido em literais vizinhos.
      var i = m.end;
      final ehN = src.substring(m.start, m.end).startsWith('trN');
      if (ehN) {
        i = src.indexOf(',', i) + 1; // pula a contagem
      }
      for (var arg = 0; arg < (ehN ? 2 : 1); arg++) {
        final buf = StringBuffer();
        var achou = false;
        while (true) {
          while (i < src.length && ' \n\r\t'.contains(src[i])) {
            i++;
          }
          final lit = literal.matchAsPrefix(src, i);
          if (lit == null) break;
          achou = true;
          buf.write(_desescapar(lit[0]!.substring(1, lit[0]!.length - 1)));
          i = lit.end;
        }
        if (!achou) break; // não é literal: conferido à parte abaixo
        out.add(buf.toString());
        while (i < src.length && ' \n\r\t'.contains(src[i])) {
          i++;
        }
        if (i < src.length && src[i] == ',') i++;
      }
    }
  }
  return out;
}

String _desescapar(String s) => s
    .replaceAll(r"\'", "'")
    .replaceAll(r'\"', '"')
    .replaceAll(r'\n', '\n')
    .replaceAll(r'\$', r'$')
    .replaceAll(r'\\', r'\');

/// Textos traduzidos por variável (não literal no `tr`): o catálogo da
/// loja, os blocos de fases, os dias da semana, os nomes das cores e as
/// frases dos outros jogos.
Set<String> textosPorVariavel() => {
  for (final p in catalogo) ...[p.nome, p.descricao],
  for (final j in outrosJogos) j.frase,
  for (final b in blocos) ...[b.titulo, b.subtitulo],
  ...['segunda', 'terça', 'quarta', 'quinta', 'sexta', 'sábado', 'domingo'],
  ...nomesDasCores,
};

/// Monta o app com os serviços simulados (como em telas_test.dart).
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

Future<void> tocar(WidgetTester tester, Object alvo, {int quadros = 6}) async {
  await tester.tap(
    alvo is Finder ? alvo : find.bySemanticsLabel(alvo as Pattern),
  );
  for (var i = 0; i < quadros; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Textos cortados (com mais linhas do que cabem) na tela atual.
List<String> textosCortados(WidgetTester tester) {
  final out = <String>[];
  void visitar(RenderObject r) {
    if (r is RenderParagraph && r.didExceedMaxLines) {
      out.add(r.text.toPlainText());
    }
    r.visitChildren(visitar);
  }

  for (final v in tester.binding.renderViews) {
    visitar(v);
  }
  return out;
}

void main() {
  tearDown(() {
    Lingua.atual.value = Idioma.pt;
  });

  // Os idiomas traduzidos (todos menos o português, que é o original).
  final traduzidos = [
    for (final i in Idioma.values)
      if (i != Idioma.pt) i,
  ];

  test('idiomas: todo texto do jogo tem tradução em todos os idiomas', () {
    final textos = {...textosNoCodigo(), ...textosPorVariavel()};
    expect(textos.length, greaterThan(150));
    for (final idioma in traduzidos) {
      final faltam = [
        for (final t in textos)
          if (!idioma.tabela.containsKey(t)) t,
      ];
      expect(faltam, isEmpty, reason: 'faltam em ${idioma.nome}');
    }
  });

  test('idiomas: as traduções mantêm os mesmos {campos}', () {
    final campo = RegExp(r'\{\w+\}');
    Set<String> campos(String s) =>
        campo.allMatches(s).map((m) => m[0]!).toSet();
    for (final idioma in traduzidos) {
      for (final e in idioma.tabela.entries) {
        expect(
          campos(e.value),
          campos(e.key),
          reason: '${idioma.name}: ${e.key}',
        );
      }
    }
  });

  test('idiomas: todos têm as mesmas chaves do inglês', () {
    for (final idioma in traduzidos) {
      expect(idioma.tabela.keys.toSet(), en.keys.toSet(), reason: idioma.name);
    }
  });

  test('idiomas: nenhuma tradução ficou igual à chave por engano', () {
    // Palavras que são iguais de propósito em algum idioma.
    const iguais = {
      'rosa',
      'verde',
      'bege',
      'magenta',
      'Tempo',
      'Labirinto',
      'Tempo {t}',
      'Clube',
      'Fase {n}',
      '{estrelas} em {tempo}',
      'Capi Chef',
      'Capi Pirata',
      'Super Capi',
    };
    for (final idioma in [Idioma.fr, Idioma.de, Idioma.it]) {
      for (final e in idioma.tabela.entries) {
        if (iguais.contains(e.key)) continue;
        expect(e.value, isNot(e.key), reason: '${idioma.name}: ${e.key}');
      }
    }
  });

  test('idiomas: os botões que os testes acham pelo começo do rótulo', () {
    // "Assinar {produto}, {preco}" é procurado pelo texto antes do
    // primeiro campo: ele não pode ser vazio.
    for (final idioma in traduzidos) {
      expect(
        idioma.tabela['Assinar {produto}, {preco}']!.split('{').first,
        isNotEmpty,
        reason: idioma.name,
      );
    }
  });

  test('tr troca o texto, os campos e o plural', () {
    expect(tr('Fase {n}', {'n': 3}), 'Fase 3');
    Lingua.atual.value = Idioma.en;
    expect(tr('Fase {n}', {'n': 3}), 'Level 3');
    expect(trN(1, '{n} dica', '{n} dicas'), '1 hint');
    expect(trN(4, '{n} dica', '{n} dicas'), '4 hints');
    Lingua.atual.value = Idioma.es;
    expect(trN(0, '{n} estrela', '{n} estrelas'), '0 estrellas');
    expect(dataNoIdioma(DateTime(2026, 12, 8)), '08/12/2026');
    expect(diaDaSemana(DateTime.monday), 'lunes');
    Lingua.atual.value = Idioma.en;
    expect(dataNoIdioma(DateTime(2026, 12, 8)), 'Dec 8, 2026');
    Lingua.atual.value = Idioma.fr;
    expect(tr('Fase {n}', {'n': 3}), 'Niveau 3');
    expect(trN(1, '{n} estrela', '{n} estrelas'), '1 étoile');
    expect(trN(2, '{n} estrela', '{n} estrelas'), '2 étoiles');
    expect(dataNoIdioma(DateTime(2026, 12, 8)), '08/12/2026');
    expect(diaDaSemana(DateTime.monday), 'lundi');
    Lingua.atual.value = Idioma.de;
    expect(trN(1, '{n} dica', '{n} dicas'), '1 Tipp');
    expect(trN(5, '{n} dica', '{n} dicas'), '5 Tipps');
    expect(dataNoIdioma(DateTime(2026, 12, 8)), '08.12.2026');
    expect(diaDaSemana(DateTime.monday), 'Montag');
    Lingua.atual.value = Idioma.it;
    expect(trN(3, '{n} estrela', '{n} estrelas'), '3 stelle');
    expect(dataNoIdioma(DateTime(2026, 12, 8)), '08/12/2026');
    expect(diaDaSemana(DateTime.monday), 'lunedì');
  });

  test('as dicas do resolvedor saem traduzidas com os números', () {
    final fases = Fases.doJson(File('assets/fases.json').readAsStringSync());
    final l = Logica(fases.campanha[0]);
    final passo = l.proximoPasso(l.estadoInicial())!;
    expect(passo.textoPronto, isNot(contains('{')));
    Lingua.atual.value = Idioma.en;
    final ingles = tr(passo.texto, passo.args);
    expect(ingles, isNot(contains('{')));
    expect(ingles, isNot(equals(passo.textoPronto)));
  });

  test('as dicas chamam a cor pelo nome, traduzido', () {
    // Uma cor para cada cor do tabuleiro, na mesma ordem.
    expect(nomesDasCores.length, Tema.piscinas.length);
    final fases = Fases.doJson(File('assets/fases.json').readAsStringSync());
    // Procura, nas fases, uma dica que cite uma cor.
    Passo? comCor;
    for (final p in fases.campanha) {
      final l = Logica(p);
      final st = l.estadoInicial();
      for (var i = 0; i < 80 && comCor == null; i++) {
        final passo = l.proximoPasso(st);
        if (passo == null) break;
        if (passo.texto.contains('{cor}')) comCor = passo;
        l.aplicar(st, passo);
      }
      if (comCor != null) break;
    }
    expect(comCor, isNotNull);
    final passo = comCor!;
    final pt = tr(passo.texto, argsDaDica(passo.args));
    expect(pt, contains('cor ${passo.args['cor']}'));
    expect(pt, isNot(contains('cantinho')));
    Lingua.atual.value = Idioma.en;
    final ingles = tr(passo.texto, argsDaDica(passo.args));
    expect(ingles, contains(en[passo.args['cor']]!));
    expect(ingles, isNot(contains('{')));
    Lingua.atual.value = Idioma.es;
    final espanhol = tr(passo.texto, argsDaDica(passo.args));
    expect(espanhol, contains('color ${es[passo.args['cor']]!}'));
    for (final (idioma, tabela, palavra) in [
      (Idioma.fr, fr, 'couleur'),
      (Idioma.de, de, 'Farbe'),
      (Idioma.it, it, 'colore'),
    ]) {
      Lingua.atual.value = idioma;
      final texto = tr(passo.texto, argsDaDica(passo.args));
      expect(texto, contains('$palavra ${tabela[passo.args['cor']]!}'));
      expect(texto, isNot(contains('{')));
    }
  });

  group('idioma automático', () {
    final antes = Lingua.aparelho;
    tearDown(() => Lingua.aparelho = antes);

    test('segue o aparelho, e qualquer outro idioma fica em inglês', () {
      for (final (codigo, idioma) in [
        ('pt', Idioma.pt),
        ('es', Idioma.es),
        ('en', Idioma.en),
        ('fr', Idioma.fr),
        ('de', Idioma.de),
        ('it', Idioma.it),
        ('ja', Idioma.en),
        ('ru', Idioma.en),
      ]) {
        Lingua.aparelho = () => codigo;
        expect(escolherIdioma(idiomaAutomatico), idioma, reason: codigo);
      }
    });

    test('a escolha das configurações vale mais que o aparelho', () {
      Lingua.aparelho = () => 'es';
      expect(escolherIdioma('pt'), Idioma.pt);
      expect(escolherIdioma('en'), Idioma.en);
      expect(escolherIdioma('qualquer'), Idioma.es);
    });
  });

  test('o idioma escolhido fica salvo no progresso', () async {
    SharedPreferences.setMockInitialValues({});
    final p = await Progresso.carregar();
    expect(p.idioma, idiomaAutomatico);
    p.definirIdioma('es');
    await Future<void>.delayed(Duration.zero);
    final deNovo = await Progresso.carregar();
    expect(deNovo.idioma, 'es');
  });

  testWidgets('seletor de idioma troca o app na hora', (tester) async {
    final antes = Lingua.aparelho;
    addTearDown(() => Lingua.aparelho = antes);
    Lingua.aparelho = () => 'es';
    final s = await montar(tester, const Size(360, 640));
    await tocar(tester, 'Configurações');
    expect(find.text('Idioma'), findsOneWidget);

    await tocar(tester, 'Idioma: English');
    expect(s.progresso.idioma, 'en');
    expect(Lingua.idioma, Idioma.en);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);

    // Os idiomas novos também aparecem no seletor, cada um no seu nome.
    await tocar(tester, 'Language: Deutsch');
    expect(s.progresso.idioma, 'de');
    expect(find.text('Einstellungen'), findsOneWidget);
    await tocar(tester, 'Sprache: Français');
    expect(find.text('Réglages'), findsOneWidget);
    await tocar(tester, 'Langue\u00A0: Italiano');
    expect(find.text('Impostazioni'), findsOneWidget);
    await tocar(tester, 'Lingua: English');
    expect(find.text('Settings'), findsOneWidget);

    // Automático: volta ao idioma do aparelho (espanhol).
    await tocar(tester, 'Language: Auto');
    expect(s.progresso.idioma, idiomaAutomatico);
    expect(find.text('Ajustes'), findsOneWidget);

    await tocar(tester, 'Idioma: Português');
    expect(find.text('Configurações'), findsOneWidget);
    await tocar(tester, 'Voltar');
    expect(find.bySemanticsLabel('Jogar · Fase 1'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  // As telas em todos os idiomas, nos tamanhos dos testes de tela: um
  // texto que não cabe faz o teste falhar (estouro de layout).
  for (final idioma in Idioma.values) {
    for (final tela in const [Size(360, 640), Size(430, 932)]) {
      testWidgets(
        'telas em ${idioma.name} cabem em ${tela.width}×${tela.height}',
        (tester) async {
          final s = await montar(tester, tela);
          Lingua.atual.value = idioma;
          await tester.pump();
          String t(String pt, [Map<String, Object?> a = const {}]) => tr(pt, a);

          // Menus.
          void conferir() => expect(textosCortados(tester), isEmpty);
          conferir();
          for (final botao in ['Fases', 'Loja', 'Configurações']) {
            await tocar(tester, t(botao));
            conferir();
            if (botao == 'Configurações') {
              // Na tela pequena, "Como jogar" fica mais abaixo na lista.
              await tester.scrollUntilVisible(
                find.bySemanticsLabel(t('Como jogar')),
                200,
                scrollable: find.byType(Scrollable).first,
              );
              await tester.ensureVisible(
                find.bySemanticsLabel(t('Como jogar')),
              );
              await tester.pump();
              await tocar(tester, t('Como jogar'));
              expect(find.text(t('Como jogar')), findsWidgets);
              conferir();
              await tocar(tester, find.text(t('Entendi!')));
            }
            await tocar(tester, t('Voltar'));
          }
          await tocar(tester, RegExp('^${RegExp.escape(t('Fase do dia'))}'));
          expect(find.text(t('Últimos 7 dias')), findsOneWidget);
          conferir();

          // Fase do dia: cartão das regras e barra de cima com a data e o
          // nível da água.
          await tocar(tester, find.text(t('Jogar a de hoje')));
          expect(find.text(t('Cadê as capivaras?')), findsOneWidget);
          conferir();
          while (find.text(t('Entendi!')).evaluate().isNotEmpty) {
            conferir();
            await tocar(tester, find.text(t('Entendi!')));
          }
          expect(find.text(t('Fase do dia')), findsOneWidget);
          conferir();
          await tocar(tester, t('Voltar'));
          await tocar(tester, t('Voltar'));

          // Compra simulada.
          await tocar(tester, t('Loja'));
          final assinar = t('Assinar {produto}, {preco}').split('{').first;
          await tocar(
            tester,
            find.bySemanticsLabel(RegExp('^${RegExp.escape(assinar)}')).first,
          );
          expect(find.text(t('Compra simulada — confirmar?')), findsOneWidget);
          conferir();
          await tocar(tester, t('Cancelar compra'));
          await tocar(tester, t('Voltar'));

          // Partida: dica, sem dicas, recomeçar.
          await tocar(tester, t('Jogar · Fase {n}', {'n': 1}));
          conferir();
          await tocar(tester, t('Dica, {n} em estoque', {'n': 1}), quadros: 3);
          expect(find.bySemanticsLabel(t('Aplicar')), findsOneWidget);
          conferir();
          await tocar(tester, t('Fechar dica'));
          s.progresso.dicas = 0;
          await tester.pump(const Duration(seconds: 1));
          await tocar(tester, t('Dica, {n} em estoque', {'n': 0}));
          expect(find.text(t('Acabaram as dicas')), findsOneWidget);
          conferir();
          await tocar(tester, t('Agora não'));

          // Ajudas: o cartão com estoque e o sem estoque cabem na tela.
          for (final a in [Ajuda.capi, Ajuda.folhas]) {
            for (final n in [a.inicial, 0]) {
              s.progresso.ajudas[a] = n;
              s.progresso.gastarDica(); // redesenha a barra
              await tester.pump(const Duration(seconds: 1));
              await tocar(
                tester,
                t('{ajuda}, {n} em estoque', {'ajuda': t(a.nome), 'n': n}),
              );
              expect(
                find.bySemanticsLabel(
                  t(n > 0 ? 'Usar agora' : 'Ver anúncio e usar'),
                ),
                findsOneWidget,
              );
              conferir();
              await tocar(tester, t('Agora não'));
            }
          }

          // Três erros: a água esfria.
          for (final c in ['C1', 'C2', 'C4']) {
            await tocar(tester, 'casa L1 $c livre', quadros: 1);
            await tocar(tester, 'casa L1 $c vazia', quadros: 8);
          }
          expect(find.text(t('Acabaram as lupas!')), findsOneWidget);
          conferir();
          await tocar(tester, t('Recomeçar a fase'));

          // Vitória.
          final p = s.fases.campanha[0];
          for (var r = 0; r < p.n; r++) {
            final base = 'casa L${r + 1} C${p.solucao[r] + 1}';
            for (var i = 0; i < 2; i++) {
              final f = find.bySemanticsLabel(RegExp('^$base (livre|vazia)'));
              if (f.evaluate().isEmpty) break;
              await tester.tap(f);
              await tester.pump(const Duration(milliseconds: 50));
              conferir(); // a frase da partida guiada
            }
          }
          for (var i = 0; i < 20; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          expect(find.text(t('Achou todos!')), findsOneWidget);
          expect(find.bySemanticsLabel(t('Próxima fase')), findsOneWidget);
          conferir();
          await tester.pumpWidget(const SizedBox());
        },
      );
    }
  }

  // O cartão do Automático (fase 6, fora do Clube) em todos os idiomas.
  for (final idioma in Idioma.values) {
    testWidgets('cartão do Automático em ${idioma.name} cabe em 360×640', (
      tester,
    ) async {
      final s = await montar(tester, const Size(360, 640));
      s.progresso.marcarTutorial('regras');
      for (var f = 1; f < 6; f++) {
        s.progresso.registrarFase(f, const Duration(seconds: 30), 0, erros: 0);
      }
      Lingua.atual.value = idioma;
      await tester.pump();
      await tocar(tester, tr('Fases'));
      await tocar(
        tester,
        RegExp('^${RegExp.escape(tr('Fase {n}', {'n': 6}))},'),
      );
      await tocar(tester, tr('Marcar automático, recurso do Clube'));
      expect(find.text(tr('Marcar automático')), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          tr('Ver anúncio e liberar o Automático nesta fase'),
        ),
        findsOneWidget,
      );
      expect(textosCortados(tester), isEmpty);
      await tester.pumpWidget(const SizedBox());
    });
  }
  // A folha "Mais jogos" e o cartão de convite em todos os idiomas.
  for (final idioma in Idioma.values) {
    testWidgets('"Mais jogos" e convite em ${idioma.name} cabem em 360×640', (
      tester,
    ) async {
      final s = await montar(tester, const Size(360, 640));
      Lingua.atual.value = idioma;
      await tester.pump();
      await tocar(tester, tr('Mais jogos'));
      expect(find.text(tr('Já conhece nossos outros jogos?')), findsOneWidget);
      expect(textosCortados(tester), isEmpty);
      await tocar(tester, tr('Fechar'));

      // Convite: segundo dia de uso e cinco fases.
      s.progresso.primeiroDia = s.hoje.subtract(const Duration(days: 1));
      for (var f = 1; f <= 5; f++) {
        s.progresso.registrarFase(f, const Duration(seconds: 30), 0);
      }
      s.navegador.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => TelaVitoria(
            jogo: Jogo.fase(s.fases.campanha[5], 6),
            resultado: const ResultadoDaVitoria(
              estrelas: 3,
              premio: Ajuda.capi,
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
      final conhecer = find.bySemanticsLabel(
        tr('Conhecer {jogo}', {'jogo': 'CapiBlocks'}),
      );
      await tester.ensureVisible(conhecer);
      await tester.pump();
      expect(conhecer, findsOneWidget);
      expect(textosCortados(tester), isEmpty);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
