/// Quem pode usar o "marcar automático" numa partida.
///
/// O Automático é do Clube CapiFind. Quem não é do Clube (inclusive quem
/// comprou só "Sem anúncios") usa de graça nas primeiras fases da campanha,
/// para conhecer o recurso, e nas demais o libera para a partida vendo um
/// anúncio premiado. A fase do dia não é grátis.
library;

/// Última fase da campanha em que o Automático é grátis para todos (1 a
/// 5). Combina com a política de anúncios: nenhum intersticial antes de
/// concluir a fase 6.
const ultimaFaseComAutomaticoGratis = 5;

/// true = o jogador pode ligar o Automático nesta partida.
///
/// [fase] é o número da fase da campanha; null para a fase do dia.
/// [liberadoPorAnuncio] vale só para a partida em que o anúncio foi visto
/// (quem guarda isso é a tela da partida).
bool podeUsarAutomatico({
  required bool clube,
  required int? fase,
  required bool liberadoPorAnuncio,
}) {
  if (clube || liberadoPorAnuncio) return true;
  return fase != null && fase <= ultimaFaseComAutomaticoGratis;
}
