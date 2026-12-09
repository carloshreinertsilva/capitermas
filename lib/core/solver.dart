import 'puzzle.dart';

/// Busca exaustiva: devolve até [limite] soluções (coluna por linha).
/// Serve para garantir que a fase tem uma única solução.
List<List<int>> resolverTudo(Puzzle p, {int limite = 2}) {
  final n = p.n;
  final out = <List<int>>[];
  final cols = List<int>.filled(n, -1);
  final contagem = <int, int>{for (final c in p.laranjas.keys) c: 0};
  // Laranjas cuja vizinhança termina na linha r (dá para conferir ali).
  final fecham = List.generate(n, (_) => <int>[]);
  for (final c in p.laranjas.keys) {
    final ultima = p.linha(c) + 1 >= n ? n - 1 : p.linha(c) + 1;
    fecham[ultima].add(c);
  }
  final laranjasPerto = <int, List<int>>{};
  List<int> perto(int c) => laranjasPerto.putIfAbsent(
    c,
    () => p.vizinhas(c).where(p.laranjas.containsKey).toList(),
  );

  void rec(int r, int usadasCol, int usadasReg) {
    if (out.length >= limite) return;
    if (r == n) {
      out.add(List.of(cols));
      return;
    }
    for (var c = 0; c < n; c++) {
      if (usadasCol & (1 << c) != 0) continue;
      if (r > 0 && (c - cols[r - 1]).abs() <= 1) continue;
      final casa = r * n + c;
      if (p.bloqueada(casa)) continue;
      final reg = p.regioes[casa];
      if (usadasReg & (1 << reg) != 0) continue;
      final ls = perto(casa);
      var ok = true;
      for (final l in ls) {
        contagem[l] = contagem[l]! + 1;
        if (contagem[l]! > p.laranjas[l]!) ok = false;
      }
      if (ok) {
        for (final l in fecham[r]) {
          if (contagem[l] != p.laranjas[l]) {
            ok = false;
            break;
          }
        }
      }
      if (ok) {
        cols[r] = c;
        rec(r + 1, usadasCol | (1 << c), usadasReg | (1 << reg));
      }
      for (final l in ls) {
        contagem[l] = contagem[l]! - 1;
      }
      if (out.length >= limite) return;
    }
  }

  rec(0, 0, 0);
  return out;
}

/// Estado de uma casa durante a resolução lógica.
const int desconhecida = 0;
const int capivara = 1;
const int vazia = 2;

/// Marca um texto em português como chave de tradução (a tradução em si é
/// feita pela tela, com `tr`; este arquivo é Dart puro e não depende dela).
String textoTr(String pt) => pt;

/// Um passo de raciocínio: o que dá para concluir e por quê.
class Passo {
  Passo({
    required this.nivel,
    required this.texto,
    this.args = const {},
    this.colocar = const [],
    this.eliminar = const [],
    this.destaque = const [],
  });

  /// 1 = direto, 2 = cruzamento, 3 = suposição de um passo.
  final int nivel;

  /// Explicação para o jogador (usada no botão de dica), em português e
  /// com campos `{n}`: é a chave da tradução. Os valores vêm em [args].
  final String texto;

  /// Valores dos campos de [texto] (por exemplo, o número da linha).
  final Map<String, Object?> args;

  /// O texto em português com os campos preenchidos.
  String get textoPronto {
    var s = texto;
    for (final a in args.entries) {
      s = s.replaceAll('{${a.key}}', '${a.value}');
    }
    return s;
  }

  final List<int> colocar;
  final List<int> eliminar;

  /// Casas que explicam o passo (a linha, a cor, a laranja...).
  final List<int> destaque;
}

class _Unidade {
  _Unidade(this.tipo, this.indice, this.casas);
  final String tipo; // 'linha', 'coluna', 'piscina' (região de uma cor)
  final int indice;
  final List<int> casas;

  /// Número (a partir de 1) da linha ou coluna, para os textos.
  int get numero => indice + 1;

  bool get ehLinha => tipo == 'linha';
}

