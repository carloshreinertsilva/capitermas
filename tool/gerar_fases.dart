// Gera as fases do jogo e as fases do dia, todas conferidas:
// solução única e resolvível só com lógica.
//
//   dart run tool/gerar_fases.dart
//
// Escreve assets/fases.json.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:capi_termas/core/generator.dart';
import 'package:capi_termas/core/puzzle.dart';
import 'package:capi_termas/core/solver.dart';

/// A curva da campanha: cada bloco apresenta uma coisa nova.
Receita receitaDaFase(int f) {
  if (f <= 6) return const Receita(n: 5);
  if (f <= 14) return const Receita(n: 6, nivelMax: 2);
  if (f <= 20) {
    return const Receita(n: 6, nivelMin: 2, nivelMax: 2, maxPedras: 2);
  }
  if (f <= 26) return const Receita(n: 7, nivelMax: 2, maxPedras: 2);
  if (f <= 36) {
    return const Receita(n: 7, nivelMax: 2, minLaranjas: 1, maxLaranjas: 3);
  }
  if (f <= 48) {
    return const Receita(
      n: 8,
      nivelMin: 2,
      nivelMax: 3,
      maxPedras: 2,
      minLaranjas: 1,
      maxLaranjas: 3,
    );
  }
  return const Receita(
    n: 9,
    nivelMin: 3,
    nivelMax: 3,
    maxPedras: 3,
    minLaranjas: 1,
    maxLaranjas: 3,
  );
}

Receita receitaDoDia(int i) => switch (i % 3) {
  0 => const Receita(
    n: 7,
    nivelMin: 2,
    nivelMax: 3,
    maxPedras: 2,
    maxLaranjas: 2,
  ),
  1 => const Receita(
    n: 8,
    nivelMin: 2,
    nivelMax: 3,
    maxPedras: 2,
    minLaranjas: 1,
    maxLaranjas: 3,
  ),
  _ => const Receita(
    n: 8,
    nivelMin: 3,
    nivelMax: 3,
    maxPedras: 3,
    maxLaranjas: 3,
  ),
};

void main() {
  const totalFases = 60, totalDiarias = 60;
  final rnd = Random(20261208);
  final fases = <Puzzle>[], diarias = <Puzzle>[];
  final vistos = <String>{};
  final relogio = Stopwatch()..start();

  Puzzle criar(String id, Receita rc) {
    while (true) {
      final p = gerar(id, rc, rnd, tentativas: 200000);
      if (p == null) throw StateError('Não consegui gerar $id');
      if (vistos.add(p.regioes.join())) return p;
    }
  }

  for (var f = 1; f <= totalFases; f++) {
    fases.add(criar('f$f', receitaDaFase(f)));
  }
  for (var i = 0; i < totalDiarias; i++) {
    diarias.add(criar('d$i', receitaDoDia(i)));
  }

  // Conferência independente de tudo o que vai para o jogo.
  for (final p in [...fases, ...diarias]) {
    final sols = resolverTudo(p, limite: 3);
    if (sols.length != 1) throw StateError('${p.id}: ${sols.length} soluções');
    if (Logica(p).avaliar() == null) throw StateError('${p.id}: exige chute');
  }

  File('assets/fases.json')
    ..createSync(recursive: true)
    ..writeAsStringSync(
      jsonEncode({
        'fases': [for (final p in fases) p.toJson()],
        'diarias': [for (final p in diarias) p.toJson()],
      }),
    );

  stdout.writeln('fase  n  nivel pedras laranjas passos(1/2/3)');
  for (final p in fases) {
    final a = Logica(p).avaliar()!;
    stdout.writeln(
      '${p.id.padRight(5)} ${p.n}  ${p.nivel}     ${p.pedras.length}      '
      '${p.laranjas.length}        ${a.passos[1]}/${a.passos[2]}/${a.passos[3]}',
    );
  }
  final porNivel = <int, int>{};
  for (final p in diarias) {
    porNivel[p.nivel] = (porNivel[p.nivel] ?? 0) + 1;
  }
  stdout.writeln('diárias por nível: $porNivel');
  stdout.writeln('ok em ${relogio.elapsed.inSeconds}s');
}
