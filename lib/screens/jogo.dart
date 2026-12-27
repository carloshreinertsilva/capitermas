import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../core/ajudas.dart';
import '../core/automatico.dart';
import '../core/calendario.dart';
import '../core/partida.dart';
import '../core/puzzle.dart';
import '../l10n/idioma.dart';
import '../servicos.dart';
import '../core/solver.dart' show Passo, vazia;
import '../services/audio.dart';
import '../services/estatisticas.dart';
import '../services/progresso.dart';
import '../ui/desenhos.dart';
import '../ui/festa_do_tabuleiro.dart';
import '../ui/tabuleiro.dart';
import '../ui/tema.dart';
import 'loja.dart';
import 'vitoria.dart';

/// O que está sendo jogado: uma fase da campanha ou a fase de um dia.
class Jogo {
  const Jogo.fase(this.puzzle, int this.fase) : dia = null;
  const Jogo.diaria(this.puzzle, DateTime this.dia) : fase = null;

  final Puzzle puzzle;
  final int? fase;
  final DateTime? dia;

  bool get ehDiaria => dia != null;
  String get titulo =>
      fase != null ? tr('Fase {n}', {'n': fase}) : tr('Fase do dia');
}

/// Abre a fase [fase] da campanha (1 a 60).
Future<void> abrirFase(BuildContext context, int fase, {bool trocar = false}) {
  final s = Escopo.of(context);
  final rota = MaterialPageRoute<void>(
    builder: (_) => TelaJogo(jogo: Jogo.fase(s.fases.campanha[fase - 1], fase)),
  );
  final nav = Navigator.of(context);
  return trocar ? nav.pushReplacement(rota) : nav.push(rota);
}

/// Abre a fase do dia [dia].
Future<void> abrirDiaria(BuildContext context, DateTime dia) {
  final s = Escopo.of(context);
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => TelaJogo(jogo: Jogo.diaria(s.fases.diariaDe(dia), dia)),
    ),
  );
}

class TelaJogo extends StatefulWidget {
  const TelaJogo({super.key, required this.jogo});
  final Jogo jogo;

  @override
  State<TelaJogo> createState() => _TelaJogoState();
}

class _TelaJogoState extends State<TelaJogo> with WidgetsBindingObserver {
  late final Partida _partida;
  Timer? _relogio;
  Dica? _dica;
  bool _terminou = false;

  /// Completa quando a festa do tabuleiro acaba ou o jogador a pula.
  final _fimDaFesta = Completer<void>();
  bool _iniciado = false;
  bool _cartaoSemGotas = false;
  int _errosVistos = 0;

  /// Para o som de cada mudança: capivaras e folhinhas até agora, e quando
  /// tocou a última folhinha (num arrasto, não vira uma metralhadora).
  int _capisAntes = 0;
  int _folhinhasAntes = 0;
  DateTime _ultimaFolhinha = DateTime(2000);
  late final Audio _audio;

  /// O jogador viu o anúncio premiado e liberou o Automático. Vale para
  /// esta tela inteira (inclusive se reiniciar ou recomeçar a fase), não
  /// para a próxima.
  bool _automaticoLiberado = false;

  Puzzle get p => widget.jogo.puzzle;

