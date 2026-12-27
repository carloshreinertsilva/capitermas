import 'dart:io';

import 'package:capi_termas/core/partida.dart';
import 'package:capi_termas/core/puzzle.dart';
import 'package:capi_termas/core/solver.dart';
import 'package:capi_termas/servicos.dart';
import 'package:capi_termas/services/progresso.dart';
import 'package:flutter_test/flutter_test.dart';

final fases = Fases.doJson(File('assets/fases.json').readAsStringSync());

/// Toca até a casa ficar com a marca pedida.
void marcar(Partida pt, int c, int alvo) {
  for (var i = 0; i < 3 && pt.marcas[c] != alvo; i++) {
    pt.tocar(c);
  }
}

void main() {
  final f1 = fases.campanha[0];
  int casa(Puzzle p, int r, int k) => r * p.n + k;

  /// Casa da capivara da solução na linha [r].
  int certa(Puzzle p, int r) => casa(p, r, p.solucao[r]);

  /// Casas livres fora da solução, na ordem do tabuleiro.
  List<int> erradas(Puzzle p) => [
    for (var c = 0; c < p.casas; c++)
      if (!p.ehCapivaraDaSolucao(c)) c,
  ];

  group('erro acusado na hora', () {
    test('capivara errada não fica, a casa vira vazia e perde-se 1 gota', () {
      final pt = Partida(f1);
      expect(pt.gotas, gotasIniciais);
      final c = erradas(f1).first;
      var avisos = 0;
      pt.addListener(() => avisos++);
      pt.tocar(c); // livre → vazia (sem erro)
      expect(pt.gotas, 3);
      pt.tocar(c); // vazia → capivara: erro
      expect(pt.marcas[c], vazia);
      expect(pt.vaziasDeErro, {c});
      expect(pt.gotas, 2);
      expect(pt.erros, 1);
      expect(pt.eventoDeErro, 1);
      expect(pt.casaDoErro, c);
      expect(pt.capivaras, 0);
      expect(pt.conflitos, isEmpty);
      expect(avisos, 2);
      // A vazia do erro fica fixa: tocar de novo não faz nada.
      pt.tocar(c);
      expect(pt.marcas[c], vazia);
      expect(pt.gotas, 2);
    });

    test('vazia em casa da solução não é punida', () {
      final pt = Partida(f1);
      marcar(pt, certa(f1, 0), vazia);
      expect(pt.gotas, 3);
      expect(pt.erros, 0);
      pt.tocar(certa(f1, 0));
      expect(pt.marcas[certa(f1, 0)], capivara);
      expect(pt.gotas, 3);
    });

    test('arrasto nunca pune', () {
      final pt = Partida(f1);
      pt.comecarArrasto();
      for (var c = 0; c < f1.casas; c++) {
        pt.pintarVazia(c);
      }
      expect(pt.gotas, 3);
      expect(pt.erros, 0);
    });

    test('desfazer não devolve a gota nem tira a vazia do erro', () {
      final pt = Partida(f1);
      final c = erradas(f1).first;
      marcar(pt, certa(f1, 0), capivara);
      pt.tocar(c);
      pt.tocar(c); // toque duplo: erro
      // O "livre → vazia" do primeiro toque sai do histórico (não mudaria
      // nada); sobra só a capivara certa.
      pt.desfazer();
      expect(pt.marcas[certa(f1, 0)], desconhecida);
      expect(pt.marcas[c], vazia);
      expect(pt.gotas, 2);
      expect(pt.erros, 1);
      expect(pt.podeDesfazer, isFalse);
    });

    test('reiniciar limpa tudo menos as vazias de erro', () {
      final pt = Partida(f1);
      final c = erradas(f1).first;
      marcar(pt, c, vazia);
      pt.tocar(c); // erro
      expect(pt.limpo, isTrue);
      marcar(pt, certa(f1, 0), capivara);
      expect(pt.limpo, isFalse);
      pt.reiniciar();
      expect(pt.marcas[certa(f1, 0)], desconhecida);
      expect(pt.marcas[c], vazia);
      expect(pt.gotas, 2);
    });

    test('3 erros travam a partida e o tempo', () {
      var agora = DateTime(2026, 1, 1, 10);
      final pt = Partida(f1, relogio: () => agora);
      marcar(pt, certa(f1, 0), capivara);
      for (final c in erradas(f1).take(3)) {
        marcar(pt, c, vazia);
        pt.tocar(c);
      }
      expect(pt.gotas, 0);
      expect(pt.erros, 3);
      expect(pt.travada, isTrue);
      final antes = List.of(pt.marcas);
      // Toques, arrasto, desfazer, reiniciar e dica são ignorados.
      final livre = pt.marcas.indexOf(desconhecida);
      pt.tocar(livre);
      pt.comecarArrasto();
      pt.pintarVazia(livre);
      pt.desfazer();
      pt.reiniciar();
      expect(pt.pedirDica(), isNull);
      expect(pt.dicasUsadas, 0);
      expect(pt.marcas, antes);
      expect(pt.podeDesfazer, isFalse);
      // O tempo para enquanto está travada, mesmo se o app "voltar".
      final t = pt.tempo;
      agora = agora.add(const Duration(minutes: 3));
      pt.retomar();
      expect(pt.tempo, t);
    });

    test('continuar devolve 1 gota e mantém o tabuleiro', () {
      var agora = DateTime(2026, 1, 1, 10);
      final pt = Partida(f1, relogio: () => agora);
      marcar(pt, certa(f1, 0), capivara);
      for (final c in erradas(f1).take(3)) {
        marcar(pt, c, vazia);
        pt.tocar(c);
      }
      agora = agora.add(const Duration(seconds: 20));
      final antes = List.of(pt.marcas);
      final t = pt.tempo;
      pt.continuar();
      expect(pt.travada, isFalse);
      expect(pt.gotas, 1);
      expect(pt.erros, 3);
      expect(pt.marcas, antes);
      expect(pt.podeDesfazer, isTrue);
      agora = agora.add(const Duration(seconds: 5));
      expect(pt.tempo, t + const Duration(seconds: 5));
      // Continuar com gotas sobrando não faz nada.
      pt.continuar();
      expect(pt.gotas, 1);
      // Mais um erro trava de novo.
      final c = erradas(f1)[3];
      marcar(pt, c, vazia);
      pt.tocar(c);
      expect(pt.travada, isTrue);
    });

    test('recomeçar zera tabuleiro, gotas, tempo, erros e dicas', () {
      var agora = DateTime(2026, 1, 1, 10);
      final pt = Partida(f1, relogio: () => agora);
      pt.aplicarDica(pt.pedirDica()!);
      for (final c in erradas(f1).take(3)) {
        marcar(pt, c, vazia);
        pt.tocar(c);
      }
      agora = agora.add(const Duration(minutes: 2));
      pt.recomecar();
      expect(pt.marcas.every((m) => m == desconhecida), isTrue);
      expect(pt.vaziasDeErro, isEmpty);
      expect(pt.automaticas, isEmpty);
      expect(pt.gotas, gotasIniciais);
      expect(pt.erros, 0);
      expect(pt.dicasUsadas, 0);
      expect(pt.travada, isFalse);
      expect(pt.podeDesfazer, isFalse);
      expect(pt.tempo, Duration.zero);
      agora = agora.add(const Duration(seconds: 7));
      expect(pt.tempo, const Duration(seconds: 7));
      // E dá para jogar até vencer.
      for (var r = 0; r < f1.n; r++) {
        marcar(pt, certa(f1, r), capivara);
      }
      expect(pt.venceu, isTrue);
    });

    test('conflitos ficam vazios: capivaras que brigariam são recusadas', () {
      final pt = Partida(f1);
      marcar(pt, certa(f1, 0), capivara);
      // Mesma linha da capivara certa: é erro, não conflito.
      final c = casa(f1, 0, (f1.solucao[0] + 2) % f1.n);
      marcar(pt, c, vazia);
      pt.tocar(c);
      expect(pt.marcas[c], vazia);
      expect(pt.conflitos, isEmpty);
      expect(pt.gotas, 2);
    });
  });

  group('estrelas', () {
    test('3 sem erros nem dicas, 2 com um deslize, 1 com mais', () {
      expect(estrelasPor(erros: 0, dicas: 0), 3);
      expect(estrelasPor(erros: 1, dicas: 0), 2);
      expect(estrelasPor(erros: 0, dicas: 1), 2);
      expect(estrelasPor(erros: 1, dicas: 1), 1);
      expect(estrelasPor(erros: 2, dicas: 0), 1);
      expect(estrelasPor(erros: 0, dicas: 2), 1);
      expect(estrelasPor(erros: 5, dicas: 3), 1);
    });

    test('a partida alimenta a regra com erros e dicas', () {
      final pt = Partida(f1);
      final c = erradas(f1).first;
      marcar(pt, c, vazia);
      pt.tocar(c);
      for (var r = 0; r < f1.n; r++) {
        marcar(pt, certa(f1, r), capivara);
      }
      expect(pt.venceu, isTrue);
      expect(estrelasPor(erros: pt.erros, dicas: pt.dicasUsadas), 2);
    });
  });

  test('vitória ao reproduzir a solução de uma fase real', () {
    for (final p in [
      fases.campanha[0],
      fases.campanha[30],
      fases.campanha[59],
    ]) {
      final pt = Partida(p);
      for (var r = 0; r < p.n; r++) {
        expect(pt.venceu, isFalse);
        marcar(pt, casa(p, r, p.solucao[r]), capivara);
      }
      expect(pt.conflitos, isEmpty);
      expect(pt.venceu, isTrue, reason: p.id);
    }
  });

  test('porCapivara põe direto e desfaz em um passo', () {
    final pt = Partida(f1);
    final c = certa(f1, 0);
    pt.porCapivara(c);
    expect(pt.marcas[c], capivara);
    pt.desfazer();
    expect(pt.marcas[c], desconhecida);
  });

  group('toque', () {
    late DateTime agora;
    Partida nova({bool auto = false}) {
      agora = DateTime(2026, 1, 1, 10);
      return Partida(f1, marcarAutomatico: auto, relogio: () => agora);
    }

    void esperar(int ms) => agora = agora.add(Duration(milliseconds: ms));

    test('um toque põe a onda; outro, depois da janela, tira', () {
      final pt = nova();
      final c = certa(f1, 0);
      pt.tocar(c);
      expect(pt.marcas[c], vazia);
      esperar(janelaDoToqueDuplo.inMilliseconds + 1);
      pt.tocar(c);
      expect(pt.marcas[c], desconhecida);
      expect(pt.gotas, gotasIniciais);
      // Desmarcar é um passo próprio do desfazer.
      pt.desfazer();
      expect(pt.marcas[c], vazia);
      pt.desfazer();
      expect(pt.marcas[c], desconhecida);
      expect(pt.podeDesfazer, isFalse);
    });

    test('toque duplo dentro da janela põe a capivara', () {
      final pt = nova();
      final c = certa(f1, 0);
      pt.tocar(c);
      esperar(janelaDoToqueDuplo.inMilliseconds); // no limite ainda vale
      pt.tocar(c);
      expect(pt.marcas[c], capivara);
      expect(pt.gotas, gotasIniciais);
      // Tocar na capivara tira (mesmo logo em seguida).
      pt.tocar(c);
      expect(pt.marcas[c], desconhecida);
    });

    test('toque duplo em casa errada perde uma gota', () {
      final pt = nova();
      final c = erradas(f1).first;
      pt.tocar(c);
      esperar(100);
      pt.tocar(c);
      expect(pt.marcas[c], vazia);
      expect(pt.vaziasDeErro, {c});
      expect(pt.gotas, gotasIniciais - 1);
      expect(pt.erros, 1);
      expect(pt.podeDesfazer, isFalse);
      // A casa do erro segue fixa.
      esperar(1000);
      pt.tocar(c);
      expect(pt.marcas[c], vazia);
    });

    test('desfazer depois do toque duplo volta a livre em um passo', () {
      final pt = nova(auto: true);
      final c = certa(f1, 0);
      pt.tocar(c);
      pt.tocar(c);
      expect(pt.marcas[c], capivara);
      expect(pt.automaticas, isNotEmpty);
      pt.desfazer();
      expect(pt.marcas.every((m) => m == desconhecida), isTrue);
      expect(pt.automaticas, isEmpty);
      expect(pt.podeDesfazer, isFalse);
    });

    test('tocar em outra casa no meio quebra o toque duplo', () {
      final pt = nova();
      final a = certa(f1, 0), b = certa(f1, 1);
      pt.tocar(a);
      pt.tocar(b);
      pt.tocar(a); // não é toque duplo: tira a onda
      expect(pt.marcas[a], desconhecida);
      expect(pt.marcas[b], vazia);
    });

    test('desfazer, arrasto e dica também quebram o toque duplo', () {
      final pt = nova();
      final a = certa(f1, 0), b = certa(f1, 1);
      pt.tocar(a);
      pt.tocar(b);
      pt.desfazer(); // tira a onda de b
      pt.tocar(a);
      expect(pt.marcas[a], desconhecida);
      esperar(1000);

      pt.tocar(a);
      pt.comecarArrasto();
      pt.tocar(a);
      expect(pt.marcas[a], desconhecida);
      esperar(1000);

      pt.tocar(a);
      pt.pedirDica();
      pt.tocar(a);
      expect(pt.marcas[a], desconhecida);
    });

    test('folhinha que já existia: toque duplo acha a capivara', () {
      final pt = nova();
      final c = certa(f1, 0);
      pt.tocar(c);
      esperar(1000);
      pt.tocar(c);
      esperar(200);
      pt.tocar(c);
      expect(pt.marcas[c], capivara);
      expect(pt.gotas, gotasIniciais);
      // Um só passo: volta à folhinha.
      pt.desfazer();
      expect(pt.marcas[c], vazia);
      // Devagar, os dois toques só tiram e põem a folhinha.
      esperar(1000);
      pt.tocar(c);
      esperar(1000);
      pt.tocar(c);
      expect(pt.marcas[c], vazia);
      // Em casa sem capivara é erro, e custa uma lupa.
      final e = erradas(f1).first;
      pt.tocar(e);
      esperar(1000);
      pt.tocar(e);
      pt.tocar(e);
      expect(pt.marcas[e], vazia);
      expect(pt.vaziasDeErro, {e});
      expect(pt.gotas, gotasIniciais - 1);
      esperar(1000);
      // Tirar uma capivara e tocar de novo não a põe de volta.
      final f = certa(f1, 2);
      pt.porCapivara(f);
      pt.tocar(f);
      pt.tocar(f);
      expect(pt.marcas[f], vazia);
      esperar(1000);
      // A folhinha pintada por arrasto sai com um toque.
      final d = certa(f1, 1);
      pt.comecarArrasto();
      pt.pintarVazia(d);
      pt.tocar(d);
      expect(pt.marcas[d], desconhecida);
    });

    test('onda automática sai com um toque', () {
      final pt = nova(auto: true);
      final c = certa(f1, 0);
      pt.tocar(c);
      pt.tocar(c);
      final auto = pt.automaticas.first;
      esperar(1000);
      pt.tocar(auto);
      expect(pt.marcas[auto], desconhecida);
      expect(pt.automaticas.contains(auto), isFalse);
      expect(pt.gotas, gotasIniciais);
    });
  });

  group('marcar automático', () {
    test('marca o que a capivara descarta e limpa ao remover', () {
      final pt = Partida(f1, marcarAutomatico: true);
      final c = certa(f1, 2);
      // Uma marca manual que também estaria no alcance.
      final manual = casa(f1, 2, (f1.solucao[2] + 2) % f1.n);
      marcar(pt, manual, vazia);
      marcar(pt, c, capivara);
      for (var o = 0; o < f1.casas; o++) {
        if (o == c) continue;
        final alcance =
            f1.linha(o) == 2 ||
            f1.coluna(o) == f1.solucao[2] ||
            f1.regioes[o] == f1.regioes[c] ||
            f1.vizinhas(c).contains(o);
        expect(pt.marcas[o], alcance ? vazia : desconhecida, reason: '$o');
      }
      expect(pt.automaticas.contains(manual), isFalse);
      // Remove a capivara: as automáticas somem, a manual fica.
      pt.tocar(c);
      expect(pt.marcas[c], desconhecida);
      expect(pt.marcas[manual], vazia);
      expect(pt.automaticas, isEmpty);
      expect(pt.marcas.where((m) => m == vazia).length, 1);
    });

    test('marca justificada por outra capivara continua', () {
      final pt = Partida(f1, marcarAutomatico: true);
      final a = certa(f1, 0), b = certa(f1, 4);
      marcar(pt, a, capivara);
      marcar(pt, b, capivara);
      // Na linha de a e na coluna de b.
      final comum = casa(f1, 0, f1.solucao[4]);
      expect(pt.marcas[comum], vazia);
      pt.tocar(a); // capivara → livre
      expect(pt.marcas[comum], vazia);
      // Uma casa da linha de a que b não alcança volta a ficar livre.
      final solta = [for (var k = 0; k < f1.n; k++) casa(f1, 0, k)]
          .firstWhere((o) => o != comum && f1.regioes[o] != f1.regioes[b]);
      expect(pt.marcas[solta], desconhecida);
    });

    test('desligado não marca nada', () {
      final pt = Partida(f1);
      marcar(pt, certa(f1, 2), capivara);
      expect(pt.marcas.where((m) => m == vazia), isEmpty);
    });
  });

  group('partida guiada (primeira vitória)', () {
    test('aponta uma casa certa por vez até vencer, sem contar dica', () {
      final pt = Partida(f1, guiada: true);
      final vistas = <int>{};
      while (!pt.venceu) {
        final c = pt.casaDaGuia!;
        expect(f1.ehCapivaraDaSolucao(c), isTrue);
        expect(vistas.add(c), isTrue);
        pt.porCapivara(c);
      }
      expect(vistas, hasLength(f1.n));
      expect(pt.casaDaGuia, isNull);
      expect((pt.dicasUsadas, pt.erros, pt.gotas), (0, 0, gotasIniciais));
    });

    test('segue apontando uma casa certa em qualquer ordem', () {
      for (var r = 0; r < f1.n; r++) {
        final pt = Partida(f1, guiada: true)..porCapivara(certa(f1, r));
        while (!pt.venceu) {
          expect(f1.ehCapivaraDaSolucao(pt.casaDaGuia!), isTrue);
          pt.porCapivara(pt.casaDaGuia!);
        }
      }
    });

    test('na casa apontada, o segundo toque vale mesmo devagar', () {
      var agora = DateTime(2026);
      final pt = Partida(f1, guiada: true, relogio: () => agora);
      final c = pt.casaDaGuia!;
      pt.tocar(c);
      expect(pt.marcas[c], vazia);
      agora = agora.add(const Duration(seconds: 5));
      pt.tocar(c);
      expect(pt.marcas[c], capivara);
      expect(pt.casaDaGuia, isNot(c));
      // Um toque a mais não tira a capivara; desfazer tira.
      pt.tocar(c);
      expect(pt.marcas[c], capivara);
      pt.desfazer();
      expect(pt.marcas[c], isNot(capivara));
      expect(pt.casaDaGuia, c);
    });

    test('folhinha deixada na casa apontada: um toque acha a capivara', () {
      var agora = DateTime(2026);
      final pt = Partida(f1, guiada: true, relogio: () => agora);
      final c = pt.casaDaGuia!;
      pt
        ..comecarArrasto()
        ..pintarVazia(c);
      agora = agora.add(const Duration(seconds: 5));
      pt.tocar(c);
      expect(pt.marcas[c], capivara);
      pt.desfazer();
      expect(pt.marcas[c], vazia);
    });

    test('nas outras casas e fora da guia, o toque lento continua igual', () {
      var agora = DateTime(2026);
      for (final (guiada, c) in [
        (true, erradas(f1).first),
        (false, certa(f1, 0)),
      ]) {
        final pt = Partida(f1, guiada: guiada, relogio: () => agora);
        pt.tocar(c);
        agora = agora.add(const Duration(seconds: 5));
        pt.tocar(c);
        expect(pt.marcas[c], desconhecida);
        expect(pt.gotas, gotasIniciais);
      }
      expect(Partida(f1).casaDaGuia, isNull);
    });

    test('some sem lupas e volta ao continuar', () {
      final pt = Partida(f1, guiada: true);
      for (final c in erradas(f1).take(3)) {
        pt.porCapivara(c);
      }
      expect(pt.travada, isTrue);
      expect(pt.casaDaGuia, isNull);
      pt.continuar();
      expect(pt.casaDaGuia, isNotNull);
    });
  });

  test('desfazer volta um passo de cada vez', () {
    final pt = Partida(f1, marcarAutomatico: true);
    final c = certa(f1, 0);
    pt.tocar(c);
    pt.tocar(c); // toque duplo: capivara com marcas automáticas
    final comCapi = List.of(pt.marcas);
    pt.tocar(pt.marcas.indexOf(desconhecida));
    pt.desfazer();
    expect(pt.marcas, comCapi);
    // O toque duplo é um passo só.
    pt.desfazer();
    expect(pt.marcas.every((m) => m == desconhecida), isTrue);
    expect(pt.podeDesfazer, isFalse);
  });

  test('arrasto pinta vazias e desfaz de uma vez', () {
    final pt = Partida(f1);
    final c = certa(f1, 0);
    marcar(pt, c, capivara);
    pt.comecarArrasto();
    for (var k = 0; k < f1.n; k++) {
      pt.pintarVazia(k);
    }
    expect(pt.marcas.sublist(0, f1.n), [
      for (var k = 0; k < f1.n; k++) k == c ? capivara : vazia,
    ]);
    pt.desfazer();
    expect(pt.marcas.sublist(0, f1.n), [
      for (var k = 0; k < f1.n; k++) k == c ? capivara : desconhecida,
    ]);
  });

  test('reiniciar limpa o tabuleiro', () {
    final pt = Partida(f1);
    marcar(pt, certa(f1, 0), capivara);
    marcar(pt, 8, vazia);
    pt.reiniciar();
    expect(pt.marcas.every((m) => m == desconhecida), isTrue);
    pt.desfazer();
    expect(pt.marcas[certa(f1, 0)], capivara);
  });

  group('dicas', () {
    test('dica conta como usada e não pune', () {
      final pt = Partida(f1);
      final d = pt.pedirDica()!;
      expect(pt.dicasUsadas, 1);
      pt.aplicarDica(d);
      expect(pt.gotas, gotasIniciais);
      expect(pt.erros, 0);
    });

    test('aplicar dicas em sequência resolve a fase', () {
      for (final p in [
        fases.campanha[5],
        fases.campanha[35],
        fases.diarias[7],
      ]) {
        final pt = Partida(p, marcarAutomatico: true);
        for (var i = 0; i < 300 && !pt.venceu; i++) {
          final d = pt.pedirDica();
          expect(d, isNotNull, reason: '${p.id} passo $i');
          expect(d!.temAcao, isTrue);
          pt.aplicarDica(d);
        }
        expect(pt.venceu, isTrue, reason: p.id);
      }
    });
  });

  test('tempo conta só enquanto não está pausado e para na vitória', () {
    var agora = DateTime(2026, 1, 1, 10);
    final pt = Partida(f1, relogio: () => agora);
    agora = agora.add(const Duration(seconds: 30));
    expect(pt.tempo, const Duration(seconds: 30));
    pt.pausar();
    agora = agora.add(const Duration(minutes: 5));
    expect(pt.tempo, const Duration(seconds: 30));
    pt.retomar();
    agora = agora.add(const Duration(seconds: 10));
    for (var r = 0; r < f1.n; r++) {
      marcar(pt, casa(f1, r, f1.solucao[r]), capivara);
    }
    expect(pt.venceu, isTrue);
    agora = agora.add(const Duration(minutes: 1));
    expect(pt.tempo, const Duration(seconds: 40));
  });

  group('ajudas', () {
    test('achar capi: põe uma capivara certa e conta como dica', () {
      final pt = Partida(f1);
      for (var r = 0; r < f1.n; r++) {
        expect(pt.acharCapi(), isTrue);
        expect(pt.marcas.where((m) => m == capivara).length, r + 1);
        expect(pt.dicasUsadas, r + 1);
      }
      expect(pt.venceu, isTrue);
      expect(pt.erros, 0);
      expect(pt.acharCapi(), isFalse);
    });

    test('folhinhas: só em casas sem capivara, até uma por linha', () {
      final pt = Partida(f1);
      expect(pt.espalharFolhinhas(), f1.n);
      expect(pt.dicasUsadas, 1);
      for (var r = 0; r < f1.n; r++) {
        expect(pt.marcas[certa(f1, r)], desconhecida);
      }
      while (pt.espalharFolhinhas() > 0) {}
      expect(pt.marcas.where((m) => m == desconhecida).length, f1.n);
      // Sem nada a marcar, não gasta nem conta.
      final antes = pt.dicasUsadas;
      expect(pt.espalharFolhinhas(), 0);
      expect(pt.dicasUsadas, antes);
    });

    test('voltar erro: a lupa volta e o erro deixa de contar', () {
      final pt = Partida(f1);
      expect(pt.voltarErro(), isFalse);
      final c = erradas(f1).first;
      marcar(pt, c, capivara);
      expect((pt.gotas, pt.erros), (gotasIniciais - 1, 1));
      expect(pt.voltarErro(), isTrue);
      expect((pt.gotas, pt.erros), (gotasIniciais, 0));
      // A casa continua marcada como vazia: ali não tem capivara mesmo.
      expect(pt.marcas[c], vazia);
      expect(pt.voltarErro(), isFalse);
    });
  });
}
