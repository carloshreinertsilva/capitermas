import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../core/partida.dart';
import '../core/puzzle.dart';
import '../core/solver.dart';
import '../l10n/idioma.dart';
import 'desenhos.dart';
import 'tema.dart';

/// Rótulo de acessibilidade de uma casa: "casa L1 C3 capivara".
String rotuloDaCasa(Partida partida, int c) {
  final p = partida.p;
  final base = 'casa L${p.linha(c) + 1} C${p.coluna(c) + 1}';
  final String estado;
  if (p.pedras.contains(c)) {
    estado = 'pedra';
  } else if (p.laranjas.containsKey(c)) {
    estado = 'laranja ${p.laranjas[c]}';
  } else {
    estado = switch (partida.marcas[c]) {
      capivara => 'capivara',
      vazia => 'vazia',
      _ => 'livre',
    };
  }
  final conflito = partida.conflitos.contains(c) ? ' conflito' : '';
  return '$base $estado$conflito';
}

/// Quanto tempo o balão "Não tem capi aqui!" fica na tela.
const duracaoDoBalao = Duration(milliseconds: 1800);

/// O tabuleiro: blocos coloridos (uma região por cor), capivaras, pedras e
/// laranjas.
/// Sempre quadrado e do maior tamanho que couber.
class Tabuleiro extends StatefulWidget {
  const Tabuleiro({super.key, required this.partida, this.dica});

  final Partida partida;

  /// Dica em exibição (destaques e prévia do passo).
  final Dica? dica;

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

  @override
  void initState() {
    super.initState();
    widget.partida.addListener(_verErro);
  }

  @override
  void didUpdateWidget(covariant Tabuleiro old) {
    super.didUpdateWidget(old);
    if (old.partida != widget.partida) {
      old.partida.removeListener(_verErro);
      widget.partida.addListener(_verErro);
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

  @override
  void dispose() {
    widget.partida.removeListener(_verErro);
    _pulso.dispose();
    _erro.dispose();
    _balao.dispose();
    super.dispose();
  }

  Puzzle get p => widget.partida.p;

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
        final lado = min(cons.maxWidth, cons.maxHeight);
        final moldura = max(6.0, lado * .028);
        final interior = lado - moldura * 2;
        final casa = interior / p.n;
        return Center(
          child: Container(
            width: lado,
            height: lado,
            padding: EdgeInsets.all(moldura),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(moldura * 2.2),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Tema.madeiraClara, Tema.madeira, Tema.madeiraEscura],
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x55000000),
                  offset: Offset(0, 6),
                  blurRadius: 10,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(moldura * .8),
              child: ListenableBuilder(
                listenable: widget.partida,
                builder: (context, _) => GestureDetector(
                  dragStartBehavior: DragStartBehavior.down,
                  onPanStart: (d) {
                    widget.partida.comecarArrasto();
                    _ultimaPos = d.localPosition;
                    final c = _casaEm(d.localPosition, casa);
                    if (c != null) widget.partida.pintarVazia(c);
                  },
                  onPanUpdate: (d) => _pintarAte(d.localPosition, casa),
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
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(painter: _BordasPintor(p)),
                        ),
                      ),
                      Positioned.fill(child: _balaoDeErro(casa)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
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
    final bloqueada = p.bloqueada(c);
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
      if (p.pedras.contains(c))
        const Positioned.fill(child: CustomPaint(painter: PedraPintor())),
      if (p.laranjas.containsKey(c))
        Positioned.fill(
          child: Padding(
            padding: EdgeInsets.all(lado * .04),
            child: LaranjaDesenho(numero: p.laranjas[c]!, conflito: conflito),
          ),
        ),
      if (!bloqueada && marca == vazia)
        Positioned.fill(
          child: _FolhinhaNaCasa(
            key: ValueKey('folha$c'),
            cor: partida.automaticas.contains(c)
                ? corDaFolhinhaAutomatica
                : corDaFolhinha,
          ),
        ),
      if (!bloqueada && marca == capivara)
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
      button: !bloqueada,
      onTap: bloqueada ? null : () => partida.tocar(c),
      onLongPress: bloqueada ? null : () => partida.porCapivara(c),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: bloqueada ? null : () => partida.tocar(c),
        child: conteudo,
      ),
    );
  }
}

/// Capivara achada: sai de trás do bloco com um quique e um brilho curto
/// de "achei!". A chave por casa faz só a capivara nova animar.
class _CapivaraNaCasa extends StatelessWidget {
  const _CapivaraNaCasa({super.key, required this.lado});
  final double lado;

  @override
  Widget build(BuildContext context) {
    final capi = Padding(
      padding: EdgeInsets.fromLTRB(
        lado * .1,
        lado * .07,
        lado * .1,
        lado * .03,
      ),
      child: Image.asset(
        'assets/capi/filhote.webp',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
      ),
    );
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

/// Blocos: cada casa pintada com a cor da sua região, num degradê suave.
class _BlocosPintor extends CustomPainter {
  _BlocosPintor(this.p);
  final Puzzle p;

  @override
  void paint(Canvas canvas, Size s) {
    final casa = s.width / p.n;
    for (var c = 0; c < p.casas; c++) {
      final r = Rect.fromLTWH(
        p.coluna(c) * casa,
        p.linha(c) * casa,
        casa + .5,
        casa + .5,
      );
      final cor = Tema.piscinas[p.regioes[c] % Tema.piscinas.length];
      canvas.drawRect(
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(cor, Colors.white, .18)!, cor],
          ).createShader(r),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BlocosPintor old) => old.p != p;
}

/// Linhas finas dentro da mesma cor e bordas grossas entre cores.
class _BordasPintor extends CustomPainter {
  _BordasPintor(this.p);
  final Puzzle p;

  @override
  void paint(Canvas canvas, Size s) {
    final n = p.n;
    final casa = s.width / n;
    final fina = Paint()
      ..color = Colors.white.withValues(alpha: .55)
      ..strokeWidth = 1;
    final grossa = Paint()
      ..color = Tema.madeiraEscura
      ..strokeWidth = max(3.0, casa * .075)
      ..strokeCap = StrokeCap.round;
    final finas = <List<Offset>>[], grossas = <List<Offset>>[];
    for (var r = 0; r < n; r++) {
      for (var k = 0; k < n; k++) {
        final c = r * n + k;
        if (k < n - 1) {
          final seg = [
            Offset((k + 1) * casa, r * casa),
            Offset((k + 1) * casa, (r + 1) * casa),
          ];
          (p.regioes[c] == p.regioes[c + 1] ? finas : grossas).add(seg);
        }
        if (r < n - 1) {
          final seg = [
            Offset(k * casa, (r + 1) * casa),
            Offset((k + 1) * casa, (r + 1) * casa),
          ];
          (p.regioes[c] == p.regioes[c + n] ? finas : grossas).add(seg);
        }
      }
    }
    for (final s in finas) {
      canvas.drawLine(s[0], s[1], fina);
    }
    for (final s in grossas) {
      canvas.drawLine(s[0], s[1], grossa);
    }
  }

  @override
  bool shouldRepaint(covariant _BordasPintor old) => old.p != p;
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
