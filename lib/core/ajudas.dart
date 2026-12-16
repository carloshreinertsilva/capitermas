/// Ajudas de consumo da partida, além da dica que explica o raciocínio.
///
/// Cada uma tem um estoque. Sem estoque, o jogador troca laranjas ou vê um
/// anúncio premiado; o Clube usa sem limite e sem anúncio.
library;

import 'solver.dart' show textoTr;

enum Ajuda {
  /// Põe no tabuleiro uma das capivaras que faltam.
  capi(inicial: 1, laranjas: 150),

  /// Deixa folhinhas em casas sem capivara.
  folhas(inicial: 2, laranjas: 60),

  /// Apaga um erro: a lupa volta e ele não conta nas estrelas.
  volta(inicial: 1, laranjas: 100);

  const Ajuda({required this.inicial, required this.laranjas});

  /// Estoque de quem começa a jogar.
  final int inicial;

  /// Preço em laranjas.
  final int laranjas;

  /// Textos em português: são as chaves da tradução.
  String get nome => switch (this) {
    capi => textoTr('Achar capi'),
    folhas => textoTr('Folhinhas'),
    volta => textoTr('Voltar erro'),
  };

  String get explicacao => switch (this) {
    capi => textoTr(
      'Mostra onde está uma das capivaras que faltam. Nas estrelas, conta '
      'como uma dica.',
    ),
    folhas => textoTr(
      'Deixa folhinhas em várias casas onde não tem capivara. Nas '
      'estrelas, conta como uma dica.',
    ),
    volta => textoTr(
      'Apaga um erro desta partida: a lupa volta e ele não conta nas '
      'estrelas.',
    ),
  };

  /// O que o vídeo premiado dá ("Assista até o fim para ganhar ...").
  String get premio => switch (this) {
    capi => textoTr('uma capivara achada'),
    folhas => textoTr('folhinhas no tabuleiro'),
    volta => textoTr('a sua lupa de volta'),
  };
}
