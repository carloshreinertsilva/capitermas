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

/// Ritmo de uma fase: respiro, média ou desafio.
enum Ritmo { respiro, media, desafio }

/// A campanha anda em ondas de cinco fases: um respiro, três médias de
/// tamanhos variados e um desafio. O tamanho sobe e desce de propósito, e
/// cada onda é um pouco mais alta que a anterior. Uma linha por onda; `*` =
/// com laranjas (a partir da fase 21).
const _ondas = [
  '5r 5r 5r 6m 6d', // 1 a 5
  '5r 6m 7m 6m 7d', // 6 a 10
  '6r 7m 6m 7m 8d', // 11 a 15
  '6r 7m 8m 7m 8d', // 16 a 20
  '6r* 7m* 8m 7m* 9d', // 21 a 25
  '7r 8m* 7m 8m 9d*', // 26 a 30
  '7r* 8m 9m 8m* 9d', // 31 a 35
  '7r 8m* 9m 8m 10d', // 36 a 40
  '7r* 9m 8m* 9m 10d', // 41 a 45
  '8r 10m 8m* 9m 10d*', // 46 a 50
  '7r* 9m 10m 8m 10d', // 51 a 55
  '8r 10m* 9m 10m 10d*', // 56 a 60
];

/// A fase 1 não é sorteada: é a do tutorial, e os testes de tela jogam nela
/// casa por casa.
final _fase1 = Puzzle(
  id: 'f1',
  n: 5,
  regioes: '1101111111111123311231142'.split('').map(int.parse).toList(),
  solucao: [2, 0, 4, 1, 3],
);

Receita _receita(int n, Ritmo ritmo, {bool laranjas = false, int onda = 5}) {
  // A primeira onda ensina: passos diretos nos respiros e nada de exigir
  // a técnica "e se a capi ficasse aqui?".
  final tecnica = onda < 1 ? 2 : 3;
  final l = laranjas ? (n >= 8 ? 3 : 2) : 0;
  switch (ritmo) {
    case Ritmo.respiro:
      return Receita(
        n: n,
        nivel: 1,
        esforcoMin: n,
        esforcoMax: n + 6,
        tecnicaMax: onda < 1 ? 1 : 2,
        maxCoresDeUmaCasa: n <= 5 ? 2 : 1,
        laranjas: l,
      );
    case Ritmo.media:
      return Receita(
        n: n,
        nivel: 2,
        esforcoMin: onda < 1
            ? 9
            : const {6: 15, 7: 18, 8: 23, 9: 27, 10: 32}[n]!,
        esforcoMax: onda < 1
            ? 15
            : const {6: 24, 7: 30, 8: 38, 9: 46, 10: 56}[n]!,
        tecnicaMax: tecnica,
        maxCoresDeUmaCasa: onda < 1 ? 1 : 0,
        laranjas: l,
      );
    case Ritmo.desafio:
      // As últimas ondas são as mais puxadas.
      final extra = onda >= 8 ? 15 : 0;
      return Receita(
        n: n,
        nivel: 3,
        esforcoMin: const {6: 18, 7: 36, 8: 50, 9: 60, 10: 70}[n]! + extra,
        esforcoMax: const {6: 24, 7: 55, 8: 80, 9: 95, 10: 110}[n]! + extra * 2,
        tecnicaMax: tecnica,
        laranjas: l,
      );
  }
}

/// A receita da fase [f] (a partir de 1), tirada de [_ondas].
Receita receitaDaFase(int f) {
  final onda = (f - 1) ~/ 5;
  final s = _ondas[onda].split(' ')[(f - 1) % 5];
  return _receita(
    int.parse(s.replaceAll(RegExp(r'\D'), '')),
    s.contains('r')
        ? Ritmo.respiro
        : s.contains('m')
        ? Ritmo.media
        : Ritmo.desafio,
    laranjas: s.endsWith('*'),
    onda: onda,
  );
}

/// A fase do dia alterna média e desafio, com e sem laranjas.
Receita receitaDoDia(int i) => switch (i % 4) {
  0 => _receita(7, Ritmo.media, laranjas: true),
  1 => _receita(8, Ritmo.desafio),
  2 => _receita(8, Ritmo.media),
  _ => _receita(9, Ritmo.desafio, laranjas: true),
};

void main() {
  const totalFases = 60, totalDiarias = 60;
  final rnd = Random(20261215);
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

  vistos.add(_fase1.regioes.join());
  fases.add(_fase1);
  for (var f = 2; f <= totalFases; f++) {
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

  stdout.writeln('fase  n  nivel laranjas passos(1/2/3) esforço');
  for (final p in fases) {
    final a = Logica(p).avaliar()!;
    final passos = '${a.passos[1]}/${a.passos[2]}/${a.passos[3]}';
    stdout.writeln(
      '${p.id.padRight(5)} ${p.n}  ${p.nivel}     ${p.laranjas.length}        '
      '${passos.padRight(13)} ${esforcoLogico(a.passos)}',
    );
  }
  final porNivel = <int, int>{};
  for (final p in diarias) {
    porNivel[p.nivel] = (porNivel[p.nivel] ?? 0) + 1;
  }
  stdout.writeln('diárias por nível: $porNivel');
  stdout.writeln('ok em ${relogio.elapsed.inSeconds}s');
}
