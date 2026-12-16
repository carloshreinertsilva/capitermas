import 'dart:math';

import 'puzzle.dart';
import 'solver.dart';

/// O que se pede de uma fase.
class Receita {
  const Receita({
    required this.n,
    required this.nivel,
    required this.esforcoMin,
    required this.esforcoMax,
    this.tecnicaMax = 3,
    this.maxCoresDeUmaCasa = 0,
    this.laranjas = 0,
  });

  final int n;

  /// Ritmo da fase ([Puzzle.nivel]): 1 respiro, 2 média, 3 desafio.
  final int nivel;

  /// Faixa de esforço aceita ([esforcoLogico]).
  final int esforcoMin;
  final int esforcoMax;

  /// Técnica mais difícil que a fase pode exigir (1 a 3, ver [Passo.nivel]).
  final int tecnicaMax;

  /// Cores de uma casa só entregam uma capivara de graça.
  final int maxCoresDeUmaCasa;

  /// Até quantas laranjas (0 = fase sem laranja). Pedindo laranja, a fase
  /// tem ao menos uma, e sem elas haveria mais de uma solução: a laranja é
  /// uma pista que precisa ser usada, nunca enfeite.
  final int laranjas;
}

/// Quanto raciocínio a fase pede: cada passo pesa pela técnica usada. É o
/// que a curva de fases controla (o número de casas sozinho engana).
int esforcoLogico(List<int> passos) =>
    passos[1] + 3 * passos[2] + 6 * passos[3];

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
  final laranjas = <int, int>{};

  Puzzle montar() => Puzzle(
    id: id,
    n: n,
    regioes: regioes,
    solucao: sol,
    laranjas: laranjas,
    nivel: rc.nivel,
  );

  int emVolta(Puzzle p, int casa, List<int> s) =>
      p.vizinhas(casa).where((v) => s[v ~/ n] == v % n).length;

  // Enquanto houver outra solução, muda o contorno das cores (ou põe uma
  // laranja, quando já restam poucas soluções) para acabar com ela.
  const poucas = 5;
  var unica = false;
  for (var passo = 0; passo < 60; passo++) {
    final p = montar();
    final sols = resolverTudo(p, limite: poucas);
    if (sols.length == 1) {
      unica = true;
      break;
    }
    final outra = sols.firstWhere((s) => !_iguais(s, sol));
    if (laranjas.length < rc.laranjas && sols.length < poucas) {
      final cand = [
        for (var c = 0; c < n * n; c++)
          if (!p.ehCapivaraDaSolucao(c) &&
              !p.bloqueada(c) &&
              emVolta(p, c, sol) > 0 &&
              emVolta(p, c, sol) != emVolta(p, c, outra))
            c,
      ];
      if (cand.isNotEmpty) {
        final c = cand[rnd.nextInt(cand.length)];
        laranjas[c] = emVolta(p, c, sol);
        continue;
      }
    }
    if (!_mudarContorno(n, regioes, sol, outra, rnd)) return null;
  }
  if (!unica) return null;
  if (rc.laranjas > 0) {
    if (laranjas.isEmpty) return null;
    final semLaranjas = Puzzle(id: id, n: n, regioes: regioes, solucao: sol);
    if (resolverTudo(semLaranjas).length == 1) return null;
  }

  final tamanhos = List<int>.filled(n, 0);
  for (final r in regioes) {
    tamanhos[r]++;
  }
  if (tamanhos.where((t) => t == 1).length > rc.maxCoresDeUmaCasa) return null;

  final p = montar();
  final nota = Logica(p).avaliar(nivelMax: rc.tecnicaMax);
  if (nota == null) return null;
  final esforco = esforcoLogico(nota.passos);
  if (esforco < rc.esforcoMin || esforco > rc.esforcoMax) return null;
  return p;
}

/// Passa uma casa usada por [outra] (e não por [sol]) para a cor vizinha:
/// [outra] fica com duas capivaras nessa cor e deixa de valer. Só mexe se a
/// cor de origem continuar inteira. false = não há casa que sirva.
bool _mudarContorno(
  int n,
  List<int> regioes,
  List<int> sol,
  List<int> outra,
  Random rnd,
) {
  final trocas = <(int, int)>[];
  for (var r = 0; r < n; r++) {
    if (outra[r] == sol[r]) continue;
    final c = r * n + outra[r];
    if (!_continuaInteira(n, regioes, c)) continue;
    for (final v in _lados(n, c)) {
      if (regioes[v] != regioes[c]) trocas.add((c, regioes[v]));
    }
  }
  if (trocas.isEmpty) return false;
  final (c, cor) = trocas[rnd.nextInt(trocas.length)];
  regioes[c] = cor;
  return true;
}

/// As até 4 casas encostadas pelos lados em [c].
List<int> _lados(int n, int c) => [
  if (c >= n) c - n,
  if (c < n * (n - 1)) c + n,
  if (c % n > 0) c - 1,
  if (c % n < n - 1) c + 1,
];

/// A cor da casa [tirar] continua num bloco só sem essa casa?
bool _continuaInteira(int n, List<int> regioes, int tirar) {
  final resto = {
    for (var c = 0; c < n * n; c++)
      if (c != tirar && regioes[c] == regioes[tirar]) c,
  };
  if (resto.isEmpty) return false;
  final fila = [resto.first];
  final vistas = {resto.first};
  while (fila.isNotEmpty) {
    for (final v in _lados(n, fila.removeLast())) {
      if (resto.contains(v) && vistas.add(v)) fila.add(v);
    }
  }
  return vistas.length == resto.length;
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
      for (final v in _lados(n, c)) {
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
