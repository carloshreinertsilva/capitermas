import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/idioma.dart';
import 'tema.dart';

/// Pedra cinza arredondada, com brilho e sombra.
class PedraPintor extends CustomPainter {
  const PedraPintor();

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final sombra = Paint()..color = Colors.black.withValues(alpha: 0.18);
    canvas.drawOval(Rect.fromLTWH(w * .14, h * .66, w * .74, h * .18), sombra);
    final corpo = Path()
      ..moveTo(w * .18, h * .66)
      ..cubicTo(w * .08, h * .45, w * .22, h * .22, w * .44, h * .2)
      ..cubicTo(w * .62, h * .14, w * .86, h * .3, w * .84, h * .52)
      ..cubicTo(w * .86, h * .7, w * .7, h * .78, w * .5, h * .77)
      ..cubicTo(w * .34, h * .78, w * .22, h * .74, w * .18, h * .66)
      ..close();
    canvas.drawPath(
      corpo,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFB9B4AE), Color(0xFF7F7973)],
        ).createShader(Offset.zero & s),
    );
    canvas.drawPath(
      corpo,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.5, w * .03)
        ..color = const Color(0xFF5E5853),
    );
    canvas.drawOval(
      Rect.fromLTWH(w * .32, h * .27, w * .2, h * .09),
      Paint()..color = Colors.white.withValues(alpha: 0.45),
    );
    // Musgo.
    canvas.drawOval(
      Rect.fromLTWH(w * .56, h * .22, w * .16, h * .08),
      Paint()..color = const Color(0xFF8DB96B),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Laranja com folhinha e o número no meio.
class LaranjaDesenho extends StatelessWidget {
  const LaranjaDesenho({
    super.key,
    required this.numero,
    this.conflito = false,
  });
  final int numero;
  final bool conflito;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, c) {
        final lado = c.biggest.shortestSide;
        return Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size.square(lado),
              painter: const _LaranjaPintor(),
            ),
            Padding(
              padding: EdgeInsets.only(top: lado * .1),
              child: Text(
                '$numero',
                style:
                    Tema.titulo(
                      lado * .42,
                      cor: conflito ? Tema.conflito : Colors.white,
                    ).copyWith(
                      shadows: const [
                        Shadow(
                          color: Tema.laranjaEscura,
                          offset: Offset(0, 1.5),
                        ),
                      ],
                    ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LaranjaPintor extends CustomPainter {
  const _LaranjaPintor();

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final centro = Offset(w * .5, w * .57);
    final r = w * .37;
    canvas.drawCircle(
      centro + Offset(0, w * .04),
      r,
      Paint()..color = Colors.black.withValues(alpha: 0.15),
    );
    canvas.drawCircle(
      centro,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.35, -.4),
          colors: const [Color(0xFFFFB054), Tema.laranja, Tema.laranjaEscura],
          stops: const [0, .6, 1],
        ).createShader(Rect.fromCircle(center: centro, radius: r)),
    );
    // Folhinha.
    final folha = Path()
      ..moveTo(w * .5, w * .25)
      ..quadraticBezierTo(w * .6, w * .08, w * .76, w * .14)
      ..quadraticBezierTo(w * .66, w * .3, w * .5, w * .25)
      ..close();
    canvas.drawPath(folha, Paint()..color = Tema.folha);
    canvas.drawLine(
      Offset(w * .5, w * .25),
      Offset(w * .48, w * .18),
      Paint()
        ..color = Tema.madeiraEscura
        ..strokeWidth = max(1.2, w * .03)
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Marca de "aqui não tem capivara": uma ondinha discreta.
class OndinhaPintor extends CustomPainter {
  const OndinhaPintor({this.cor = const Color(0x99325F7A)});
  final Color cor;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final larg = w * .36;
    final x0 = (w - larg) / 2, y = h / 2;
    final amp = h * .05;
    final path = Path()..moveTo(x0, y);
    for (var i = 1; i <= 24; i++) {
      final t = i / 24;
      path.lineTo(x0 + larg * t, y + sin(t * pi * 2) * amp);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.6, w * .055)
        ..strokeCap = StrokeCap.round
        ..color = cor,
    );
  }

  @override
  bool shouldRepaint(covariant OndinhaPintor old) => old.cor != cor;
}

/// Fiozinhos de vapor subindo de uma casa com capivara.
class VaporPintor extends CustomPainter {
  VaporPintor(this.anim, this.semente) : super(repaint: anim);
  final Animation<double> anim;
  final int semente;

  @override
  void paint(Canvas canvas, Size s) {
    final paint = Paint()
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, s.width * .05);
    for (var i = 0; i < 2; i++) {
      final fase = (anim.value + i * .5 + semente * .137) % 1.0;
      final x = s.width * (.32 + i * .36) + sin(fase * pi * 2) * s.width * .05;
      final y = s.height * (.45 - fase * .45);
      paint.color = Colors.white.withValues(alpha: sin(fase * pi) * .55);
      canvas.drawCircle(Offset(x, y), s.width * (.06 + fase * .06), paint);
    }
  }

  @override
  bool shouldRepaint(covariant VaporPintor old) => false;
}

/// Ícone de laranja (moeda) sem número.
class IconeLaranja extends StatelessWidget {
  const IconeLaranja({super.key});
  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 26,
    height: 26,
    child: CustomPaint(painter: _LaranjaPintor()),
  );
}

