import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../core/partida.dart';
import '../core/puzzle.dart';
import '../core/solver.dart';
import '../l10n/idioma.dart';
import 'desenhos.dart';
import 'festa_do_tabuleiro.dart';
import 'tema.dart';

/// Rótulo de acessibilidade de uma casa: "casa L1 C3 capivara".
String rotuloDaCasa(Partida partida, int c) {
  final p = partida.p;
  final base = 'casa L${p.linha(c) + 1} C${p.coluna(c) + 1}';
  final estado = switch (partida.marcas[c]) {
    capivara => 'capivara',
    vazia => 'vazia',
    _ => 'livre',
  };
  final conflito = partida.conflitos.contains(c) ? ' conflito' : '';
  return '$base $estado$conflito';
}

/// Quanto tempo o balão "Não tem capi aqui!" fica na tela.
const duracaoDoBalao = Duration(milliseconds: 1800);

/// O tabuleiro: blocos coloridos (uma região por cor) e capivaras.
/// Sempre quadrado e do maior tamanho que couber.
class Tabuleiro extends StatefulWidget {
  const Tabuleiro({
    super.key,
    required this.partida,
    this.dica,
    this.aoTocarNaFesta,
  });

  final Partida partida;

  /// Dica em exibição (destaques e prévia do passo).
  final Dica? dica;

  /// Toque durante a festa da vitória: quem tem pressa pula a animação.
  final VoidCallback? aoTocarNaFesta;

  @override
  State<Tabuleiro> createState() => _TabuleiroState();
}

