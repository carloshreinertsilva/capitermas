/// Os outros jogos do Capi e a regra do cartão de convite ("Já conhece
/// nossos outros jogos?"). Puro: sem Flutter, testável.
///
/// O botão fixo "Mais jogos" mostra todos os jogos da loja do aparelho; o
/// cartão de convite, na tela de vitória, mostra um só, quando a
/// [PoliticaDeConvite] deixar.
library;

import 'calendario.dart';

/// A loja de aplicativos do aparelho.
enum LojaDoAparelho {
  /// Android e o site: os links vão para a Google Play.
  play,

  /// iPhone e Mac: nada de link nem menção à Play Store (a Apple recusa).
  appStore,
}

/// Um outro jogo do Capi.
class OutroJogo {
  const OutroJogo({
    required this.id,
    required this.nome,
    required this.frase,
    required this.icone,
    required this.pacote,
    required this.naPlay,
    this.naAppStore = false,
  });

  /// Identificador curto (guardado no progresso quando a pessoa toca).
  final String id;

  /// Nome do jogo (marca: não se traduz).
  final String nome;

  /// Uma frase sobre o jogo, em português: a chave de `tr`.
  final String frase;

  /// Ícone em `assets/jogos/`.
  final String icone;

  /// Pacote na Google Play.
  final String pacote;

  /// Já está publicado na Google Play.
  final bool naPlay;

  /// Já está publicado na App Store (nenhum, por enquanto).
  final bool naAppStore;

  bool estaNa(LojaDoAparelho loja) => switch (loja) {
    LojaDoAparelho.play => naPlay,
    LojaDoAparelho.appStore => naAppStore,
  };
}

/// Os outros jogos, na ordem do rodízio. O CapiFind! não entra (é este).
const outrosJogos = <OutroJogo>[
  OutroJogo(
    id: 'capiblocks',
    nome: 'CapiBlocks',
    frase: 'Encaixe blocos, faça combos e desafie os amigos',
    icone: 'assets/jogos/capiblocks.webp',
    pacote: 'com.capiblocks.app',
    naPlay: true,
  ),
  OutroJogo(
    id: 'capiwisp',
    nome: 'CapiWisp!',
    frase: 'Uma lagoa nova por dia, igual para todo mundo',
    icone: 'assets/jogos/capiwisp.webp',
    pacote: 'br.dev.chstech.wisp',
    naPlay: true,
  ),
  // Ainda não está na Play Store (em 13/12/2026 a página dá 404): pronto e
  // desligado. Quando sair, é só trocar naPlay para true.
  OutroJogo(
    id: 'capihard',
    nome: 'CapiHard',
    frase: '200 fases de desviar. Até qual você chega?',
    icone: 'assets/jogos/capihard.webp',
    pacote: 'com.capihard.app',
    naPlay: false,
  ),
];

/// Os jogos que dá para mostrar na [loja] do aparelho.
List<OutroJogo> jogosNaLoja(
  LojaDoAparelho loja, {
  List<OutroJogo> jogos = outrosJogos,
}) => [
  for (final j in jogos)
    if (j.estaNa(loja)) j,
];

/// Quando o cartão de convite pode aparecer na tela de vitória.
///
/// * Só a partir do 2º dia de uso e de [fasesMinimas] fases jogadas
///   (campanha e fases do dia concluídas).
/// * No máximo um por dia.
/// * Depois de "Agora não", só volta em [esperaDepoisDoNao].
/// * Jogo que a pessoa já tocou ("Conhecer" ou "Baixar") sai do rodízio.
/// * Nunca para quem é livre de anúncios (compra ou Clube).
/// * Só jogos que estão na loja do aparelho: no iPhone, enquanto nenhum
///   outro jogo estiver na App Store, nunca.
/// * Rodízio: a partir de [rodizio], o primeiro jogo disponível na ordem de
///   [outrosJogos].
abstract final class PoliticaDeConvite {
  static const fasesMinimas = 5;
  static const esperaDepoisDoNao = 7;

  /// O jogo do convite de hoje, ou null se não for para mostrar.
  static OutroJogo? escolher({
    required DateTime hoje,
    required DateTime primeiroDia,
    required int fasesJogadas,
    required bool livreDeAnuncios,
    required LojaDoAparelho loja,
    DateTime? ultimoConvite,
    DateTime? ultimoAgoraNao,
    Set<String> tocados = const {},
    int rodizio = 0,
    List<OutroJogo> jogos = outrosJogos,
  }) {
    if (livreDeAnuncios) return null;
    final dia = diasDesdeMarco(hoje);
    if (dia - diasDesdeMarco(primeiroDia) < 1) return null;
    if (fasesJogadas < fasesMinimas) return null;
    if (ultimoConvite != null && diasDesdeMarco(ultimoConvite) >= dia) {
      return null;
    }
    if (ultimoAgoraNao != null &&
        dia - diasDesdeMarco(ultimoAgoraNao) < esperaDepoisDoNao) {
      return null;
    }
    if (jogos.isEmpty) return null;
    for (var i = 0; i < jogos.length; i++) {
      final j = jogos[(rodizio + i) % jogos.length];
      if (j.estaNa(loja) && !tocados.contains(j.id)) return j;
    }
    return null;
  }

  /// O [rodizio] a guardar depois de mostrar [jogo]: o próximo da lista.
  static int proximoRodizio(
    OutroJogo jogo, {
    List<OutroJogo> jogos = outrosJogos,
  }) => (jogos.indexWhere((j) => j.id == jogo.id) + 1) % jogos.length;
}