/// Ícone de dica: lâmpada amarela.
class IconeDica extends StatelessWidget {
  const IconeDica({super.key});
  @override
  Widget build(BuildContext context) =>
      const Icon(Icons.lightbulb_rounded, color: Tema.ouro, size: 26);
}

/// Fileira de gotas de água quente (as vidas da partida).
class Gotas extends StatelessWidget {
  const Gotas({
    super.key,
    required this.qtd,
    required this.total,
    this.tamanho = 22,
  });

  final int qtd;
  final int total;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: tr('gotas {qtd} de {total}', {'qtd': qtd, 'total': total}),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < total; i++)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: tamanho * .06),
              child: _Gota(cheia: i < qtd, tamanho: tamanho),
            ),
        ],
      ),
    );
  }
}

/// Uma gota: ao esvaziar, encolhe um pouco e a água escorre (animação curta).
class _Gota extends StatelessWidget {
  const _Gota({required this.cheia, required this.tamanho});
  final bool cheia;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: cheia ? 1 : 0),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
      builder: (_, t, _) {
        // Pulo de escala no meio da troca (t entre 0 e 1).
        final escala = 1 - sin(t * pi) * .25;
        return Transform.scale(
          scale: escala,
          child: SizedBox(
            width: tamanho * .78,
            height: tamanho,
            child: CustomPaint(painter: _GotaPintor(t)),
          ),
        );
      },
    );
  }
}

class _GotaPintor extends CustomPainter {
  const _GotaPintor(this.cheia);

  /// 1 = cheia, 0 = vazia.
  final double cheia;

  Path _forma(Size s) {
    final w = s.width, h = s.height;
    return Path()
      ..moveTo(w / 2, 0)
      ..cubicTo(w * .62, h * .22, w, h * .4, w, h * .6)
      ..arcToPoint(Offset(0, h * .6), radius: Radius.circular(w / 2))
      ..cubicTo(0, h * .4, w * .38, h * .22, w / 2, 0)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size s) {
    final forma = _forma(s);
    canvas.drawPath(forma, Paint()..color = const Color(0xFFE9DCCB));
    if (cheia > 0) {
      canvas.save();
      canvas.clipPath(forma);
      final topo = s.height * (1 - cheia);
      final r = Rect.fromLTWH(0, topo, s.width, s.height - topo);
      canvas.drawRect(
        r,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF7FD3D6), Tema.agua],
          ).createShader(Rect.fromLTWH(0, 0, s.width, s.height)),
      );
      // Brilho.
      canvas.drawCircle(
        Offset(s.width * .34, s.height * .6),
        s.width * .1,
        Paint()..color = Colors.white.withValues(alpha: .7 * cheia),
      );
      canvas.restore();
    }
    canvas.drawPath(
      forma,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.5, s.width * .1)
        ..strokeJoin = StrokeJoin.round
        ..color = cheia > .5 ? Tema.aguaEscura : Tema.madeiraClara,
    );
  }

  @override
  bool shouldRepaint(covariant _GotaPintor old) => old.cheia != cheia;
}
