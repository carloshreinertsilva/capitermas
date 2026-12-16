import 'dart:math';

import 'package:flutter/material.dart';

import '../core/puzzle.dart';
import 'desenhos.dart';
import 'tema.dart';

/// Quanto dura a festa inteira, da última capivara à tela de vitória.
const duracaoDaFesta = Duration(milliseconds: 1900);

// Os tempos da festa, em milissegundos: a última capivara aparece, a onda
// se espalha a partir dela, cada quadradinho salta e vira, e no fim as
// capivaras pulam juntas.
const _chegada = 320.0, _onda = 480.0, _salto = 620.0, _pulo = 440.0;

/// O tabuleiro comemorando: cada quadradinho salta, vira 180° e cai limpo
/// (sem folhinha), numa onda que sai da casa [origem].
class FestaDoTabuleiro extends StatelessWidget {
  const FestaDoTabuleiro({
    super.key,
    required this.animacao,
    required this.puzzle,
    required this.origem,
    required this.frente,
    required this.verso,
    required this.rotulo,
    this.aoTocar,
  });

  final Animation<double> animacao;
  final Puzzle puzzle;
  final int origem;

  /// O que há em cima do quadradinho antes e depois de virar.
  final Widget? Function(int c) frente, verso;
  final String Function(int c) rotulo;
  final VoidCallback? aoTocar;

  double _distancia(int a, int b) => sqrt(
    pow(puzzle.linha(a) - puzzle.linha(b), 2) +
        pow(puzzle.coluna(a) - puzzle.coluna(b), 2),
  );

  @override
  Widget build(BuildContext context) {
    final maior = [for (var c = 0; c < puzzle.casas; c++) _distancia(origem, c)]
        .reduce(max);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: aoTocar,
      child: LayoutBuilder(
        builder: (context, cons) {
          final casa = cons.maxWidth / puzzle.n;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              // Os tons dos vãos somem enquanto a onda passa.
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: animacao,
                  builder: (_, child) {
                    final ms = animacao.value * duracaoDaFesta.inMilliseconds;
                    final some = ((ms - _chegada + 150) / 150).clamp(0.0, 1.0);
                    final volta = ((ms - _chegada - _onda - _salto) / 150)
                        .clamp(0.0, 1.0);
                    return Opacity(opacity: 1 - some + volta, child: child);
                  },
                  child: CustomPaint(painter: _VaosPintor(puzzle)),
                ),
              ),
              for (var c = 0; c < puzzle.casas; c++)
                Positioned(
                  left: puzzle.coluna(c) * casa,
                  top: puzzle.linha(c) * casa,
                  width: casa,
                  height: casa,
                  child: Semantics(
                    container: true,
                    label: rotulo(c),
                    excludeSemantics: true,
                    child: _Quadradinho(
                      animacao: animacao,
                      inicio: _chegada + _onda * _distancia(origem, c) / maior,
                      lado: casa,
                      cor: Tema
                          .piscinas[puzzle.regioes[c] % Tema.piscinas.length],
                      frente: frente(c),
                      verso: verso(c),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Quadradinho extends StatelessWidget {
  const _Quadradinho({
    required this.animacao,
    required this.inicio,
    required this.lado,
    required this.cor,
    required this.frente,
    required this.verso,
  });

  final Animation<double> animacao;

  /// Quando a onda chega aqui, em milissegundos.
  final double inicio;
  final double lado;
  final Color cor;
  final Widget? frente, verso;

  Widget _bloco(Color cor, {double noAr = 0}) => Container(
    margin: EdgeInsets.all(lado * .035),
    decoration: BoxDecoration(
      color: cor,
      borderRadius: BorderRadius.circular(lado * .15),
      // No ar, um fio claro separa os vizinhos da mesma cor.
      border: noAr > 0
          ? Border.all(
              color: Tema.creme.withValues(alpha: noAr),
              width: lado * .045,
            )
          : null,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final chao = _bloco(Tema.madeira);
    return AnimatedBuilder(
      animation: animacao,
      builder: (context, _) {
        final ms = animacao.value * duracaoDaFesta.inMilliseconds;
        final t = ((ms - inicio) / _salto).clamp(0.0, 1.0);
        // Salta (sobe e cai) nos primeiros 80%; no resto, assenta.
        final voo = (t / .8).clamp(0.0, 1.0);
        final altura = sin(voo * pi);
        final giro = Curves.easeInOut.transform(voo) * pi;
        final assenta = t > .8 && t < 1 ? sin((t - .8) / .2 * pi) * .06 : 0.0;
        final virou = giro > pi / 2;
        // De lado, o quadradinho recebe menos luz.
        final bloco = _bloco(
          Color.lerp(cor, Tema.madeira, sin(giro) * .22)!,
          noAr: altura,
        );

        // O pulinho final das capivaras, todas juntas.
        final k = ((ms - _chegada - _onda - _salto) / _pulo).clamp(0.0, 1.0);
        final pulo = sin(k * pi * 2).abs() * (1 - k * .4) * lado * .16;

        Widget? face = virou ? verso : frente;
        if (virou && face != null) {
          face = Stack(
            clipBehavior: Clip.none,
            fit: StackFit.expand,
            children: [
              CustomPaint(painter: AcheiPintor(k)),
              Transform.translate(offset: Offset(0, -pulo), child: face),
            ],
          );
        }
        return Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            // A sombra que fica no chão enquanto o quadradinho está no ar.
            if (altura > .01) Opacity(opacity: altura * .18, child: chao),
            Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 1 / (lado * 6))
                ..translateByDouble(0, -altura * lado * .42, 0, 1)
                ..scaleByDouble(
                  1 + altura * .14 + assenta,
                  1 + altura * .14 - assenta,
                  1,
                  1,
                )
                // O verso já nasce de cabeça para cima.
                ..rotateX(virou ? giro - pi : giro),
              child: Stack(
                clipBehavior: Clip.none,
                fit: StackFit.expand,
                children: [bloco, ?face],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _VaosPintor extends CustomPainter {
  const _VaosPintor(this.p);
  final Puzzle p;

  @override
  void paint(Canvas canvas, Size s) => pintarBlocos(
    canvas,
    s,
    colunas: p.n,
    regioes: p.regioes,
    quadradinhos: false,
  );

  @override
  bool shouldRepaint(covariant _VaosPintor old) => old.p != p;
}
