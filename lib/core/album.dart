/// Álbum de capis: cada Desafio da campanha vencido revela uma capivara
/// disfarçada. É só coleção, sem vantagem no jogo. O que já foi achado sai
/// das fases concluídas, então não há nada a mais para guardar, e quem já
/// tinha vencido Desafios encontra as capis no álbum.
///
/// As imagens (assets/album/) saem de tool/gerar_album.py.
library;

class CapiDoAlbum {
  const CapiDoAlbum(this.id, this.nome, this.esconderijo);

  final String id;

  /// Em português: são as chaves da tradução.
  final String nome;
  final String esconderijo;

  String get imagem => 'assets/album/$id.webp';

  /// A fase (Desafio) que revela esta capi.
  int get fase => (album.indexOf(this) + 1) * fasesPorCapi;
}

/// De quantas em quantas fases há um Desafio (tool/gerar_fases.dart).
const fasesPorCapi = 5;

const album = <CapiDoAlbum>[
  CapiDoAlbum('roca', 'Capi da Roça', 'Atrás do espantalho'),
  CapiDoAlbum('chef', 'Capi Chef', 'Dentro do panelão de sopa'),
  CapiDoAlbum('ferias', 'Capi de Férias', 'No meio das boias da piscina'),
  CapiDoAlbum('obra', 'Capi da Obra', 'Embaixo do carrinho de mão'),
  CapiDoAlbum('pirata', 'Capi Pirata', 'No baú do tesouro'),
  CapiDoAlbum('inverno', 'Capi de Inverno', 'Atrás do boneco de neve'),
  CapiDoAlbum('florida', 'Capi Florida', 'No canteiro de margaridas'),
  CapiDoAlbum('detetive', 'Capi Detetive', 'Bem atrás de você'),
  CapiDoAlbum('mago', 'Capi Mágica', 'Atrás de uma nuvem de fumaça'),
  CapiDoAlbum('heroi', 'Super Capi', 'No alto do prédio mais alto'),
  CapiDoAlbum('nuvem', 'Capi das Nuvens', 'Na nuvem mais fofa do céu'),
  CapiDoAlbum('rei', 'Capi Real', 'Atrás do trono'),
];

/// A capi que a fase [fase] revela, ou null se ela não revela nenhuma.
CapiDoAlbum? capiDaFase(int fase) {
  if (fase % fasesPorCapi != 0) return null;
  final i = fase ~/ fasesPorCapi - 1;
  return i < album.length ? album[i] : null;
}
