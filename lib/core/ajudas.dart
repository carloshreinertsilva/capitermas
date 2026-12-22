/// Ajudas de consumo da partida, além da dica que explica o raciocínio.
///
/// Cada uma tem um estoque. Sem estoque, o jogador vê um anúncio premiado;
/// o Clube usa sem limite e sem anúncio. Vencer um Desafio da campanha pela
/// primeira vez dá uma ajuda ([premioDoDesafio]).
library;

import 'solver.dart' show textoTr;

enum Ajuda {
  /// Põe no tabuleiro uma das capivaras que faltam.
  capi(inicial: 1),

  /// Deixa folhinhas em casas sem capivara.
  folhas(inicial: 1),

  /// Apaga um erro: a lupa volta e ele não conta nas estrelas.
  volta(inicial: 1);

  const Ajuda({required this.inicial});

  /// Estoque de quem começa a jogar: uma de cada, só para experimentar
  /// (decisão do Carlos, 22/12/2026). A dica segue a mesma regra
  /// (`Progresso.dicasIniciais`).
  final int inicial;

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

/// O prêmio do Desafio da [fase]: uma só ajuda, em rodízio. Folhinhas na
/// fase 5, Voltar erro na 10, Achar capi na 15, e recomeça.
Ajuda premioDoDesafio(int fase) =>
    const [Ajuda.folhas, Ajuda.volta, Ajuda.capi][(fase ~/ 5 - 1) % 3];
