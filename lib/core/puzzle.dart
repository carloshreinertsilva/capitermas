/// Nome de cada cor do tabuleiro, em português (é a chave da tradução), na
/// mesma ordem de `Tema.piscinas`: a região `r` é pintada com a cor
/// `r % 10`. Como uma grade tem no máximo 10 regiões, cada região de uma fase
/// tem uma cor só dela, e as dicas podem chamá-la pelo nome.
const nomesDasCores = <String>[
  'azul',
  'amarela',
  'rosa',
  'verde',
  'lilás',
  'pêssego',
  'verde-água',
  'azul-escura',
  'bege',
  'magenta',
];

/// Nome da cor da região [regiao] (veja [nomesDasCores]).
String nomeDaCor(int regiao) => nomesDasCores[regiao % nomesDasCores.length];

/// Um puzzle do CapiFind!.
///
/// A grade n×n é dividida em [n] regiões, cada uma de uma cor. A solução
/// põe uma capivara por linha, por coluna e por cor, sem duas capivaras
/// encostadas (nem na diagonal).
///
/// O tabuleiro começa sempre limpo: nada nele entrega de saída uma casa sem
/// capivara (decisão do Carlos: sem pedras nem laranjas com número).
class Puzzle {
  Puzzle({
    required this.id,
    required this.n,
    required this.regioes,
    required this.solucao,
    this.nivel = 1,
  });

  final String id;
  final int n;

  /// Região de cada casa (índice = linha * n + coluna), de 0 a n-1.
  final List<int> regioes;

  /// Coluna da capivara em cada linha.
  final List<int> solucao;

  /// Ritmo da fase: 1 respiro, 2 média, 3 desafio (tool/gerar_fases.dart).
  final int nivel;

  /// Fase de desafio: ganha o selo na lista, na partida e na vitória.
  bool get desafio => nivel == 3;

  int get casas => n * n;
  int linha(int c) => c ~/ n;
  int coluna(int c) => c % n;

  bool ehCapivaraDaSolucao(int c) => solucao[linha(c)] == coluna(c);

  /// As até 8 casas em volta de [c].
  List<int> vizinhas(int c) {
    final r = linha(c), k = coluna(c);
    final out = <int>[];
    for (var dr = -1; dr <= 1; dr++) {
      for (var dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) continue;
        final rr = r + dr, cc = k + dc;
        if (rr < 0 || cc < 0 || rr >= n || cc >= n) continue;
        out.add(rr * n + cc);
      }
    }
    return out;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'n': n,
    'r': regioes.join(),
    's': solucao,
    't': nivel,
  };

  factory Puzzle.fromJson(Map<String, dynamic> j) => Puzzle(
    id: j['id'] as String,
    n: j['n'] as int,
    regioes: (j['r'] as String).split('').map(int.parse).toList(),
    solucao: (j['s'] as List).cast<int>(),
    nivel: (j['t'] as int?) ?? 1,
  );
}