class _TabuleiroState extends State<Tabuleiro> with TickerProviderStateMixin {
  late final AnimationController _pulso = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  )..repeat(reverse: true);

  /// Erro acusado: a casa pisca em vermelho (2 pulsos) e treme.
  late final AnimationController _erro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late int _eventoVisto = widget.partida.eventoDeErro;

  /// Balãozinho "Não tem capi aqui!" perto da casa errada: aparece a cada
  /// erro e some sozinho quando este tempo acaba.
  late final AnimationController _balao = AnimationController(
    vsync: this,
    duration: duracaoDoBalao,
  );

  /// Vitória: a onda que vira os quadradinhos, saindo da última capivara.
  late final AnimationController _festa = AnimationController(
    vsync: this,
    duration: duracaoDaFesta,
  );
  bool _emFesta = false;
  int _ultimaCapi = 0;
  late List<int> _marcasAntes = List.of(widget.partida.marcas);

  @override
  void initState() {
    super.initState();
    widget.partida.addListener(_verErro);
    widget.partida.addListener(_verVitoria);
  }

  @override
  void didUpdateWidget(covariant Tabuleiro old) {
    super.didUpdateWidget(old);
    if (old.partida != widget.partida) {
      old.partida.removeListener(_verErro);
      old.partida.removeListener(_verVitoria);
      widget.partida.addListener(_verErro);
      widget.partida.addListener(_verVitoria);
      _emFesta = false;
      _marcasAntes = List.of(widget.partida.marcas);
      _eventoVisto = widget.partida.eventoDeErro;
    }
  }

  void _verErro() {
    final ev = widget.partida.eventoDeErro;
    if (ev == _eventoVisto) return;
    _eventoVisto = ev;
    _erro.forward(from: 0);
    _balao.forward(from: 0);
  }

  void _verVitoria() {
    if (_emFesta) return;
    final marcas = widget.partida.marcas;
    for (var c = 0; c < marcas.length; c++) {
      if (marcas[c] == capivara && _marcasAntes[c] != capivara) _ultimaCapi = c;
    }
    _marcasAntes = List.of(marcas);
    // Com "reduzir movimento" ligado no aparelho, o tabuleiro fica parado.
    if (!widget.partida.venceu || MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    setState(() => _emFesta = true);
    _festa.forward(from: 0);
  }

  @override
  void dispose() {
    widget.partida.removeListener(_verErro);
    widget.partida.removeListener(_verVitoria);
    _festa.dispose();
    _pulso.dispose();
    _erro.dispose();
    _balao.dispose();
    super.dispose();
  }

  Puzzle get p => widget.partida.p;

  /// A casa que a partida guiada aponta; uma dica aberta fala mais alto.
  int? get _guia => widget.dica == null ? widget.partida.casaDaGuia : null;

  int? _casaEm(Offset pos, double casa) {
    final col = (pos.dx / casa).floor(), lin = (pos.dy / casa).floor();
    if (col < 0 || lin < 0 || col >= p.n || lin >= p.n) return null;
    return lin * p.n + col;
  }

  Offset? _ultimaPos;

  /// Pinta todas as casas no caminho do dedo (o evento pode pular casas).
  void _pintarAte(Offset pos, double casa) {
    final de = _ultimaPos ?? pos;
    final passos = max(1, ((pos - de).distance / (casa / 3)).ceil());
    for (var i = 1; i <= passos; i++) {
      final c = _casaEm(Offset.lerp(de, pos, i / passos)!, casa);
      if (c != null) widget.partida.pintarVazia(c);
    }
    _ultimaPos = pos;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, cons) {
        // Em cima do tabuleiro, a aba com as cores que faltam.
        const aba = 34.0;
        final lado = min(cons.maxWidth, cons.maxHeight - aba);
        final moldura = max(5.0, lado * .018);
        final interior = lado - moldura * 2;
        final casa = interior / p.n;
        const sombra = BoxShadow(
          color: Color(0x2E6E4029),
          offset: Offset(0, 4),
          blurRadius: 12,
        );
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: aba,
                constraints: BoxConstraints(maxWidth: lado - 24),
                padding: const EdgeInsets.fromLTRB(10, 5, 10, 1),
                decoration: const BoxDecoration(
                  color: Tema.creme,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: ListenableBuilder(
                  listenable: widget.partida,
                  builder: (_, _) => CoresAchadas(partida: widget.partida),
                ),
              ),
              Container(
                width: lado,
                height: lado,
                padding: EdgeInsets.all(moldura),
                decoration: BoxDecoration(
                  color: Tema.creme,
                  borderRadius: BorderRadius.circular(moldura * 2.4),
                  boxShadow: const [sombra],
                ),
                child: ClipRRect(
                  // Na festa, os quadradinhos da borda saltam para fora.
                  clipBehavior: _emFesta ? Clip.none : Clip.antiAlias,
                  borderRadius: BorderRadius.circular(moldura * .8),
                  child: _emFesta
                      ? _tabuleiroEmFesta(casa)
                      : ListenableBuilder(
                          listenable: widget.partida,
                          builder: (context, _) => GestureDetector(
                            dragStartBehavior: DragStartBehavior.down,
                            onPanStart: (d) {
                              widget.partida.comecarArrasto();
                              _ultimaPos = d.localPosition;
                              final c = _casaEm(d.localPosition, casa);
                              if (c != null) widget.partida.pintarVazia(c);
                            },
                            onPanUpdate: (d) =>
                                _pintarAte(d.localPosition, casa),
                            onPanEnd: (_) => _ultimaPos = null,
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: CustomPaint(painter: _BlocosPintor(p)),
                                ),
                                for (var c = 0; c < p.casas; c++)
                                  Positioned(
                                    left: p.coluna(c) * casa,
                                    top: p.linha(c) * casa,
                                    width: casa,
                                    height: casa,
                                    child: _casa(c, casa),
                                  ),
                                if (_guia case final g?)
                                  Positioned(
                                    left: p.coluna(g) * casa,
                                    top: p.linha(g) * casa,
                                    width: casa,
                                    height: casa,
                                    child: DestaqueDaGuia(
                                      key: ValueKey('guia$g'),
                                      lado: casa,
                                    ),
                                  ),
                                Positioned.fill(child: _balaoDeErro(casa)),
                              ],
                            ),
                          ),
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _tabuleiroEmFesta(double casa) {
    final partida = widget.partida;
    return FestaDoTabuleiro(
      animacao: _festa,
      puzzle: p,
      origem: _ultimaCapi,
      rotulo: (c) => rotuloDaCasa(partida, c),
      // Um toque a mais logo depois do toque duplo não conta como pressa.
      aoTocar: () {
        if (_festa.value > .2) widget.aoTocarNaFesta?.call();
      },
      frente: (c) => switch (partida.marcas[c]) {
        vazia => CustomPaint(
          painter: FolhinhaPintor(
            cor: partida.automaticas.contains(c)
                ? corDaFolhinhaAutomatica
                : corDaFolhinha,
          ),
        ),
        // Só a última ainda está chegando; as outras já estavam aqui.
        capivara when c == _ultimaCapi => _CapivaraNaCasa(lado: casa),
        capivara => CapivaraParada(lado: casa),
        _ => null,
      },
      verso: (c) =>
          partida.marcas[c] == capivara ? CapivaraParada(lado: casa) : null,
    );
  }

  /// O balão do erro, dentro do tabuleiro e sem pegar toques.
  Widget _balaoDeErro(double casa) {
    // O leitor de tela recebe o aviso pelo anúncio da tela da partida.
    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _balao,
          builder: (context, _) {
            final c = widget.partida.casaDoErro;
            if (c == null || !_balao.isAnimating) {
              return const SizedBox.shrink();
            }
            final celula = Rect.fromLTWH(
              p.coluna(c) * casa,
              p.linha(c) * casa,
              casa,
              casa,
            );
            // Em cima da casa; na primeira linha não cabe, então embaixo.
            final acima = p.linha(c) > 0;
            final t = _balao.value;
            final opacidade = MediaQuery.disableAnimationsOf(context)
                ? 1.0
                : t < .08
                ? t / .08
                : t > .85
                ? (1 - t) / .15
                : 1.0;
            const ponta = Size(14, 8);
            return Opacity(
              opacity: opacidade.clamp(0.0, 1.0),
              child: Stack(
                children: [
                  CustomSingleChildLayout(
                    delegate: _LugarDoBalao(celula, acima: acima),
                    child: const BalaoDeErro(),
                  ),
                  Positioned(
                    left: celula.center.dx - ponta.width / 2,
                    top: acima ? celula.top - ponta.height : celula.bottom,
                    width: ponta.width,
                    height: ponta.height,
                    child: CustomPaint(
                      painter: _PontaDoBalao(paraBaixo: acima),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _casa(int c, double lado) {
    final partida = widget.partida;
    final dica = widget.dica;
    final marca = partida.marcas[c];
    final conflito = partida.conflitos.contains(c);
    final destaque = dica?.destaque.contains(c) ?? false;
    final previaCapi = dica?.colocar.contains(c) ?? false;
    final previaVazia = dica?.eliminar.contains(c) ?? false;
    final errou = partida.casaDoErro == c;

    final camadas = <Widget>[
      if (destaque)
        Positioned.fill(
          child: Container(
            margin: const EdgeInsets.all(1.5),
            decoration: BoxDecoration(
              color: Tema.ouro.withValues(alpha: .35),
              borderRadius: BorderRadius.circular(lado * .18),
              border: Border.all(color: Tema.ouro, width: 2),
            ),
          ),
        ),
      if (marca == vazia)
        Positioned.fill(
          child: _FolhinhaNaCasa(
            key: ValueKey('folha$c'),
            cor: partida.automaticas.contains(c)
                ? corDaFolhinhaAutomatica
                : corDaFolhinha,
          ),
        ),
      if (marca == capivara)
        Positioned.fill(
          child: _CapivaraNaCasa(key: ValueKey('capi$c'), lado: lado),
        ),
      if (previaCapi && marca != capivara)
        Positioned.fill(
          child: Padding(
            padding: EdgeInsets.all(lado * .1),
            child: Opacity(
              opacity: .5,
              child: Image.asset(
                'assets/capi/filhote.webp',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      if (previaVazia && marca != vazia)
        const Positioned.fill(
          child: CustomPaint(painter: FolhinhaPintor(cor: Tema.laranjaEscura)),
        ),
      // Contorno dourado por cima de tudo: é para onde a dica aponta.
      if (destaque)
        Positioned.fill(
          child: IgnorePointer(
            child: Container(
              margin: const EdgeInsets.all(1),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(lado * .18),
                border: Border.all(color: Tema.ouro, width: 3),
              ),
            ),
          ),
        ),
      if (conflito)
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _pulso,
            builder: (_, _) => Container(
              margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(lado * .2),
                color: Tema.conflito.withValues(
                  alpha: .10 + _pulso.value * .12,
                ),
                border: Border.all(
                  color: Tema.conflito.withValues(
                    alpha: .55 + _pulso.value * .45,
                  ),
                  width: 2.5,
                ),
              ),
            ),
          ),
        ),
      if (errou)
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _erro,
              builder: (_, _) {
                // Dois pulsos em 600 ms; some quando a animação acaba.
                final t = _erro.value;
                final forca = _erro.isAnimating ? sin(t * pi * 2).abs() : 0.0;
                if (forca == 0) return const SizedBox.shrink();
                return Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(lado * .2),
                    color: Tema.conflito.withValues(alpha: .55 * forca),
                    border: Border.all(
                      color: Tema.conflito.withValues(alpha: forca),
                      width: 3,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
    ];

    Widget conteudo = Stack(children: camadas);
    if (errou) {
      // Tremor curto, que vai diminuindo.
      conteudo = AnimatedBuilder(
        animation: _erro,
        builder: (_, child) {
          final t = _erro.value;
          final dx = _erro.isAnimating
              ? sin(t * pi * 8) * lado * .06 * (1 - t)
              : 0.0;
          return Transform.translate(offset: Offset(dx, 0), child: child);
        },
        child: conteudo,
      );
    }

    return Semantics(
      container: true,
      label: rotuloDaCasa(partida, c),
      button: true,
      onTap: () => partida.tocar(c),
      onLongPress: () => partida.porCapivara(c),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => partida.tocar(c),
        child: conteudo,
      ),
    );
  }
}

/// Primeira vitória: a próxima casa certa brilha e um dedo toca duas vezes
/// nela. Não pega toques (eles vão para a casa).
class DestaqueDaGuia extends StatefulWidget {
  const DestaqueDaGuia({super.key, required this.lado});
  final double lado;

  @override
  State<DestaqueDaGuia> createState() => _DestaqueDaGuiaState();
}

class _DestaqueDaGuiaState extends State<DestaqueDaGuia>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ciclo = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _ciclo.stop();
    } else if (!_ciclo.isAnimating) {
      _ciclo.repeat();
    }
  }

  @override
  void dispose() {
    _ciclo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lado = widget.lado;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _ciclo,
          builder: (_, _) {
            final t = _ciclo.value;
            final brilho = .5 - .5 * cos(t * pi * 2);
            // Dois toques rápidos e uma pausa.
            var aperto = 0.0;
            for (final k in const [.25, .42]) {
              aperto = max(aperto, 1 - (t - k).abs() / .07);
            }
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Container(
                    margin: const EdgeInsets.all(1),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .12 + .28 * brilho),
                      borderRadius: BorderRadius.circular(lado * .18),
                      border: Border.all(
                        color: Tema.laranja,
                        width: 3 + 2 * brilho,
                      ),
                    ),
                  ),
                ),
                // O dedo, com a ponta perto do meio da casa.
                Positioned(
                  left: lado * .38,
                  top: lado * (.4 + .06 * aperto),
                  child: Transform.scale(
                    scale: 1 - aperto * .16,
                    alignment: Alignment.topLeft,
                    child: Icon(
                      Icons.touch_app_rounded,
                      size: lado * .56,
                      color: Tema.tinta,
                      shadows: const [Shadow(color: Tema.creme, blurRadius: 6)],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A capivara na casa, sem animação.
class CapivaraParada extends StatelessWidget {
  const CapivaraParada({super.key, required this.lado});
  final double lado;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(lado * .1, lado * .07, lado * .1, lado * .03),
    child: Image.asset(
      'assets/capi/filhote.webp',
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
    ),
  );
}

/// Capivara achada: sai de trás do bloco com um quique e um brilho curto
/// de "achei!". A chave por casa faz só a capivara nova animar.
class _CapivaraNaCasa extends StatelessWidget {
  const _CapivaraNaCasa({super.key, required this.lado});
  final double lado;

  @override
  Widget build(BuildContext context) {
    final capi = CapivaraParada(lado: lado);
    if (MediaQuery.disableAnimationsOf(context)) return capi;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 520),
      builder: (_, t, child) {
        // Sobe de baixo (como quem estava escondido) com quique.
        final e = Curves.elasticOut.transform((t / .75).clamp(0.0, 1.0));
        return Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(child: CustomPaint(painter: AcheiPintor(t))),
            Transform.translate(
              offset: Offset(0, (1 - e) * lado * .25),
              child: Transform.scale(scale: .2 + .8 * e, child: child),
            ),
          ],
        );
      },
      child: capi,
    );
  }
}

/// Folhinha (marca de vazia) com entrada curta: cresce com um leve quique e
/// aparece aos poucos. A chave por casa faz só a folhinha nova animar; as
/// que já estavam no tabuleiro não repetem a animação a cada reconstrução.
class _FolhinhaNaCasa extends StatelessWidget {
  const _FolhinhaNaCasa({super.key, required this.cor});
  final Color cor;

  @override
  Widget build(BuildContext context) {
    final folha = CustomPaint(painter: FolhinhaPintor(cor: cor));
    if (MediaQuery.disableAnimationsOf(context)) return folha;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 220),
      builder: (_, t, child) => Opacity(
        opacity: Curves.easeOut.transform(t),
        child: Transform.rotate(
          angle: (1 - t) * -.5,
          child: Transform.scale(
            scale: .5 + .5 * Curves.easeOutBack.transform(t),
            child: child,
          ),
        ),
      ),
      child: folha,
    );
  }
}

/// Blocos: cada casa é um quadradinho arredondado da cor da sua região.
class _BlocosPintor extends CustomPainter {
  _BlocosPintor(this.p);
  final Puzzle p;

  @override
  void paint(Canvas canvas, Size s) =>
      pintarBlocos(canvas, s, colunas: p.n, regioes: p.regioes);

  @override
  bool shouldRepaint(covariant _BlocosPintor old) => old.p != p;
}

/// O balãozinho do erro: "Não tem capi aqui!".
class BalaoDeErro extends StatelessWidget {
  const BalaoDeErro({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 7, 12, 7),
      decoration: BoxDecoration(
        color: Tema.madeiraEscura,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Tema.creme, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x55000000),
            offset: Offset(0, 3),
            blurRadius: 6,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off_rounded, color: Tema.ouro, size: 20),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              tr('Não tem capi aqui!'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Tema.titulo(16, cor: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

/// Põe o balão em cima (ou embaixo) da casa, centrado nela e sem sair do
/// tabuleiro.
class _LugarDoBalao extends SingleChildLayoutDelegate {
  _LugarDoBalao(this.celula, {required this.acima});
  final Rect celula;
  final bool acima;

  static const _margem = 4.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(
        Size(max(0, constraints.maxWidth - _margem * 2), constraints.maxHeight),
      );

  @override
  Offset getPositionForChild(Size size, Size filho) {
    final x = (celula.center.dx - filho.width / 2)
        .clamp(_margem, max(_margem, size.width - filho.width - _margem))
        .toDouble();
    final y = acima ? celula.top - filho.height - 6 : celula.bottom + 6;
    return Offset(
      x,
      y
          .clamp(_margem, max(_margem, size.height - filho.height - _margem))
          .toDouble(),
    );
  }

  @override
  bool shouldRelayout(covariant _LugarDoBalao old) =>
      old.celula != celula || old.acima != acima;
}

/// Pontinha do balão, apontando para a casa.
class _PontaDoBalao extends CustomPainter {
  _PontaDoBalao({required this.paraBaixo});
  final bool paraBaixo;

  @override
  void paint(Canvas canvas, Size s) {
    final path = paraBaixo
        ? (Path()
            ..moveTo(0, 0)
            ..lineTo(s.width, 0)
            ..lineTo(s.width / 2, s.height)
            ..close())
        : (Path()
            ..moveTo(0, s.height)
            ..lineTo(s.width, s.height)
            ..lineTo(s.width / 2, 0)
            ..close());
    canvas.drawPath(path, Paint()..color = Tema.madeiraEscura);
  }

  @override
  bool shouldRepaint(covariant _PontaDoBalao old) => old.paraBaixo != paraBaixo;
}