/// Resolvedor "humano": só usa deduções que um jogador consegue fazer.
/// Uma fase só entra no jogo se ele chega ao fim sem chutar.
class Logica {
  Logica(this.p) {
    final n = p.n;
    for (var i = 0; i < n; i++) {
      linhas.add(_Unidade('linha', i, [for (var c = 0; c < n; c++) i * n + c]));
      colunas.add(
        _Unidade('coluna', i, [for (var r = 0; r < n; r++) r * n + i]),
      );
      piscinas.add(
        _Unidade('piscina', i, [
          for (var c = 0; c < n * n; c++)
            if (p.regioes[c] == i) c,
        ]),
      );
    }
    unidades = [...linhas, ...colunas, ...piscinas];
    viz = [for (var c = 0; c < n * n; c++) p.vizinhas(c)];
  }

  final Puzzle p;
  final linhas = <_Unidade>[];
  final colunas = <_Unidade>[];
  final piscinas = <_Unidade>[];
  late final List<_Unidade> unidades;
  late final List<List<int>> viz;

  /// Estado inicial: tudo desconhecido, menos pedras e laranjas.
  List<int> estadoInicial() => [
    for (var c = 0; c < p.casas; c++) p.bloqueada(c) ? vazia : desconhecida,
  ];

  /// Casas que deixam de poder ter capivara quando [c] recebe uma.
  Set<int> _alcance(int c) => {
    ...linhas[p.linha(c)].casas,
    ...colunas[p.coluna(c)].casas,
    ...piscinas[p.regioes[c]].casas,
    ...viz[c],
  }..remove(c);

  /// Coloca uma capivara e marca tudo o que ela descarta.
  void colocar(List<int> st, int c) {
    st[c] = capivara;
    for (final o in _alcance(c)) {
      if (st[o] == desconhecida) st[o] = vazia;
    }
  }

  bool _temCapi(List<int> st, _Unidade u) =>
      u.casas.any((c) => st[c] == capivara);

  List<int> _cand(List<int> st, _Unidade u) => [
    for (final c in u.casas)
      if (st[c] == desconhecida) c,
  ];

  /// Verdadeiro se o estado já é impossível de completar.
  bool _impossivel(List<int> st) {
    for (final u in unidades) {
      if (!_temCapi(st, u) && _cand(st, u).isEmpty) return true;
    }
    for (final e in p.laranjas.entries) {
      var capis = 0, abertas = 0;
      for (final v in viz[e.key]) {
        if (st[v] == capivara) capis++;
        if (st[v] == desconhecida) abertas++;
      }
      if (capis > e.value || capis + abertas < e.value) return true;
    }
    return false;
  }

