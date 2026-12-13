import 'package:flutter/material.dart';

import '../core/mais_jogos.dart';
import '../l10n/idioma.dart';
import '../servicos.dart';
import '../services/links.dart';
import '../ui/tema.dart';

/// O botão fixo "Mais jogos" diz isso mesmo só onde há jogos para mostrar;
/// no iPhone (nenhum outro jogo na App Store ainda) ele leva às redes.
bool get temOutrosJogosNaLoja => jogosNaLoja(lojaDoAparelho).isNotEmpty;

/// Rótulo do botão fixo: "Mais jogos" ou, sem jogos na loja, "Siga o Capi".
String rotuloDoMaisJogos() =>
    temOutrosJogosNaLoja ? tr('Mais jogos') : tr('Siga o Capi');

/// Ícone do botão fixo: controle de jogo, ou um coração só com as redes.
IconData get iconeDoMaisJogos => temOutrosJogosNaLoja
    ? Icons.sports_esports_rounded
    : Icons.favorite_rounded;

/// O convite de hoje para a tela de vitória, ou null (regra em
/// core/mais_jogos.dart).
OutroJogo? conviteDeHoje(Servicos s) {
  final p = s.progresso;
  return PoliticaDeConvite.escolher(
    hoje: s.hoje,
    primeiroDia: p.primeiroDia,
    fasesJogadas: p.fasesJogadas,
    livreDeAnuncios: p.livreDeAnuncios,
    loja: lojaDoAparelho,
    ultimoConvite: p.conviteMostradoEm,
    ultimoAgoraNao: p.conviteRecusadoEm,
    tocados: p.jogosTocados,
    rodizio: p.rodizioDoConvite,
  );
}

/// Abre a página de [jogo] na loja e tira o jogo do convite.
void abrirJogo(BuildContext context, OutroJogo jogo) {
  Escopo.of(context).progresso.marcarJogoTocado(jogo.id);
  abrirLink(context, Links.naPlay(jogo.pacote));
}

/// A folha "Já conhece nossos outros jogos?": um cartão por jogo da loja
/// do aparelho e, embaixo, "Siga o Capi". Sem jogos (iPhone), só as redes.
Future<void> mostrarMaisJogos(BuildContext context) {
  final jogos = jogosNaLoja(lojaDoAparelho);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (c) => SafeArea(
      child: Centralizado(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(c).height * .9,
            ),
            child: Painel(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            jogos.isEmpty
                                ? tr('Siga o Capi')
                                : tr('Já conhece nossos outros jogos?'),
                            style: Tema.titulo(24),
                          ),
                        ),
                        const SizedBox(width: 8),
                        BotaoRedondo(
                          rotulo: tr('Fechar'),
                          icone: Icons.close_rounded,
                          tamanho: 40,
                          aoTocar: () => Navigator.of(c).pop(),
                        ),
                      ],
                    ),
                    for (final j in jogos) ...[
                      const SizedBox(height: 12),
                      _CartaoDoJogo(jogo: j),
                    ],
                    if (jogos.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Text(tr('Siga o Capi'), style: Tema.titulo(20)),
                    ],
                    const SizedBox(height: 10),
                    const _Redes(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _IconeDoJogo extends StatelessWidget {
  const _IconeDoJogo(this.jogo, {this.tamanho = 56});
  final OutroJogo jogo;
  final double tamanho;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(tamanho * .22),
      child: Image.asset(
        jogo.icone,
        width: tamanho,
        height: tamanho,
        fit: BoxFit.cover,
      ),
    ),
  );
}

/// Nome e frase do jogo, ao lado do ícone.
class _NomeEFrase extends StatelessWidget {
  const _NomeEFrase(this.jogo);
  final OutroJogo jogo;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(jogo.nome, style: Tema.titulo(20)),
      Text(tr(jogo.frase), style: Tema.texto(14)),
    ],
  );
}

class _CartaoDoJogo extends StatelessWidget {
  const _CartaoDoJogo({required this.jogo});
  final OutroJogo jogo;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _IconeDoJogo(jogo),
        const SizedBox(width: 10),
        Expanded(child: _NomeEFrase(jogo)),
        const SizedBox(width: 8),
        SizedBox(
          width: 112,
          child: BotaoGrande(
            rotulo: tr('Baixar {jogo}', {'jogo': jogo.nome}),
            texto: tr('Baixar'),
            cor: Tema.turquesa,
            corBorda: Tema.turquesaEscura,
            altura: 46,
            tamanhoTexto: 18,
            aoTocar: () => abrirJogo(context, jogo),
          ),
        ),
      ],
    );
  }
}

class _Redes extends StatelessWidget {
  const _Redes();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: BotaoGrande(
            rotulo: tr('Abrir o Instagram do Capi'),
            texto: 'Instagram',
            icone: Icons.photo_camera_rounded,
            cor: Tema.madeira,
            corBorda: Tema.madeiraEscura,
            altura: 52,
            tamanhoTexto: 18,
            aoTocar: () => abrirLink(context, Links.instagram),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: BotaoGrande(
            rotulo: tr('Abrir o TikTok do Capi'),
            texto: 'TikTok',
            icone: Icons.music_note_rounded,
            cor: Tema.madeira,
            corBorda: Tema.madeiraEscura,
            altura: 52,
            tamanhoTexto: 18,
            aoTocar: () => abrirLink(context, Links.tiktok),
          ),
        ),
      ],
    );
  }
}

/// O cartão de convite da tela de vitória: um jogo, "Agora não" e
/// "Conhecer". Quem decide se aparece é a tela (com [conviteDeHoje]).
class CartaoDeConvite extends StatelessWidget {
  const CartaoDeConvite({
    super.key,
    required this.jogo,
    required this.aoConhecer,
    required this.aoRecusar,
  });

  final OutroJogo jogo;
  final VoidCallback aoConhecer;
  final VoidCallback aoRecusar;

  @override
  Widget build(BuildContext context) {
    return Painel(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            tr('Já conhece nossos outros jogos?'),
            style: Tema.titulo(18, cor: Tema.madeira),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _IconeDoJogo(jogo, tamanho: 52),
              const SizedBox(width: 10),
              Expanded(child: _NomeEFrase(jogo)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: BotaoGrande(
                  rotulo: tr('Agora não'),
                  texto: tr('Agora não'),
                  cor: Tema.madeira,
                  corBorda: Tema.madeiraEscura,
                  altura: 46,
                  tamanhoTexto: 18,
                  aoTocar: aoRecusar,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BotaoGrande(
                  rotulo: tr('Conhecer {jogo}', {'jogo': jogo.nome}),
                  texto: tr('Conhecer'),
                  cor: Tema.turquesa,
                  corBorda: Tema.turquesaEscura,
                  altura: 46,
                  tamanhoTexto: 18,
                  aoTocar: aoConhecer,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