  /// O jogador pode ligar o Automático agora (regra em core/automatico.dart).
  bool _podeAutomatico(Progresso prog) => podeUsarAutomatico(
    clube: prog.clube,
    fase: widget.jogo.fase,
    liberadoPorAnuncio: _automaticoLiberado,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_iniciado) return;
    _iniciado = true;
    final s = Escopo.of(context);
    final prog = s.progresso;
    // Dentro da partida toca a trilha das fases.
    _audio = s.audio..entrarNaPartida();
    // A preferência salva só liga o Automático para quem tem direito a ele
    // nesta partida; ela mesma fica guardada como está.
    _partida = Partida(
      p,
      marcarAutomatico: prog.marcarAutomatico && _podeAutomatico(prog),
      guiada: partidaGuiada(
        fase: widget.jogo.fase,
        venceuAFase1: prog.fases.containsKey(1),
      ),
    )..addListener(_aoMudar);
    _relogio = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _tutorial());
    Estatisticas.evento('level_start', _dadosDaFase);
  }

  // ---------- estatísticas (docs/estatisticas.md) ----------

  /// Que fase é esta: a do dia não tem número.
  Map<String, Object> get _dadosDaFase => {
    'mode': widget.jogo.ehDiaria ? 'diaria' : 'campanha',
    'level': ?widget.jogo.fase,
  };

  /// A tentativa acabou: [fim] é `venceu`, `recomecou` (sem lupas, do
  /// zero) ou `saiu` (voltou sem terminar).
  void _fimDaFase(String fim) => Estatisticas.evento('level_end', {
    ..._dadosDaFase,
    'success': fim == 'venceu',
    'fim': fim,
    'seconds': _partida.tempo.inSeconds,
    'erros': _partida.erros,
    'dicas': _partida.dicasUsadas,
  });

  /// O vídeo premiado que o jogador pediu, contado ([onde]: `lupa`, `dica`
  /// ou `automatico`). Onde não há vídeos (o site), a recompensa vem
  /// direto e nada é contado.
  Future<bool> _premiado(Servicos s, String onde, {String? premio}) async {
    final ok = await s.anuncios.mostrarPremiado(premio: premio);
    if (s.anuncios.temVideos) {
      Estatisticas.evento('reward_ad', {'onde': onde, 'success': ok});
    }
    return ok;
  }

  @override
  void dispose() {
    if (!_terminou) _fimDaFase('saiu');
    WidgetsBinding.instance.removeObserver(this);
    _relogio?.cancel();
    _partida.removeListener(_aoMudar);
    _partida.dispose();
    _audio.sairDaPartida();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _partida.retomar();
    } else {
      _partida.pausar();
    }
  }

  // ---------- tutoriais ----------

  Future<void> _tutorial() async {
    final prog = Escopo.of(context).progresso;
    // As regras vêm em três cartões: o objetivo e um para cada gesto (com
    // uma casa de exemplo para o jogador testar).
    final cartoes = <(String, String, String, Widget?)>[
      if (!prog.viuTutorial('regras')) ...[
        (
          'regras',
          tr('Cadê as capivaras?'),
          tr(
            'As capivaras se esconderam nos blocos coloridos! Cada cor esconde '
            'uma capivara só, e também tem uma em cada linha e em cada coluna. '
            'Nenhuma encosta na outra, nem na diagonal.\n\nVocê tem 3 lupas: '
            'procurar onde não tem capivara custa uma lupa.',
          ),
          null,
        ),
        (
          'regras',
          tr('1 toque: aqui não tem capi'),
          tr(
            'Toque uma vez numa casa para deixar uma folhinha: é o seu sinal '
            'de que ali não tem capivara. Toque de novo para tirar a '
            'folhinha. Arrastando o dedo, você deixa folhinhas em várias '
            'casas de uma vez.\n\nExperimente na casa acima!',
          ),
          const DemoDoToque(duplo: false),
        ),
        (
          'regras',
          tr('2 toques: achei o capi!'),
          tr(
            'Sabe onde a capivara está? Toque duas vezes rápido na casa e ela '
            'aparece. Cuidado: se não tiver capivara ali, você perde uma '
            'lupa.\n\nExperimente na casa acima!',
          ),
          const DemoDoToque(duplo: true),
        ),
      ],
    ];
    // As regras, da primeira vez: quantos começam e quantos chegam ao fim.
    final regras = cartoes.any((c) => c.$1 == 'regras');
    if (regras) Estatisticas.evento('tutorial_begin');
    for (final (_, titulo, texto, desenho) in cartoes) {
      if (!mounted) return;
      _partida.pausar();
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (c) =>
            _CartaoTutorial(titulo: titulo, texto: texto, desenho: desenho),
      );
      _partida.retomar();
    }
    // Marca depois de todos: quem sai no meio vê os cartões de novo.
    for (final (id, _, _, _) in cartoes) {
      prog.marcarTutorial(id);
    }
    if (regras) Estatisticas.evento('tutorial_complete');
  }

  // ---------- eventos da partida ----------

  void _aoMudar() {
    _somDaMudanca();
    if (_dica != null) setState(() => _dica = null);
    if (_partida.venceu && !_terminou) {
      _terminou = true;
      _relogio?.cancel();
      _vitoria();
    }
    if (_partida.eventoDeErro != _errosVistos) {
      _errosVistos = _partida.eventoDeErro;
      // O balão aparece no tabuleiro; o leitor de tela ouve o aviso.
      SemanticsService.sendAnnouncement(
        View.of(context),
        tr('Não tem capi aqui!'),
        Directionality.of(context),
      );
    }
    if (_partida.travada && !_cartaoSemGotas) {
      _cartaoSemGotas = true;
      _semGotas();
    }
    setState(() {});
  }

  /// Um som curto para o que acabou de mudar no tabuleiro: erro, capivara
  /// colocada ou folhinha (posta ou tirada).
  void _somDaMudanca() {
    final capis = _partida.capivaras;
    final folhinhas = _partida.marcas.where((m) => m == vazia).length;
    if (_partida.venceu) {
      // A última capivara: quem toca é o jingle da vitória.
    } else if (_partida.eventoDeErro != _errosVistos) {
      _audio.tocar(Som.erro);
    } else if (capis > _capisAntes) {
      _audio.tocar(Som.capivara);
    } else if (folhinhas != _folhinhasAntes || capis != _capisAntes) {
      final agora = DateTime.now();
      if (agora.difference(_ultimaFolhinha).inMilliseconds > 70) {
        _audio.tocar(Som.toque);
        _ultimaFolhinha = agora;
      }
    }
    _capisAntes = capis;
    _folhinhasAntes = folhinhas;
  }

  /// Acabaram as lupas: anúncio (ou clube) para continuar, ou recomeçar.
  Future<void> _semGotas() async {
    // Deixa a casa piscar e a lupa apagar antes do cartão.
    await Future<void>.delayed(const Duration(milliseconds: 700));
    while (_partida.travada) {
      if (!mounted) return;
      final s = Escopo.of(context);
      // Clube (ou o site, que não tem anúncios) continua sem anúncio.
      final clube = s.progresso.clube || !s.anuncios.temVideos;
      final escolha = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _CartaoSemGotas(clube: clube),
      );
      if (!mounted) return;
      if (escolha == 'continuar') {
        if (!s.progresso.clube) {
          final ok = await _premiado(s, 'lupa', premio: tr('1 lupa'));
          if (!mounted) return;
          if (!ok) continue;
        }
        _partida.continuar();
      } else if (escolha == 'recomecar') {
        // Do zero (tempo, erros e lupas): conta como outra tentativa.
        _fimDaFase('recomecou');
        _partida.recomecar();
        Estatisticas.evento('level_start', _dadosDaFase);
      }
    }
    _cartaoSemGotas = false;
  }

  Future<void> _vitoria() async {
    final s = Escopo.of(context);
    s.audio.tocar(Som.vitoria);
    final tempo = _partida.tempo;
    final jogo = widget.jogo;
    _fimDaFase('venceu');
    final resultado = jogo.ehDiaria
        ? s.progresso.registrarDiaria(
            jogo.dia!,
            tempo,
            _partida.dicasUsadas,
            erros: _partida.erros,
            hoje: s.hoje,
          )
        : s.progresso.registrarFase(
            jogo.fase!,
            tempo,
            _partida.dicasUsadas,
            erros: _partida.erros,
            desafio: jogo.puzzle.desafio,
          );
    // O tabuleiro faz a festa (ou, sem animações, fica um instante parado,
    // completo) antes da comemoração. Um toque nele pula a espera.
    final espera = Timer(
      MediaQuery.disableAnimationsOf(context)
          ? const Duration(milliseconds: 900)
          : duracaoDaFesta,
      _acabarFesta,
    );
    await _fimDaFesta.future;
    espera.cancel();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, _, _) =>
            TelaVitoria(jogo: jogo, resultado: resultado, tempo: tempo),
        transitionsBuilder: (_, a, _, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }

  void _acabarFesta() {
    if (!_fimDaFesta.isCompleted) _fimDaFesta.complete();
  }

  // ---------- dicas ----------

  Future<void> _pedirDica() async {
    if (_terminou || _partida.travada) return;
    if (_dica != null) {
      setState(() => _dica = null);
      return;
    }
    final s = Escopo.of(context);
    final prog = s.progresso;
    if (!prog.temDica) {
      final ganhou = await _semDicas();
      if (!ganhou || !mounted) return;
    }
    final d = _partida.pedirDica();
    if (d == null) {
      _aviso(tr('Tudo certo por aqui! Continue assim.'));
      return;
    }
    prog.gastarDica();
    s.audio.tocar(Som.dica);
    setState(() => _dica = d);
  }

  /// Sem dicas no estoque: anúncio premiado ou loja. true = ganhou dica.
  Future<bool> _semDicas() async {
    final s = Escopo.of(context);
    final escolha = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: Tema.creme,
        title: Text(tr('Acabaram as dicas'), style: Tema.titulo(24)),
        content: Text(tr('Quer ganhar mais uma dica?'), style: Tema.texto(16)),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BotaoGrande(
                rotulo: s.anuncios.temVideos
                    ? tr('Ver anúncio para ganhar 1 dica')
                    : tr('Ganhar 1 dica'),
                texto: s.anuncios.temVideos
                    ? tr('Ver anúncio: +1 dica')
                    : tr('Ganhar 1 dica'),
                icone: s.anuncios.temVideos
                    ? Icons.ondemand_video_rounded
                    : Icons.lightbulb_rounded,
                cor: Tema.turquesa,
                corBorda: Tema.turquesaEscura,
                altura: 56,
                tamanhoTexto: 19,
                aoTocar: () => Navigator.of(c).pop('anuncio'),
              ),
              const SizedBox(height: 12),
              BotaoGrande(
                rotulo: tr('Ir à loja'),
                texto: tr('Ir à loja'),
                icone: Icons.storefront_rounded,
                altura: 56,
                tamanhoTexto: 19,
                aoTocar: () => Navigator.of(c).pop('loja'),
              ),
              const SizedBox(height: 8),
              Semantics(
                label: tr('Agora não'),
                button: true,
                excludeSemantics: true,
                child: TextButton(
                  onPressed: () => Navigator.of(c).pop(),
                  child: Text(tr('Agora não'), style: Tema.texto(16)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (!mounted) return false;
    if (escolha == 'anuncio') {
      _partida.pausar();
      final ok = await _premiado(s, 'dica');
      _partida.retomar();
      if (ok) s.progresso.ganharDicas(1);
      return ok;
    }
    if (escolha == 'loja') {
      _partida.pausar();
      await Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const TelaLoja()));
      _partida.retomar();
      return false;
    }
    return false;
  }

  // ---------- ajudas (core/ajudas.dart) ----------

  /// Usa uma ajuda. Na primeira vez, e sempre que o estoque acabou, um
  /// cartão explica o que ela faz e como ganhar mais.
  Future<void> _usarAjuda(Ajuda a) async {
    if (_terminou || _partida.travada) return;
    if (a == Ajuda.volta && !_partida.podeVoltarErro) {
      _aviso(tr('Nenhum erro para apagar. Continue assim!'));
      return;
    }
    final s = Escopo.of(context);
    final prog = s.progresso;
    final visto = 'ajuda_${a.name}';
    final tem = prog.clube || prog.ajudas[a]! > 0;
    if (!tem || !prog.viuTutorial(visto)) {
      _partida.pausar();
      final escolha = await showDialog<String>(
        context: context,
        builder: (_) =>
            _CartaoDeAjuda(ajuda: a, tem: tem, videos: s.anuncios.temVideos),
      );
      if (!mounted) return;
      var pode = escolha == 'usar';
      if (escolha == 'anuncio') {
        pode = await _premiado(s, a.name, premio: tr(a.premio));
        if (!mounted) return;
        if (pode) prog.ganharAjuda(a);
      }
      if (escolha == 'loja') {
        await Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => const TelaLoja()));
        if (!mounted) return;
      }
      _partida.retomar();
      if (!pode) return;
      prog.marcarTutorial(visto);
    }
    final usou = switch (a) {
      Ajuda.capi => _partida.acharCapi(),
      Ajuda.folhas => _partida.espalharFolhinhas() > 0,
      Ajuda.volta => _partida.voltarErro(),
    };
    if (!usou) {
      _aviso(tr('Tudo certo por aqui! Continue assim.'));
      return;
    }
    prog.gastarAjuda(a);
    if (a == Ajuda.volta) {
      s.audio.tocar(Som.dica);
      _aviso(tr('Erro apagado: a lupa voltou!'), icone: Icons.search_rounded);
    }
  }

  // ---------- marcar automático ----------

  /// Liga ou desliga o Automático. Desligar é sempre possível; ligar sem
  /// direito abre o cartão do Automático (anúncio ou Clube).
  Future<void> _alternarAutomatico() async {
    final prog = Escopo.of(context).progresso;
    final ligar = !_partida.marcarAutomatico;
    if (ligar && !_podeAutomatico(prog)) {
      if (_terminou || _partida.travada) return;
      final liberou = await _liberarAutomatico();
      if (!liberou || !mounted || _partida.marcarAutomatico) return;
    }
    _partida.marcarAutomatico = ligar;
    prog.definirMarcarAutomatico(ligar);
  }

  /// Cartão do Automático para quem não tem direito: anúncio premiado
  /// (libera nesta partida) ou a loja do Clube. true = pode ligar agora.
  Future<bool> _liberarAutomatico() async {
    final s = Escopo.of(context);
    final escolha = await showDialog<String>(
      context: context,
      builder: (_) => _CartaoAutomatico(videos: s.anuncios.temVideos),
    );
    if (!mounted) return false;
    if (escolha == 'anuncio') {
      // Premiado pedido pelo jogador: a política permite durante a
      // partida. Sem vídeo, o próprio serviço avisa.
      _partida.pausar();
      final ok = await _premiado(
        s,
        'automatico',
        premio: tr('o Automático nesta fase'),
      );
      _partida.retomar();
      if (!mounted || !ok) return false;
      setState(() => _automaticoLiberado = true);
      _aviso(tr('Automático liberado nesta fase!'), icone: Icons.auto_awesome);
      return true;
    }
    if (escolha == 'clube') {
      _partida.pausar();
      await Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const TelaLoja()));
      _partida.retomar();
      return mounted && _podeAutomatico(s.progresso);
    }
    return false;
  }

  void _aviso(String texto, {IconData? icone}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              if (icone != null) ...[
                Icon(icone, color: Tema.ouro, size: 26),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(texto, style: Tema.titulo(18, cor: Colors.white)),
              ),
            ],
          ),
          backgroundColor: Tema.madeiraEscura,
          behavior: SnackBarBehavior.floating,
          // Acima da barra de ajudas, para não tampar os botões.
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  // ---------- tela ----------

  @override
  Widget build(BuildContext context) {
    final s = Escopo.of(context);
    final prog = s.progresso;
    final jogo = widget.jogo;
    final nivel = switch (p.nivel) {
      1 => tr('esconde fácil'),
      2 => tr('bem escondido'),
      _ => tr('escondidíssimo'),
    };
    return Scaffold(
      body: FundoDoJogo(
        animado: false,
        child: SafeArea(
          child: Centralizado(
            maximo: 620,
            child: Column(
              children: [
                // Barra superior: voltar, fase e tempo.
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
                  child: Row(
                    children: [
                      BotaoRedondo(
                        rotulo: tr('Voltar'),
                        icone: Icons.arrow_back_rounded,
                        aoTocar: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  children: [
                                    Text(
                                      jogo.titulo,
                                      style: Tema.titulo(24),
                                      maxLines: 1,
                                    ),
                                    if (p.desafio) ...[
                                      const SizedBox(width: 8),
                                      const SeloDesafio(),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            Text(
                              jogo.ehDiaria
                                  ? '${dataNoIdioma(jogo.dia!)} · $nivel'
                                  : '${p.n}×${p.n} · $nivel',
                              style: Tema.texto(13, cor: Tema.madeira),
                              maxLines: 1,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Semantics(
                            label: tr('Tempo {t}', {
                              't': formatarTempo(_partida.tempo),
                            }),
                            excludeSemantics: true,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Tema.creme,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: Tema.madeiraClara,
                                  width: 2,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.timer_outlined,
                                    size: 18,
                                    color: Tema.madeira,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    formatarTempo(_partida.tempo),
                                    style: Tema.titulo(18),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          // As vidas numa plaquinha, como o tempo: lê como
                          // contador, não como botão de busca.
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Tema.creme.withValues(alpha: .75),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Tema.madeiraClara,
                                width: 1.5,
                              ),
                            ),
                            child: Lupas(
                              qtd: _partida.gotas,
                              total: gotasIniciais,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Tabuleiro: ocupa o espaço que sobrar, sempre quadrado.
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Tabuleiro(
                      partida: _partida,
                      dica: _dica,
                      aoTocarNaFesta: _acabarFesta,
                    ),
                  ),
                ),
                // Área de mensagem com altura fixa (a dica aparece aqui).
                SizedBox(
                  height: 112,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: _dica != null
                          ? _CartaoDica(
                              key: const ValueKey('dica'),
                              dica: _dica!,
                              aoAplicar: () => _partida.aplicarDica(_dica!),
                              aoFechar: () => setState(() => _dica = null),
                            )
                          : Column(
                              key: const ValueKey('situacao'),
                              children: [
                                Expanded(
                                  child: _Situacao(
                                    partida: _partida,
                                    legenda: mostrarLegendaDosToques(
                                      fase: jogo.fase,
                                      concluidas: prog.fases.length,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                _ferramentas(prog),
                              ],
                            ),
                    ),
                  ),
                ),
                // Barra inferior: as quatro ajudas, sempre no mesmo lugar.
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
                  child: ListenableBuilder(
                    listenable: prog,
                    builder: (context, _) => Row(
                      children: [
                        _botaoDeAjuda(
                          prog,
                          Ajuda.capi,
                          Image.asset('assets/capi/filhote.webp', height: 34),
                        ),
                        _BotaoDaBarra(
                          rotulo: prog.clube
                              ? tr('Dica, ilimitadas')
                              : tr('Dica, {n} em estoque', {'n': prog.dicas}),
                          texto: tr('Dica'),
                          icone: const Icon(
                            Icons.lightbulb_rounded,
                            color: Tema.ouro,
                            size: 34,
                          ),
                          selo: _selo(prog.clube, prog.dicas),
                          ligado: _dica != null,
                          aoTocar: _terminou ? null : _pedirDica,
                        ),
                        _botaoDeAjuda(
                          prog,
                          Ajuda.folhas,
                          const SizedBox.square(
                            dimension: 34,
                            child: CustomPaint(
                              painter: FolhinhaPintor(
                                cor: Tema.folha,
                                escala: 1.9,
                              ),
                            ),
                          ),
                        ),
                        _botaoDeAjuda(
                          prog,
                          Ajuda.volta,
                          const Icon(
                            Icons.youtube_searched_for_rounded,
                            color: Tema.turquesa,
                            size: 34,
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

  /// O número no canto do botão: estoque, "+" (acabou: dá para ganhar mais)
  /// ou "∞" (Clube).
  String _selo(bool clube, int estoque) =>
      clube ? '∞' : (estoque > 0 ? '$estoque' : '+');

  Widget _botaoDeAjuda(Progresso prog, Ajuda a, Widget icone) {
    final n = prog.ajudas[a]!;
    final nome = tr(a.nome);
    return _BotaoDaBarra(
      rotulo: prog.clube
          ? tr('{ajuda}, sem limite', {'ajuda': nome})
          : tr('{ajuda}, {n} em estoque', {'ajuda': nome, 'n': n}),
      texto: nome,
      icone: icone,
      selo: _selo(prog.clube, n),
      aoTocar: _terminou ? null : () => _usarAjuda(a),
    );
  }

  /// Os controles que não gastam nada: desfazer, reiniciar e o Automático.
  Widget _ferramentas(Progresso prog) => ListenableBuilder(
    listenable: prog,
    builder: (context, _) => Row(
      children: [
        _BotaoPequeno(
          rotulo: tr('Desfazer'),
          texto: tr('Desfazer'),
          icone: Icons.undo_rounded,
          aoTocar: _partida.podeDesfazer && !_terminou
              ? _partida.desfazer
              : null,
        ),
        _BotaoPequeno(
          rotulo: tr('Reiniciar'),
          texto: tr('Reiniciar'),
          icone: Icons.restart_alt_rounded,
          aoTocar: _terminou || _partida.travada ? null : _confirmarReinicio,
        ),
        _BotaoPequeno(
          rotulo: _partida.marcarAutomatico
              ? tr('Marcar automático ligado')
              : _podeAutomatico(prog)
              ? tr('Marcar automático desligado')
              : tr('Marcar automático, recurso do Clube'),
          texto: tr('Automático'),
          icone: Icons.auto_awesome_rounded,
          ligado: _partida.marcarAutomatico,
          alternavel: true,
          bloqueado: !_partida.marcarAutomatico && !_podeAutomatico(prog),
          aoTocar: _alternarAutomatico,
        ),
      ],
    ),
  );

  Future<void> _confirmarReinicio() async {
    // Tabuleiro já limpo: nada a fazer.
    if (_partida.limpo) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: Tema.creme,
        title: Text(tr('Recomeçar a fase?'), style: Tema.titulo(22)),
        content: Text(
          tr(
            'O tabuleiro fica limpo. O tempo, os erros e as lupas '
            'continuam como estão.',
          ),
          style: Tema.texto(16),
        ),
        actions: [
          Semantics(
            label: tr('Cancelar'),
            button: true,
            excludeSemantics: true,
            child: TextButton(
              onPressed: () => Navigator.of(c).pop(false),
              child: Text(tr('Cancelar'), style: Tema.texto(16)),
            ),
          ),
          Semantics(
            label: tr('Recomeçar'),
            button: true,
            excludeSemantics: true,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Tema.laranja),
              onPressed: () => Navigator.of(c).pop(true),
              child: Text(
                tr('Recomeçar'),
                style: Tema.texto(16, cor: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
    if (ok == true) _partida.reiniciar();
  }
}

/// Botão da barra inferior: desenho grande, legenda e estoque no canto.
class _BotaoDaBarra extends StatelessWidget {
  const _BotaoDaBarra({
    required this.rotulo,
    required this.texto,
    required this.icone,
    required this.aoTocar,
    required this.selo,
    this.ligado = false,
  });

  final String rotulo;
  final String texto;
  final Widget icone;
  final VoidCallback? aoTocar;
  final String selo;
  final bool ligado;

  @override
  Widget build(BuildContext context) {
    final ativo = aoTocar != null;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Semantics(
          label: rotulo,
          button: true,
          enabled: ativo,
          excludeSemantics: true,
          onTap: aoTocar,
          child: GestureDetector(
            onTap: aoTocar,
            child: Opacity(
              opacity: ativo ? 1 : .5,
              child: Container(
                height: 72,
                decoration: BoxDecoration(
                  color: Tema.creme,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: ligado ? Tema.laranja : Colors.white,
                    width: 2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x2E6E4029),
                      offset: Offset(0, 4),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(height: 36, child: Center(child: icone)),
                          const SizedBox(height: 2),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                texto,
                                style: Tema.texto(
                                  13,
                                  cor: Tema.madeiraEscura,
                                  peso: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: -8,
                      right: -4,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 26),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: selo == '+' ? Tema.turquesa : Tema.laranja,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Tema.creme, width: 2),
                        ),
                        child: Text(
                          selo,
                          textAlign: TextAlign.center,
                          style: Tema.titulo(15, cor: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Controle que não gasta nada: ícone e texto numa linha só.
class _BotaoPequeno extends StatelessWidget {
  const _BotaoPequeno({
    required this.rotulo,
    required this.texto,
    required this.icone,
    required this.aoTocar,
    this.ligado = false,
    this.alternavel = false,
    this.bloqueado = false,
  });

  final String rotulo;
  final String texto;
  final IconData icone;
  final VoidCallback? aoTocar;
  final bool ligado;

  /// Botão de liga/desliga (anuncia o estado para a acessibilidade).
  final bool alternavel;

  /// Recurso do Clube ainda não liberado: um cadeado no lugar do ícone.
  final bool bloqueado;

  @override
  Widget build(BuildContext context) {
    final ativo = aoTocar != null;
    final cor = ligado ? Colors.white : Tema.madeiraEscura;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Semantics(
          label: rotulo,
          button: true,
          toggled: alternavel ? ligado : null,
          enabled: ativo,
          excludeSemantics: true,
          onTap: aoTocar,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: aoTocar,
            child: Opacity(
              opacity: ativo ? 1 : .45,
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: ligado
                      ? Tema.turquesa
                      : Tema.creme.withValues(alpha: .7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    children: [
                      Icon(
                        bloqueado ? Icons.lock_rounded : icone,
                        key: bloqueado ? const ValueKey('cadeado') : null,
                        size: 20,
                        color: cor,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        texto,
                        style: Tema.texto(14, cor: cor, peso: FontWeight.w600),
                      ),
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
}

/// Nas primeiras fases, o cartão abaixo do tabuleiro lembra os dois
/// toques no lugar da regra. Na campanha vale até a fase 3; na fase do dia,
/// enquanto o jogador tiver concluído menos de 3 fases.
bool mostrarLegendaDosToques({int? fase, required int concluidas}) =>
    fase != null ? fase <= 3 : concluidas < 3;

/// A primeira vitória é guiada: na fase 1, até vencer uma vez, o tabuleiro
/// aponta a próxima casa certa (de graça e sem contar como dica).
bool partidaGuiada({int? fase, required bool venceuAFase1}) =>
    fase == 1 && !venceuAFase1;

/// A frase da partida guiada: por que a capivara está ali e o que fazer.
String textoDaGuia(Passo passo, {required bool comFolhinha}) {
  if (comFolhinha) return tr('Isso! Agora toque de novo na mesma casa.');
  final args = argsDaDica(passo.args);
  if (args.containsKey('cor')) {
    return tr('Cor {cor}: só sobrou esta casa. Toque 2 vezes nela!', args);
  }
  // O resolvedor diz a unidade no texto; as outras ficam na frase geral.
  if (passo.texto.startsWith('Na linha {n} só sobrou')) {
    return tr('Linha {n}: só sobrou esta casa. Toque 2 vezes nela!', args);
  }
  return tr('Tem capi aqui! Toque 2 vezes na casa que brilha.');
}

/// Situação da partida quando não há dica: a frase da partida guiada, a
/// regra, ou a legenda dos toques nas primeiras fases.
class _Situacao extends StatelessWidget {
  const _Situacao({required this.partida, this.legenda = false});
  final Partida partida;
  final bool legenda;

  @override
  Widget build(BuildContext context) {
    if (partida.guia case final passo?) {
      final casa = passo.colocar.first;
      final texto = textoDaGuia(
        passo,
        comFolhinha: partida.marcas[casa] == vazia,
      );
      return Semantics(
        // Quem usa leitor de tela não vê o brilho: a casa vai no rótulo.
        label: '$texto ${rotuloDaCasa(partida, casa)}',
        liveRegion: true,
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              const IconeDoToque(duplo: true, tamanho: 34),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  texto,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Tema.texto(
                    16,
                    cor: Tema.madeiraEscura,
                    peso: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (legenda && !partida.venceu && !partida.travada) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _LinhaDaLegenda(
              duplo: false,
              texto: tr('1 toque: aqui não tem capi'),
            ),
            const SizedBox(height: 5),
            _LinhaDaLegenda(duplo: true, texto: tr('2 toques: achei o capi!')),
          ],
        ),
      );
    }
    final texto = partida.venceu
        ? tr('Achou todas as capivaras!')
        : partida.travada
        ? tr('Sem lupas: escolha como continuar.')
        : tr('Uma capivara por linha, coluna e cor, sem encostar.');
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          texto,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: Tema.texto(14, cor: Tema.madeiraEscura),
        ),
      ),
    );
  }
}

/// Uma linha da legenda dos toques: ícone do gesto e o que ele faz.
class _LinhaDaLegenda extends StatelessWidget {
  const _LinhaDaLegenda({required this.duplo, required this.texto});
  final bool duplo;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconeDoToque(duplo: duplo, tamanho: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            texto,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Tema.texto(
              14,
              cor: Tema.madeiraEscura,
              peso: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// Os campos da dica no idioma atual: os nomes das cores (`{cor}`,
/// `{cor2}`) também são traduzidos.
Map<String, Object?> argsDaDica(Map<String, Object?> args) => {
  for (final e in args.entries)
    e.key: e.key.startsWith('cor') && e.value is String
        ? tr(e.value! as String)
        : e.value,
};

/// Cartão com a dica: texto, "Aplicar" e "Fechar".
class _CartaoDica extends StatelessWidget {
  const _CartaoDica({
    super.key,
    required this.dica,
    required this.aoAplicar,
    required this.aoFechar,
  });

  final Dica dica;
  final VoidCallback aoAplicar;
  final VoidCallback aoFechar;

  @override
  Widget build(BuildContext context) {
    final texto = tr(dica.texto, argsDaDica(dica.args));
    return Painel(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      child: Row(
        children: [
          Image.asset('assets/capi/aponta_caramelo.webp', width: 54),
          const SizedBox(width: 6),
          Expanded(
            child: Semantics(
              label: tr('Dica: {texto}', {'texto': texto}),
              excludeSemantics: true,
              child: SingleChildScrollView(
                child: Text(texto, style: Tema.texto(14)),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (dica.temAcao)
                BotaoGrande(
                  rotulo: tr('Aplicar'),
                  texto: tr('Aplicar'),
                  altura: 38,
                  tamanhoTexto: 16,
                  aoTocar: aoAplicar,
                ),
              const SizedBox(height: 4),
              BotaoGrande(
                rotulo: tr('Fechar dica'),
                texto: tr('Fechar'),
                altura: 32,
                tamanhoTexto: 15,
                cor: Tema.madeiraClara,
                corBorda: Tema.madeira,
                aoTocar: aoFechar,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Cartão curto que explica um elemento novo. [desenho] toma o lugar da
/// capivara no alto (a casa de exemplo dos gestos).
class _CartaoTutorial extends StatelessWidget {
  const _CartaoTutorial({
    required this.titulo,
    required this.texto,
    this.desenho,
  });
  final String titulo;
  final String texto;
  final Widget? desenho;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Painel(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // O texto rola se a tela for baixa; o botão fica sempre visível.
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      desenho ??
                          Image.asset(
                            'assets/capi/aponta_caramelo.webp',
                            height: 100,
                          ),
                      const SizedBox(height: 8),
                      Text(
                        titulo,
                        textAlign: TextAlign.center,
                        style: Tema.titulo(26, cor: Tema.laranja),
                      ),
                      const SizedBox(height: 10),
                      Text(texto, style: Tema.texto(16)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              BotaoGrande(
                rotulo: tr('Entendi'),
                texto: tr('Entendi!'),
                largura: double.infinity,
                altura: 56,
                aoTocar: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cartão de quando as lupas acabam. Devolve 'continuar' ou 'recomecar'.
class _CartaoSemGotas extends StatelessWidget {
  const _CartaoSemGotas({required this.clube});

  /// Membro do clube continua sem anúncio.
  final bool clube;

  @override
  Widget build(BuildContext context) {
    final rotuloContinuar = clube
        ? tr('Continuar (+1 lupa)')
        : tr('Ver anúncio e continuar (+1 lupa)');
    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Painel(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Image.asset('assets/capi/filhote.webp', height: 96),
                        const SizedBox(height: 6),
                        Semantics(
                          header: true,
                          child: Text(
                            tr('Acabaram as lupas!'),
                            textAlign: TextAlign.center,
                            style: Tema.titulo(28, cor: Tema.laranja),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          tr('As capivaras continuam escondidas.'),
                          textAlign: TextAlign.center,
                          style: Tema.texto(16),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                BotaoGrande(
                  rotulo: rotuloContinuar,
                  texto: clube
                      ? tr('Continuar')
                      : tr('Ver anúncio e continuar'),
                  subtitulo: tr('+1 lupa'),
                  icone: clube
                      ? Icons.search_rounded
                      : Icons.ondemand_video_rounded,
                  cor: Tema.turquesa,
                  corBorda: Tema.turquesaEscura,
                  largura: double.infinity,
                  altura: 66,
                  tamanhoTexto: 20,
                  aoTocar: () => Navigator.of(context).pop('continuar'),
                ),
                const SizedBox(height: 12),
                BotaoGrande(
                  rotulo: tr('Recomeçar a fase'),
                  texto: tr('Recomeçar a fase'),
                  icone: Icons.restart_alt_rounded,
                  largura: double.infinity,
                  altura: 60,
                  tamanhoTexto: 20,
                  aoTocar: () => Navigator.of(context).pop('recomecar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Cartão do Automático para quem não tem direito a ele. Devolve
/// 'anuncio', 'clube' ou null (agora não).
class _CartaoAutomatico extends StatelessWidget {
  const _CartaoAutomatico({required this.videos});

  /// Há anúncios de verdade. Sem eles (site), o botão libera direto.
  final bool videos;

  @override
  Widget build(BuildContext context) {
    final rotuloLiberar = videos
        ? tr('Ver anúncio e liberar o Automático nesta fase')
        : tr('Liberar o Automático nesta fase');
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Painel(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/capi/aponta_caramelo.webp',
                        height: 88,
                      ),
                      const SizedBox(height: 6),
                      Semantics(
                        header: true,
                        child: Text(
                          tr('Marcar automático'),
                          textAlign: TextAlign.center,
                          style: Tema.titulo(26, cor: Tema.laranja),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tr(
                          'Ao pôr uma capivara, as casas que ela descarta '
                          'ganham folhinha.',
                        ),
                        textAlign: TextAlign.center,
                        style: Tema.texto(16),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        videos
                            ? tr(
                                'É do Clube CapiFind. Veja um anúncio para '
                                'usar nesta fase.',
                              )
                            : tr('É do Clube CapiFind.'),
                        textAlign: TextAlign.center,
                        style: Tema.texto(16, cor: Tema.madeiraEscura),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              BotaoGrande(
                rotulo: rotuloLiberar,
                texto: videos ? tr('Ver anúncio') : tr('Liberar nesta fase'),
                icone: videos
                    ? Icons.ondemand_video_rounded
                    : Icons.auto_awesome_rounded,
                cor: Tema.turquesa,
                corBorda: Tema.turquesaEscura,
                largura: double.infinity,
                altura: 56,
                tamanhoTexto: 19,
                aoTocar: () => Navigator.of(context).pop('anuncio'),
              ),
              const SizedBox(height: 12),
              BotaoGrande(
                rotulo: tr('Conhecer o Clube'),
                texto: tr('Conhecer o Clube'),
                icone: Icons.workspace_premium_rounded,
                largura: double.infinity,
                altura: 56,
                tamanhoTexto: 19,
                aoTocar: () => Navigator.of(context).pop('clube'),
              ),
              const SizedBox(height: 8),
              Semantics(
                label: tr('Agora não'),
                button: true,
                excludeSemantics: true,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(tr('Agora não'), style: Tema.texto(16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cartão de uma ajuda: o que ela faz e, sem estoque, como ganhar mais.
/// Devolve 'usar', 'anuncio', 'loja' ou null (agora não).
class _CartaoDeAjuda extends StatelessWidget {
  const _CartaoDeAjuda({
    required this.ajuda,
    required this.tem,
    required this.videos,
  });

  final Ajuda ajuda;

  /// Há estoque (ou é do Clube): é só usar.
  final bool tem;
  final bool videos;

  @override
  Widget build(BuildContext context) {
    final ver = videos ? tr('Ver anúncio e usar') : tr('Ganhar e usar');
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Painel(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/capi/aponta_caramelo.webp',
                        height: 88,
                      ),
                      const SizedBox(height: 6),
                      Semantics(
                        header: true,
                        child: Text(
                          tr(ajuda.nome),
                          textAlign: TextAlign.center,
                          style: Tema.titulo(26, cor: Tema.laranja),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tr(ajuda.explicacao),
                        textAlign: TextAlign.center,
                        style: Tema.texto(16),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (tem)
                BotaoGrande(
                  rotulo: tr('Usar agora'),
                  texto: tr('Usar agora'),
                  largura: double.infinity,
                  altura: 56,
                  aoTocar: () => Navigator.of(context).pop('usar'),
                )
              else ...[
                BotaoGrande(
                  rotulo: ver,
                  texto: ver,
                  icone: videos
                      ? Icons.ondemand_video_rounded
                      : Icons.auto_awesome_rounded,
                  cor: Tema.turquesa,
                  corBorda: Tema.turquesaEscura,
                  largura: double.infinity,
                  altura: 56,
                  tamanhoTexto: 19,
                  aoTocar: () => Navigator.of(context).pop('anuncio'),
                ),
                const SizedBox(height: 12),
                BotaoGrande(
                  rotulo: tr('Ir à loja'),
                  texto: tr('Ir à loja'),
                  subtitulo: tr('Pacote de ajudas'),
                  icone: Icons.storefront_rounded,
                  largura: double.infinity,
                  altura: 62,
                  tamanhoTexto: 19,
                  aoTocar: () => Navigator.of(context).pop('loja'),
                ),
              ],
              const SizedBox(height: 8),
              Semantics(
                label: tr('Agora não'),
                button: true,
                excludeSemantics: true,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(tr('Agora não'), style: Tema.texto(16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