  /// O próximo passo lógico a partir de [st], ou null se travou.
  /// [nivelMax] limita as técnicas usadas.
  Passo? proximoPasso(List<int> st, {int nivelMax = 3}) {
    // Nível 1: só sobrou uma casa na linha, coluna ou cor.
    for (final u in unidades) {
      if (_temCapi(st, u)) continue;
      final cand = _cand(st, u);
      if (cand.length == 1) {
        return Passo(
          nivel: 1,
          texto: switch (u.tipo) {
            'piscina' => textoTr(
              'A cor {cor} só tem uma casa livre: a capivara está aqui.',
            ),
            'linha' => textoTr(
              'Na linha {n} só sobrou uma casa livre: a capivara fica ali.',
            ),
            _ => textoTr(
              'Na coluna {n} só sobrou uma casa livre: a capivara fica ali.',
            ),
          },
          args: {
            'n': u.numero,
            if (u.tipo == 'piscina') 'cor': nomeDaCor(u.indice),
          },
          colocar: cand,
          destaque: u.casas,
        );
      }
    }
    // Nível 1: laranja já completa ou que precisa de todas as casas livres.
    for (final e in p.laranjas.entries) {
      final abertas = [
        for (final v in viz[e.key])
          if (st[v] == desconhecida) v,
      ];
      if (abertas.isEmpty) continue;
      final capis = viz[e.key].where((v) => st[v] == capivara).length;
      if (capis == e.value) {
        return Passo(
          nivel: 1,
          texto: e.value == 0
              ? textoTr(
                  'Esta laranja já tem zero capivaras em volta: as outras '
                  'casas ao redor ficam vazias.',
                )
              : textoTr(
                  'Esta laranja já tem todas as capivaras em volta: as '
                  'outras casas ao redor ficam vazias.',
                ),
          eliminar: abertas,
          destaque: [e.key],
        );
      }
      if (capis + abertas.length == e.value) {
        return Passo(
          nivel: 1,
          texto: textoTr(
            'Esta laranja precisa de {n} em volta e só sobraram essas '
            'casas: todas recebem capivara.',
          ),
          args: {'n': e.value},
          colocar: [abertas.first],
          destaque: [e.key],
        );
      }
    }
    if (nivelMax < 2) return null;

    // Nível 2: cor presa numa linha/coluna, e o contrário.
    for (final reg in piscinas) {
      if (_temCapi(st, reg)) continue;
      final cand = _cand(st, reg);
      for (final porLinha in [true, false]) {
        final eixo = {
          for (final c in cand) porLinha ? p.linha(c) : p.coluna(c),
        };
        if (eixo.length != 1) continue;
        final u = (porLinha ? linhas : colunas)[eixo.first];
        final fora = [
          for (final c in _cand(st, u))
            if (p.regioes[c] != reg.indice) c,
        ];
        if (fora.isEmpty) continue;
        return Passo(
          nivel: 2,
          texto: u.ehLinha
              ? textoTr(
                  'As casas livres da cor {cor} estão todas na linha {n}. '
                  'A capivara da linha {n} é dessa cor, então o resto da '
                  'linha {n} fica vazio.',
                )
              : textoTr(
                  'As casas livres da cor {cor} estão todas na coluna {n}. '
                  'A capivara da coluna {n} é dessa cor, então o resto da '
                  'coluna {n} fica vazio.',
                ),
          args: {'n': u.numero, 'cor': nomeDaCor(reg.indice)},
          eliminar: fora,
          destaque: cand,
        );
      }
    }
    for (final u in [...linhas, ...colunas]) {
      if (_temCapi(st, u)) continue;
      final cand = _cand(st, u);
      final regs = {for (final c in cand) p.regioes[c]};
      if (regs.length != 1) continue;
      final fora = [
        for (final c in _cand(st, piscinas[regs.first]))
          if (!u.casas.contains(c)) c,
      ];
      if (fora.isEmpty) continue;
      return Passo(
        nivel: 2,
        texto: u.ehLinha
            ? textoTr(
                'As casas livres da linha {n} são todas da cor {cor}. A '
                'capivara da cor {cor} está na linha {n}, então o resto da '
                'cor {cor} fica vazio.',
              )
            : textoTr(
                'As casas livres da coluna {n} são todas da cor {cor}. A '
                'capivara da cor {cor} está na coluna {n}, então o resto da '
                'cor {cor} fica vazio.',
              ),
        args: {'n': u.numero, 'cor': nomeDaCor(regs.first)},
        eliminar: fora,
        destaque: cand,
      );
    }
    // Nível 2: duas cores presas nas mesmas duas linhas/colunas.
    for (final porLinha in [true, false]) {
      final abertas = [
        for (final r in piscinas)
          if (!_temCapi(st, r)) r,
      ];
      for (var a = 0; a < abertas.length; a++) {
        for (var b = a + 1; b < abertas.length; b++) {
          final ca = _cand(st, abertas[a]), cb = _cand(st, abertas[b]);
          final eixo = {
            for (final c in [...ca, ...cb]) porLinha ? p.linha(c) : p.coluna(c),
          };
          if (eixo.length != 2) continue;
          final fora = <int>[];
          for (final i in eixo) {
            for (final c in _cand(st, (porLinha ? linhas : colunas)[i])) {
              final r = p.regioes[c];
              if (r != abertas[a].indice && r != abertas[b].indice) fora.add(c);
            }
          }
          if (fora.isEmpty) continue;
          return Passo(
            nivel: 2,
            texto: porLinha
                ? textoTr(
                    'As cores {cor} e {cor2} só cabem nas mesmas duas '
                    'linhas. As duas capivaras dessas linhas são delas: o '
                    'resto fica vazio.',
                  )
                : textoTr(
                    'As cores {cor} e {cor2} só cabem nas mesmas duas '
                    'colunas. As duas capivaras dessas colunas são delas: o '
                    'resto fica vazio.',
                  ),
            args: {
              'cor': nomeDaCor(abertas[a].indice),
              'cor2': nomeDaCor(abertas[b].indice),
            },
            eliminar: fora,
            destaque: [...ca, ...cb],
          );
        }
      }
    }
    if (nivelMax < 3) return null;

    // Nível 3: "e se a capivara ficasse aqui?" – se isso deixa alguma
    // linha, coluna, cor ou laranja sem saída, a casa fica vazia.
    for (var c = 0; c < p.casas; c++) {
      if (st[c] != desconhecida) continue;
      final teste = List.of(st);
      colocar(teste, c);
      if (!_impossivel(teste)) continue;
      // Acha quem ficou sem saída, para explicar.
      var texto = textoTr(
        'Se uma capivara ficasse nesta casa, outra parte da grade ficaria '
        'sem lugar possível. Então esta casa fica vazia.',
      );
      var numero = 0;
      var cor = '';
      var destaque = <int>[];
      for (final u in unidades) {
        if (!_temCapi(teste, u) && _cand(teste, u).isEmpty) {
          texto = switch (u.tipo) {
            'piscina' => textoTr(
              'Se uma capivara ficasse nesta casa, a cor {cor} ficaria sem '
              'lugar possível. Então esta casa fica vazia.',
            ),
            'linha' => textoTr(
              'Se uma capivara ficasse nesta casa, a linha {n} ficaria sem '
              'lugar possível. Então esta casa fica vazia.',
            ),
            _ => textoTr(
              'Se uma capivara ficasse nesta casa, a coluna {n} ficaria sem '
              'lugar possível. Então esta casa fica vazia.',
            ),
          };
          numero = u.numero;
          cor = nomeDaCor(u.indice);
          destaque = _cand(st, u);
          break;
        }
      }
      if (destaque.isEmpty) {
        texto = textoTr(
          'Se uma capivara ficasse nesta casa, uma laranja ficaria sem lugar '
          'possível. Então esta casa fica vazia.',
        );
        destaque = p.laranjas.keys.toList();
      }
      return Passo(
        nivel: 3,
        texto: texto,
        args: {'n': numero, 'cor': cor},
        eliminar: [c],
        destaque: destaque,
      );
    }
    return null;
  }

