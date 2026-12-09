import 'dart:math';

import 'puzzle.dart';
import 'solver.dart';

/// O que se pede de uma fase.
class Receita {
  const Receita({
    required this.n,
    this.nivelMin = 1,
    this.nivelMax = 1,
    this.maxPedras = 0,
    this.maxLaranjas = 0,
    this.minLaranjas = 0,
  });

  final int n;
  final int nivelMin;
  final int nivelMax;
  final int maxPedras;
  final int maxLaranjas;
  final int minLaranjas;
}

/// Gera uma fase com solução única e resolvível só com lógica.
/// Devolve null se não conseguir em [tentativas].
Puzzle? gerar(String id, Receita rc, Random rnd, {int tentativas = 4000}) {
  for (var t = 0; t < tentativas; t++) {
    final p = _tentar(id, rc, rnd);
    if (p != null) return p;
  }
  return null;
}

Puzzle? _tentar(String id, Receita rc, Random rnd) {
  final n = rc.n;
  final sol = _solucaoAleatoria(n, rnd);
  if (sol == null) return null;
  final regioes = _crescerPiscinas(n, sol, rnd);
  final pedras = <int>{};
  final laranjas = <int, int>{};

  Puzzle montar([int nivel = 1]) => Puzzle(
    id: id,
    n: n,
    regioes: regioes,
    solucao: sol,
    pedras: pedras,
    laranjas: laranjas,
    nivel: nivel,
  );

  int emVolta(Puzzle p, int casa, List<int> s) =>
      p.vizinhas(casa).where((v) => s[v ~/ n] == v % n).length;

  // Laranjas pedidas pela receita entram antes, em casas que dão pista útil.
  var p = montar();
  final livres = [
    for (var c = 0; c < n * n; c++)
      if (!p.ehCapivaraDaSolucao(c)) c,
  ]..shuffle(rnd);
  for (final c in livres) {
    if (laranjas.length >= rc.minLaranjas) break;
    if (p.vizinhas(c).any(laranjas.containsKey)) continue;
    laranjas[c] = emVolta(p, c, sol);
  }

  // Enquanto houver outra solução, uma pedra ou laranja acaba com ela.
  for (var passo = 0; passo < 12; passo++) {
    p = montar();
    final sols = resolverTudo(p, limite: 2);
    if (sols.isEmpty) return null;
    if (sols.length == 1) break;
    final outra = sols.firstWhere((s) => !_iguais(s, sol));
    final podeLaranja = laranjas.length < rc.maxLaranjas;
    final podePedra = pedras.length < rc.maxPedras;
    if (!podeLaranja && !podePedra) return null;
    var feito = false;
    if (podeLaranja && (!podePedra || rnd.nextBool())) {
      final cand = [
        for (var c = 0; c < n * n; c++)
          if (!p.ehCapivaraDaSolucao(c) &&
              !p.bloqueada(c) &&
              emVolta(p, c, sol) != emVolta(p, c, outra))
            c,
      ]..shuffle(rnd);
      if (cand.isNotEmpty) {
        laranjas[cand.first] = emVolta(p, cand.first, sol);
        feito = true;
      }
    }
    if (!feito && podePedra) {
      final cand = [
        for (var r = 0; r < n; r++)
          if (outra[r] != sol[r] && !p.bloqueada(r * n + outra[r]))
            r * n + outra[r],
      ]..shuffle(rnd);
      if (cand.isNotEmpty) {
        pedras.add(cand.first);
        feito = true;
      }
    }
    if (!feito) return null;
  }
  p = montar();
  if (resolverTudo(p, limite: 2).length != 1) return null;

  final nota = Logica(p).avaliar(nivelMax: rc.nivelMax);
  if (nota == null) return null;
  if (nota.nivel < rc.nivelMin) return null;
  return montar(nota.nivel);
}

bool _iguais(List<int> a, List<int> b) {
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Uma capivara por linha e coluna, sem vizinhas na diagonal.
List<int>? _solucaoAleatoria(int n, Random rnd) {
  final cols = List<int>.filled(n, -1);
  bool rec(int r, int usadas) {
    if (r == n) return true;
    final ordem = List.generate(n, (i) => i)..shuffle(rnd);
    for (final c in ordem) {
      if (usadas & (1 << c) != 0) continue;
      if (r > 0 && (c - cols[r - 1]).abs() <= 1) continue;
      cols[r] = c;
      if (rec(r + 1, usadas | (1 << c))) return true;
    }
    return false;
  }

  return rec(0, 0) ? cols : null;
}

/// Cada cor (região) nasce na casa da sua capivara e cresce para os lados.
/// Os pesos diferentes deixam umas regiões grandes e outras pequenas,
/// o que dá formatos mais interessantes.
List<int> _crescerPiscinas(int n, List<int> sol, Random rnd) {
  final reg = List<int>.filled(n * n, -1);
  final peso = [for (var i = 0; i < n; i++) 1 + rnd.nextInt(4)];
  for (var r = 0; r < n; r++) {
    reg[r * n + sol[r]] = r;
  }
  var faltam = n * n - n;
  while (faltam > 0) {
    // Fronteira: casas sem região encostadas (pelos lados) numa região.
    final opcoes = <List<int>>[];
    for (var c = 0; c < n * n; c++) {
      if (reg[c] != -1) continue;
      final r = c ~/ n, k = c % n;
      for (final v in [
        if (r > 0) c - n,
        if (r < n - 1) c + n,
        if (k > 0) c - 1,
        if (k < n - 1) c + 1,
      ]) {
        if (reg[v] != -1) {
          for (var w = 0; w < peso[reg[v]]; w++) {
            opcoes.add([c, reg[v]]);
          }
        }
      }
    }
    final e = opcoes[rnd.nextInt(opcoes.length)];
    reg[e[0]] = e[1];
    faltam--;
  }
  return reg;
}
