import 'package:flutter/material.dart';

import '../core/automatico.dart';
import '../l10n/idioma.dart';
import '../servicos.dart';
import '../services/estatisticas.dart';
import '../services/links.dart';
import '../ui/desenhos.dart';
import '../ui/tema.dart';
import 'loja.dart';
import 'mais_jogos.dart';

/// Marcador das regras em "Como jogar".
const _marcador = Padding(
  padding: EdgeInsets.only(top: 3),
  child: Icon(Icons.spa_rounded, size: 18, color: Tema.turquesa),
);

class TelaConfiguracoes extends StatelessWidget {
  const TelaConfiguracoes({super.key});

  void _comoJogar(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (c) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Painel(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Image.asset(
                            'assets/capi/aponta_caramelo.webp',
                            height: 100,
                          ),
                        ),
                        Text(tr('Como jogar'), style: Tema.titulo(26)),
                        const SizedBox(height: 8),
                        for (final (icone, regra) in <(Widget, String)>[
                          (
                            _marcador,
                            tr(
                              'As capivaras estão escondidas nos blocos coloridos. Cada cor esconde uma capivara só, e tem também uma em cada linha e em cada coluna.',
                            ),
                          ),
                          (
                            _marcador,
                            tr(
                              'Capivaras não podem encostar uma na outra, nem na diagonal.',
                            ),
                          ),
                          // Os dois toques, com o desenho do que aparece
                          // na casa.
                          (
                            const IconeDoToque(duplo: false, tamanho: 26),
                            tr(
                              'Um toque: aqui não tem capi. A casa ganha uma folhinha; toque de novo para tirar.',
                            ),
                          ),
                          (
                            const IconeDoToque(duplo: true, tamanho: 26),
                            tr(
                              'Dois toques rápidos: achei o capi! A capivara aparece na casa.',
                            ),
                          ),
                          (
                            _marcador,
                            tr(
                              'Arraste o dedo para deixar folhinhas em várias casas.',
                            ),
                          ),
                          (_marcador, tr('Pedra: ali não cabe capivara.')),
                          (
                            _marcador,
                            tr(
                              'Laranja: o número conta as capivaras nas 8 casas em volta. A laranja ocupa a casa.',
                            ),
                          ),
                          (
                            _marcador,
                            tr(
                              'Você tem 3 lupas: capivara na casa errada não fica, a casa ganha folhinha e você perde uma lupa. Sem lupas, dá para continuar com um anúncio ou recomeçar.',
                            ),
                          ),
                          (
                            _marcador,
                            tr(
                              'Estrelas: 3 sem erros nem dicas, 2 com um só erro ou dica, 1 com mais que isso.',
                            ),
                          ),
                          (
                            _marcador,
                            tr(
                              'Com leitor de tela: ativar a casa deixa ou tira a folhinha, e a ação de toque longo põe a capivara.',
                            ),
                          ),
                        ])
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 26,
                                  child: Center(child: icone),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(regra, style: Tema.texto(16)),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                BotaoGrande(
                  rotulo: tr('Fechar como jogar'),
                  texto: tr('Entendi!'),
                  largura: double.infinity,
                  altura: 54,
                  aoTocar: () => Navigator.of(c).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final servicos = Escopo.of(context);
    final prog = servicos.progresso;
    return Scaffold(
      body: FundoDoJogo(
        animado: false,
        child: SafeArea(
          child: Centralizado(
            child: Column(
              children: [
                BarraDeTopo(titulo: tr('Configurações')),
                Expanded(
                  child: ListenableBuilder(
                    listenable: prog,
                    builder: (context, _) => ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Painel(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: Column(
                            children: [
                              _Interruptor(
                                titulo: tr('Marcar automático'),
                                // Quem não é do Clube fica sabendo aqui
                                // que o recurso é do Clube (regra em
                                // core/automatico.dart).
                                subtitulo: [
                                  tr(
                                    'Ao pôr uma capivara, as casas que ela descarta ganham folhinha.',
                                  ),
                                  if (!prog.clube)
                                    tr(
                                      'Recurso do Clube: grátis até a fase {n}; depois, um anúncio libera em cada fase.',
                                      {'n': ultimaFaseComAutomaticoGratis},
                                    ),
                                ].join(' '),
                                valor: prog.marcarAutomatico,
                                aoMudar: prog.definirMarcarAutomatico,
                              ),
                              const Divider(color: Tema.madeiraClara),
                              _Interruptor(
                                titulo: tr('Música'),
                                subtitulo: tr('Música de fundo do jogo.'),
                                valor: prog.musica,
                                aoMudar: prog.definirMusica,
                              ),
                              const Divider(color: Tema.madeiraClara),
                              _Interruptor(
                                titulo: tr('Som'),
                                subtitulo: tr('Efeitos sonoros do jogo.'),
                                valor: prog.som,
                                aoMudar: prog.definirSom,
                              ),
                              // Só onde há estatísticas (Android e iPhone,
                              // com o Firebase configurado): ligada até a
                              // pessoa desligar, como no CapiHard.
                              if (Estatisticas.existe) ...[
                                const Divider(color: Tema.madeiraClara),
                                _Interruptor(
                                  titulo: tr('Estatísticas de uso'),
                                  subtitulo: tr(
                                    'Anônimas: ajudam a achar as fases em que as pessoas travam.',
                                  ),
                                  valor: prog.estatisticas,
                                  aoMudar: prog.definirEstatisticas,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        _SeletorDeIdioma(
                          salvo: prog.idioma,
                          aoEscolher: (v) {
                            prog.definirIdioma(v);
                            Lingua.atual.value = escolherIdioma(v);
                          },
                        ),
                        const SizedBox(height: 20),
                        BotaoGrande(
                          rotulo: tr('Como jogar'),
                          texto: tr('Como jogar'),
                          icone: Icons.help_rounded,
                          cor: Tema.turquesa,
                          corBorda: Tema.turquesaEscura,
                          largura: double.infinity,
                          altura: 60,
                          tamanhoTexto: 22,
                          aoTocar: () => _comoJogar(context),
                        ),
                        const SizedBox(height: 14),
                        BotaoGrande(
                          rotulo: rotuloDoMaisJogos(),
                          texto: rotuloDoMaisJogos(),
                          icone: iconeDoMaisJogos,
                          cor: Tema.madeira,
                          corBorda: Tema.madeiraEscura,
                          largura: double.infinity,
                          altura: 60,
                          tamanhoTexto: 22,
                          aoTocar: () => mostrarMaisJogos(context),
                        ),
                        const SizedBox(height: 14),
                        BotaoGrande(
                          rotulo: tr('Restaurar compras'),
                          texto: tr('Restaurar compras'),
                          icone: Icons.restore_rounded,
                          cor: Tema.madeira,
                          corBorda: Tema.madeiraEscura,
                          largura: double.infinity,
                          altura: 60,
                          tamanhoTexto: 22,
                          // O site de demonstração não tem loja.
                          aoTocar: servicos.loja.existe
                              ? () => restaurarCompras(context)
                              : null,
                        ),
                        // Onde a lei exige (consentimento do Google).
                        if (servicos.anuncios.opcoesDePrivacidade) ...[
                          const SizedBox(height: 14),
                          BotaoGrande(
                            rotulo: tr('Opções de privacidade'),
                            texto: tr('Opções de privacidade'),
                            icone: Icons.privacy_tip_rounded,
                            cor: Tema.madeira,
                            corBorda: Tema.madeiraEscura,
                            largura: double.infinity,
                            altura: 60,
                            tamanhoTexto: 22,
                            aoTocar: () =>
                                servicos.anuncios.mostrarOpcoesDePrivacidade(),
                          ),
                        ],
                        const SizedBox(height: 16),
                        Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            LinkDeTexto(
                              texto: tr('Termos de Uso'),
                              aoTocar: () => abrirLink(context, Links.termos),
                            ),
                            Text(' · ', style: Tema.texto(13)),
                            LinkDeTexto(
                              texto: tr('Política de Privacidade'),
                              aoTocar: () =>
                                  abrirLink(context, Links.privacidade),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            tr('CapiFind! · versão {versao}', {
                              'versao': versaoDoJogo,
                            }),
                            style: Tema.texto(13, cor: Tema.madeira),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Interruptor extends StatelessWidget {
  const _Interruptor({
    required this.titulo,
    required this.subtitulo,
    required this.valor,
    required this.aoMudar,
  });

  final String titulo;
  final String subtitulo;
  final bool valor;
  final ValueChanged<bool> aoMudar;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: valor
          ? tr('{titulo} ligado', {'titulo': titulo})
          : tr('{titulo} desligado', {'titulo': titulo}),
      toggled: valor,
      button: true,
      excludeSemantics: true,
      onTap: () => aoMudar(!valor),
      child: Material(
        type: MaterialType.transparency,
        child: SwitchListTile(
          value: valor,
          onChanged: aoMudar,
          title: Text(titulo, style: Tema.titulo(20)),
          subtitle: Text(subtitulo, style: Tema.texto(14)),
        ),
      ),
    );
  }
}

/// Escolha do idioma: automático (o do aparelho) ou um dos três.
class _SeletorDeIdioma extends StatelessWidget {
  const _SeletorDeIdioma({required this.salvo, required this.aoEscolher});

  /// 'auto', 'pt', 'en' ou 'es'.
  final String salvo;
  final ValueChanged<String> aoEscolher;

  @override
  Widget build(BuildContext context) {
    final opcoes = <(String, String)>[
      (idiomaAutomatico, tr('Automático')),
      for (final i in Idioma.values) (i.name, i.nome),
    ];
    return Painel(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.language_rounded, color: Tema.turquesa),
              const SizedBox(width: 8),
              Expanded(child: Text(tr('Idioma'), style: Tema.titulo(20))),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (valor, nome) in opcoes)
                _OpcaoDeIdioma(
                  texto: nome,
                  rotulo: tr('Idioma: {nome}', {'nome': nome}),
                  escolhida: valor == salvo,
                  aoTocar: () => aoEscolher(valor),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OpcaoDeIdioma extends StatelessWidget {
  const _OpcaoDeIdioma({
    required this.texto,
    required this.rotulo,
    required this.escolhida,
    required this.aoTocar,
  });

  final String texto;
  final String rotulo;
  final bool escolhida;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: rotulo,
      button: true,
      selected: escolhida,
      excludeSemantics: true,
      onTap: aoTocar,
      child: GestureDetector(
        onTap: aoTocar,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: escolhida ? Tema.turquesa : Tema.creme,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: escolhida ? Tema.turquesaEscura : Tema.madeiraClara,
              width: 2,
            ),
          ),
          child: Text(
            texto,
            style: Tema.texto(
              16,
              cor: escolhida ? Colors.white : Tema.tinta,
              peso: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
