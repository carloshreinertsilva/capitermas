import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/album.dart';
import '../core/calendario.dart';
import '../core/mais_jogos.dart';
import '../l10n/idioma.dart';
import '../servicos.dart';
import '../services/audio.dart';
import '../services/progresso.dart';
import '../ui/desenhos.dart';
import '../ui/tema.dart';
import 'album.dart';
import 'fases.dart';
import 'jogo.dart';
import 'mais_jogos.dart';

class TelaVitoria extends StatefulWidget {
  const TelaVitoria({
    super.key,
    required this.jogo,
    required this.resultado,
    required this.tempo,
  });

  final Jogo jogo;
  final ResultadoDaVitoria resultado;
  final Duration tempo;

  @override
  State<TelaVitoria> createState() => _TelaVitoriaState();
}

class _TelaVitoriaState extends State<TelaVitoria>
    with SingleTickerProviderStateMixin {
  late final AnimationController _festa = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();
  bool _indo = false;
  Audio? _audio;

  /// O convite para outro jogo, decidido uma vez ao montar a tela.
  OutroJogo? _convite;
  bool _conviteDecidido = false;

  /// O convite ainda está na tela (some com "Agora não" ou "Conhecer").
  bool _conviteVisivel = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = Escopo.of(context);
    // A vitória ainda é da partida: a trilha das fases segue tocando (e a
    // próxima fase entra sem troca de música).
    _audio ??= s.audio..entrarNaPartida();
    if (!_conviteDecidido) {
      _conviteDecidido = true;
      final convite = conviteDeHoje(s);
      if (convite != null) {
        _convite = convite;
        _conviteVisivel = true;
        // "Mostrado hoje" já conta, mesmo que a pessoa não toque em nada.
        // Depois do quadro: avisar o progresso agora redesenharia outras
        // telas no meio da montagem desta.
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => s.progresso.registrarConviteMostrado(convite, s.hoje),
        );
      }
    }
  }

  @override
  void dispose() {
    _audio?.sairDaPartida();
    _festa.dispose();
    super.dispose();
  }

  Future<void> _proxima() async {
    if (_indo) return;
    _indo = true;
    final s = Escopo.of(context);
    final fase = widget.jogo.fase!;
    // O intersticial, se a política deixar, aparece só aqui: entre fases.
    // Nunca junto com o convite: se ele apareceu nesta vitória, não há
    // anúncio nesta passagem.
    if (_convite == null) await s.anuncios.talvezMostrarIntersticial(fase);
    if (!mounted) return;
    await abrirFase(context, fase + 1, trocar: true);
  }

  Future<void> _compartilhar() async {
    final r = widget.resultado;
    final dia = widget.jogo.dia!;
    final estrelas = '★' * r.estrelas + '☆' * (3 - r.estrelas);
    final texto = [
      tr('CapiFind! · Fase do dia {data}', {'data': dataNoIdioma(dia)}),
      tr('{estrelas} em {tempo}', {
        'estrelas': estrelas,
        'tempo': formatarTempo(widget.tempo),
      }),
      trN(
        r.sequencia,
        '{n} dia seguido achando capivaras!',
        '{n} dias seguidos achando capivaras!',
      ),
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: texto));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tr('Texto copiado! É só colar onde quiser.'),
          style: Tema.texto(16, cor: Colors.white),
        ),
        backgroundColor: Tema.madeiraEscura,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.resultado;
    final jogo = widget.jogo;
    final total = Escopo.of(context).fases.campanha.length;
    final temProxima = !jogo.ehDiaria && jogo.fase! < total;
    return Scaffold(
      body: FundoDoJogo(
        child: SafeArea(
          child: Centralizado(
            child: LayoutBuilder(
              builder: (context, c) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: c.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          jogo.ehDiaria
                              ? tr('Fase do dia concluída!')
                              : jogo.puzzle.desafio
                              ? tr('Desafio vencido!')
                              : tr('Achou todos!'),
                          textAlign: TextAlign.center,
                          style: Tema.titulo(38, cor: Tema.laranja).copyWith(
                            shadows: const [
                              Shadow(
                                color: Tema.madeiraEscura,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          jogo.ehDiaria
                              ? dataNoIdioma(jogo.dia!)
                              : tr('Fase {n} concluída', {'n': jogo.fase}),
                          style: Tema.texto(18, cor: Tema.madeira),
                        ),
                        const SizedBox(height: 8),
                        AnimatedBuilder(
                          animation: _festa,
                          builder: (_, child) {
                            final t = Curves.elasticOut.transform(_festa.value);
                            return Transform.scale(
                              scale: .4 + .6 * t,
                              child: Transform.rotate(
                                angle: sin(_festa.value * pi * 4) * .05,
                                child: child,
                              ),
                            );
                          },
                          child: Semantics(
                            label: r.novaCapi == null
                                ? tr('Capivara comemorando')
                                : tr(r.novaCapi!.nome),
                            image: true,
                            child: SizedBox(
                              height: min(200, c.maxHeight * .26),
                              child: r.novaCapi == null
                                  ? Image.asset(
                                      'assets/capi/comemora_caramelo.webp',
                                    )
                                  : _Revelacao(r.novaCapi!, anim: _festa),
                            ),
                          ),
                        ),
                        if (r.novaCapi case final capi?) ...[
                          const SizedBox(height: 8),
                          _NovaNoAlbum(capi),
                        ],
                        const SizedBox(height: 8),
                        Semantics(
                          label: trN(r.estrelas, '{n} estrela', '{n} estrelas'),
                          excludeSemantics: true,
                          child: Estrelas(qtd: r.estrelas, tamanho: 54),
                        ),
                        const SizedBox(height: 12),
                        Painel(
                          child: Column(
                            children: [
                              _Linha(
                                icone: const Icon(
                                  Icons.timer_outlined,
                                  color: Tema.madeira,
                                ),
                                texto: tr('Tempo'),
                                valor: formatarTempo(widget.tempo),
                              ),
                              _Linha(
                                icone: const Icon(
                                  Icons.search_off_rounded,
                                  color: Tema.conflito,
                                ),
                                texto: tr('Erros'),
                                valor: '${r.erros}',
                              ),
                              _Linha(
                                icone: const IconeDica(),
                                texto: tr('Dicas usadas'),
                                valor: '${r.dicas}',
                              ),
                              if (r.novoRecorde)
                                _Linha(
                                  icone: const Icon(
                                    Icons.emoji_events_rounded,
                                    color: Tema.ouro,
                                  ),
                                  texto: tr('Novo recorde!'),
                                  valor: '',
                                ),
                              if (r.premio case final premio?)
                                _Linha(
                                  icone: const Icon(
                                    Icons.card_giftcard_rounded,
                                    color: Tema.desafio,
                                  ),
                                  texto: tr('Prêmio: {ajuda}', {
                                    'ajuda': tr(premio.nome),
                                  }),
                                  valor: '+1',
                                ),
                              if (jogo.ehDiaria)
                                _Linha(
                                  icone: const Icon(
                                    Icons.local_fire_department_rounded,
                                    color: Tema.laranja,
                                  ),
                                  texto: tr('Dias seguidos'),
                                  valor: '${r.sequencia}',
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        if (temProxima)
                          BotaoGrande(
                            rotulo: tr('Próxima fase'),
                            texto: tr('Próxima fase'),
                            icone: Icons.arrow_forward_rounded,
                            largura: double.infinity,
                            altura: 70,
                            tamanhoTexto: 28,
                            aoTocar: _proxima,
                          ),
                        if (!jogo.ehDiaria && !temProxima)
                          BotaoGrande(
                            rotulo: tr('Ver fases'),
                            texto: tr('Ver fases'),
                            icone: Icons.grid_view_rounded,
                            largura: double.infinity,
                            altura: 70,
                            aoTocar: () => Navigator.of(context)
                                .pushReplacement(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const TelaFases(),
                                  ),
                                ),
                          ),
                        if (jogo.ehDiaria)
                          BotaoGrande(
                            rotulo: tr('Compartilhar'),
                            texto: tr('Compartilhar'),
                            icone: Icons.ios_share_rounded,
                            cor: Tema.turquesa,
                            corBorda: Tema.turquesaEscura,
                            largura: double.infinity,
                            altura: 64,
                            aoTocar: _compartilhar,
                          ),
                        const SizedBox(height: 14),
                        BotaoGrande(
                          rotulo: tr('Início'),
                          texto: tr('Início'),
                          icone: Icons.home_rounded,
                          cor: Tema.madeira,
                          corBorda: Tema.madeiraEscura,
                          largura: double.infinity,
                          altura: 56,
                          tamanhoTexto: 22,
                          aoTocar: () =>
                              Navigator.of(context)
                                  .popUntil((rota) => rota.isFirst),
                        ),
                        // Abaixo dos botões principais, para não
                        // atrapalhar quem só quer seguir jogando.
                        if (_convite case final convite?
                            when _conviteVisivel) ...[
                          const SizedBox(height: 20),
                          CartaoDeConvite(
                            jogo: convite,
                            aoConhecer: () {
                              setState(() => _conviteVisivel = false);
                              abrirJogo(context, convite);
                            },
                            aoRecusar: () {
                              setState(() => _conviteVisivel = false);
                              Escopo.of(context).progresso
                                  .registrarConviteRecusado(
                                    Escopo.of(context).hoje,
                                  );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A capi do Desafio: começa como silhueta e ganha cor.
class _Revelacao extends StatelessWidget {
  const _Revelacao(this.capi, {required this.anim});
  final CapiDoAlbum capi;
  final Animation<double> anim;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      ImagemDaCapi(capi, achada: false),
      FadeTransition(
        opacity: CurvedAnimation(
          parent: anim,
          curve: const Interval(.45, .8, curve: Curves.easeIn),
        ),
        child: ImagemDaCapi(capi, achada: true),
      ),
    ],
  );
}

/// "Nova no álbum": o nome da capi achada; tocar abre o álbum.
class _NovaNoAlbum extends StatelessWidget {
  const _NovaNoAlbum(this.capi);
  final CapiDoAlbum capi;

  @override
  Widget build(BuildContext context) {
    final texto = tr('Nova no álbum: {capi}', {'capi': tr(capi.nome)});
    void abrir() => abrirAlbum(context);
    return Semantics(
      label: texto,
      button: true,
      excludeSemantics: true,
      onTap: abrir,
      child: GestureDetector(
        onTap: abrir,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
          decoration: BoxDecoration(
            color: Tema.desafio,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  texto,
                  textAlign: TextAlign.center,
                  style: Tema.texto(16, cor: Colors.white),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha({required this.icone, required this.texto, required this.valor});
  final Widget icone;
  final String texto;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$texto $valor'.trim(),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(width: 28, height: 28, child: Center(child: icone)),
            const SizedBox(width: 10),
            Expanded(child: Text(texto, style: Tema.texto(18))),
            Text(valor, style: Tema.titulo(22)),
          ],
        ),
      ),
    );
  }
}
