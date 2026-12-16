import 'dart:io';

import 'package:capi_termas/core/calendario.dart';
import 'package:capi_termas/core/generator.dart';
import 'package:capi_termas/core/puzzle.dart';
import 'package:capi_termas/core/solver.dart';
import 'package:capi_termas/servicos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final fases = Fases.doJson(File('assets/fases.json').readAsStringSync());

  test('o arquivo tem 60 fases e 60 diárias', () {
    expect(fases.campanha, hasLength(60));
    expect(fases.diarias, hasLength(60));
  });

  test('as 120 fases têm solução única e dispensam chute', () {
    for (final p in [...fases.campanha, ...fases.diarias]) {
      final sols = resolverTudo(p);
      expect(sols, hasLength(1), reason: '${p.id}: solução não é única');
      expect(sols.first, p.solucao, reason: '${p.id}: solução diferente');
      expect(Logica(p).avaliar(), isNotNull, reason: '${p.id}: exige chute');
    }
  });

  test('ritmo: cada onda de cinco fases termina num desafio', () {
    int esforco(int f) =>
        esforcoLogico(Logica(fases.campanha[f - 1]).avaliar()!.passos);
    for (var f = 1; f <= 60; f++) {
      expect(
        fases.campanha[f - 1].desafio,
        f % 5 == 0,
        reason: 'fase $f: desafio fora do lugar',
      );
    }
    for (var d = 5; d <= 60; d += 5) {
      for (var f = d - 4; f < d; f++) {
        expect(esforco(f), lessThan(esforco(d)), reason: 'fase $f x $d');
      }
      // Depois do desafio vem um respiro.
      if (d < 60) expect(esforco(d + 1), lessThan(esforco(d) ~/ 2));
    }
  });

  test('toda laranja entra na conta: sem elas a fase teria outra solução', () {
    for (final p in [...fases.campanha, ...fases.diarias]) {
      if (p.laranjas.isEmpty) continue;
      final sem = Puzzle(
        id: p.id,
        n: p.n,
        regioes: p.regioes,
        solucao: p.solucao,
      );
      expect(resolverTudo(sem).length, greaterThan(1), reason: p.id);
    }
  });

  test('fase do dia: (dias desde 2026-01-01) % 60', () {
    expect(indiceDaDiaria(DateTime(2026, 1, 1)), 0);
    expect(indiceDaDiaria(DateTime(2026, 1, 2, 23, 59)), 1);
    expect(indiceDaDiaria(DateTime(2026, 3, 2)), 0); // 60 dias depois
    expect(indiceDaDiaria(DateTime(2025, 12, 31)), 59);
  });

  test('sequência de dias seguidos', () {
    final hoje = DateTime(2026, 12, 8);
    expect(sequenciaDeDias({}, hoje), 0);
    expect(
      sequenciaDeDias({'2026-12-08', '2026-12-07', '2026-12-05'}, hoje),
      2,
    );
    // Hoje ainda não jogou: vale até ontem.
    expect(sequenciaDeDias({'2026-12-07', '2026-12-06'}, hoje), 2);
    expect(sequenciaDeDias({'2026-12-06'}, hoje), 0);
  });
}