  void aplicar(List<int> st, Passo passo) {
    for (final c in passo.colocar) {
      colocar(st, c);
    }
    for (final c in passo.eliminar) {
      if (st[c] == desconhecida) st[c] = vazia;
    }
  }

  /// Resolve do zero. Devolve a técnica mais difícil usada (1 a 3) e
  /// quantos passos de cada nível, ou null se precisaria chutar.
  ({int nivel, List<int> passos})? avaliar({int nivelMax = 3}) {
    final st = estadoInicial();
    var maior = 1;
    final passos = [0, 0, 0, 0];
    while (st.where((s) => s == capivara).length < p.n) {
      if (_impossivel(st)) return null;
      final passo = proximoPasso(st, nivelMax: nivelMax);
      if (passo == null) return null;
      if (passo.nivel > maior) maior = passo.nivel;
      passos[passo.nivel]++;
      aplicar(st, passo);
    }
    for (var r = 0; r < p.n; r++) {
      if (st[r * p.n + p.solucao[r]] != capivara) return null;
    }
    return (nivel: maior, passos: passos);
  }

  /// Dica para o jogador: parte só do que ele acertou (capivaras certas e
  /// casas marcadas como vazias que realmente são vazias).
  Passo? dica(List<int> doJogador) {
    final st = estadoInicial();
    for (var c = 0; c < p.casas; c++) {
      if (doJogador[c] == capivara && p.ehCapivaraDaSolucao(c)) colocar(st, c);
    }
    for (var c = 0; c < p.casas; c++) {
      if (doJogador[c] == vazia &&
          !p.ehCapivaraDaSolucao(c) &&
          st[c] == desconhecida) {
        st[c] = vazia;
      }
    }
    // Pula os passos que só repetem o que o jogador já marcou.
    for (var i = 0; i < 400; i++) {
      final passo = proximoPasso(st);
      if (passo == null) return null;
      final novo =
          passo.colocar.any((c) => doJogador[c] != capivara) ||
          passo.eliminar.any((c) => doJogador[c] == desconhecida);
      if (novo) {
        return Passo(
          nivel: passo.nivel,
          texto: passo.texto,
          args: passo.args,
          destaque: passo.destaque,
          colocar: [
            for (final c in passo.colocar)
              if (doJogador[c] != capivara) c,
          ],
          eliminar: [
            for (final c in passo.eliminar)
              if (doJogador[c] == desconhecida) c,
          ],
        );
      }
      aplicar(st, passo);
    }
    return null;
  }
}
