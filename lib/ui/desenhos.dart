import 'dart:math';

import 'package:flutter/material.dart';

import '../core/partida.dart';
import '../core/solver.dart' show capivara;
import '../l10n/idioma.dart';
import 'tema.dart';

/// Pinta uma grade de quadradinhos arredondados, um por casa. Não há
/// borda entre as cores: entre casas da mesma cor o vão ganha um tom claro
/// dela, e o bloco se lê inteiro; entre cores diferentes aparece o fundo.
void pintarBlocos(
  Canvas canvas,
  Size s, {
  required int colunas,
  required List<int> regioes,
}) {
  final w = s.width / colunas, h = s.height / (regioes.length / colunas);
  final vao = w * .07, raio = w * .15;
  Rect casa(int c) => Rect.fromLTWH(
    (c % colunas) * w,
    (c ~/ colunas) * h,
    w,
    h,
  ).deflate(vao / 2);
  Color cor(int c) => Tema.piscinas[regioes[c] % Tema.piscinas.length];

  for (var c = 0; c < regioes.length; c++) {
    final ponte = Paint()..color = Color.lerp(cor(c), Tema.creme, .5)!;
    final r = casa(c);
    if (c % colunas < colunas - 1 && regioes[c] == regioes[c + 1]) {
      canvas.drawRect(
        Rect.fromLTRB(
          r.right - raio,
          r.top + raio * .5,
          r.right + vao + raio,
          r.bottom - raio * .5,
        ),
        ponte,
      );
    }
    if (c + colunas < regioes.length && regioes[c] == regioes[c + colunas]) {
      canvas.drawRect(
        Rect.fromLTRB(
          r.left + raio * .5,
          r.bottom - raio,
          r.right - raio * .5,
          r.bottom + vao + raio,
        ),
        ponte,
      );
    }
  }
  for (var c = 0; c < regioes.length; c++) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(casa(c), Radius.circular(raio)),
      Paint()..color = cor(c),
    );
  }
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

/// Marca de "aqui não tem capivara": uma folhinha pequena e discreta, como
/// quem deixa um sinal de "já olhei aqui". Sem X, para não parecer erro.
///
/// A folha tem um contorno claro e fino, para continuar legível sobre os
/// blocos verdes e verde-água; nas marcas automáticas (mais apagadas) o
/// contorno apaga junto. [escala] aumenta a folha (ícones pequenos).
class FolhinhaPintor extends CustomPainter {
  const FolhinhaPintor({this.cor = const Color(0xA0436E2E), this.escala = 1});
  final Color cor;
  final double escala;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    canvas.save();
    canvas.translate(w / 2, h / 2);
    canvas.rotate(-pi / 5);
    // Folha deitada: ponta à direita, cabinho à esquerda.
    final c = w * .22 * escala, l = w * .1 * escala;
    final folha = Path()
      ..moveTo(-c, 0)
      ..quadraticBezierTo(-c * .2, -l * 2.1, c, 0)
      ..quadraticBezierTo(-c * .2, l * 2.1, -c, 0)
      ..close();
    // Contorno claro por baixo (aparece só para fora da folha).
    final contorno = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..strokeWidth = max(1.6, w * .045 * escala)
      ..color = const Color(0xFFFFFBEF).withValues(alpha: min(1, cor.a * .95));
    canvas.drawPath(folha, contorno);
    canvas.drawLine(Offset(-c, 0), Offset(-c * 1.35, l * .5), contorno);
    canvas.drawPath(folha, Paint()..color = cor);
    // Nervura e cabinho.
    final traco = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(-c * .75, 0),
      Offset(c * .7, 0),
      traco
        ..strokeWidth = max(.8, w * .018 * escala)
        ..color = Colors.white.withValues(alpha: .55 * cor.a),
    );
    canvas.drawLine(
      Offset(-c, 0),
      Offset(-c * 1.35, l * .5),
      traco
        ..strokeWidth = max(1.2, w * .03 * escala)
        ..color = cor,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant FolhinhaPintor old) =>
      old.cor != cor || old.escala != escala;
}

/// Brilho curto de "achei!": raiozinhos que saem da casa e somem.
/// [t] vai de 0 a 1 uma vez só, quando a capivara aparece.
class AcheiPintor extends CustomPainter {
  const AcheiPintor(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size s) {
    if (t <= 0 || t >= 1) return;
    final centro = Offset(s.width / 2, s.height * .52);
    final alfa = (1 - t) * .9;
    final raio0 = s.width * (.34 + t * .16);
    final raio1 = raio0 + s.width * .1 * (1 - t);
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = max(1.4, s.width * .045)
      ..color = Tema.ouro.withValues(alpha: alfa);
    for (var i = 0; i < 8; i++) {
      final a = i * pi / 4 + pi / 8;
      final d = Offset(cos(a), sin(a));
      canvas.drawLine(centro + d * raio0, centro + d * raio1, paint);
    }
  }

  @override
  bool shouldRepaint(covariant AcheiPintor old) => old.t != t;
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

/// Fileira de lupas (as vidas da partida).
class Lupas extends StatelessWidget {
  const Lupas({
    super.key,
    required this.qtd,
    required this.total,
    this.tamanho = 24,
  });

  final int qtd;
  final int total;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: tr('lupas {qtd} de {total}', {'qtd': qtd, 'total': total}),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < total; i++)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: tamanho * .02),
              child: _Lupa(cheia: i < qtd, tamanho: tamanho),
            ),
        ],
      ),
    );
  }
}

/// Uma lupa: ao ser perdida, dá um pulinho, gira e fica apagada.
class _Lupa extends StatelessWidget {
  const _Lupa({required this.cheia, required this.tamanho});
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
        return Transform.rotate(
          angle: (1 - t) * .35,
          child: Transform.scale(
            scale: escala * (.82 + .18 * t),
            child: SizedBox.square(
              dimension: tamanho,
              child: CustomPaint(painter: LupaPintor(t)),
            ),
          ),
        );
      },
    );
  }
}

/// Lupa de madeira e vidro. [cheia] = 1 (vida inteira) a 0 (perdida:
/// só o contorno apagado).
class LupaPintor extends CustomPainter {
  const LupaPintor(this.cheia);
  final double cheia;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final centro = Offset(w * .42, w * .42);
    final r = w * .27;
    final aro = max(1.6, w * .1);
    final apagada = Color.lerp(Tema.madeiraClara, Tema.madeiraEscura, cheia)!;
    // Cabo.
    final dir = Offset(cos(pi / 4), sin(pi / 4));
    final cabo0 = centro + dir * (r + aro * .4);
    final cabo1 = centro + dir * (w * .62);
    canvas.drawLine(
      cabo0,
      cabo1,
      Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = w * .2
        ..color = apagada,
    );
    canvas.drawLine(
      cabo0 + dir * (w * .02),
      cabo1 - dir * (w * .01),
      Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = w * .12
        ..color = Color.lerp(Tema.creme, Tema.laranja, cheia)!,
    );
    // Vidro.
    canvas.drawCircle(
      centro,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.4, -.45),
          colors: [
            Colors.white,
            Color.lerp(Tema.creme, const Color(0xFFCFEAF4), cheia)!,
          ],
        ).createShader(Rect.fromCircle(center: centro, radius: r)),
    );
    if (cheia > 0) {
      // Reflexo.
      canvas.drawArc(
        Rect.fromCircle(center: centro, radius: r * .62),
        pi * 1.05,
        pi * .45,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = max(1.0, w * .055)
          ..color = Colors.white.withValues(alpha: .95 * cheia),
      );
    }
    // Aro.
    canvas.drawCircle(
      centro,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = aro
        ..color = apagada,
    );
  }

  @override
  bool shouldRepaint(covariant LupaPintor old) => old.cheia != cheia;
}

/// Cor das folhinhas que o jogador deixa (as automáticas são mais apagadas).
const corDaFolhinha = Color(0xEB2F5A22);

/// Cor das folhinhas do "marcar automático".
const corDaFolhinhaAutomatica = Color(0x8C2F5A22);

/// Ícone pequeno de um gesto: um bloco com a folhinha (1 toque) ou com a
/// capivara (2 toques) e, no canto, o número de toques.
class IconeDoToque extends StatelessWidget {
  const IconeDoToque({super.key, required this.duplo, this.tamanho = 22});
  final bool duplo;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final t = tamanho;
    final cor = duplo ? Tema.piscinas[2] : Tema.piscinas[3];
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: t,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: cor,
                  borderRadius: BorderRadius.circular(t * .22),
                ),
                child: duplo
                    ? Padding(
                        padding: EdgeInsets.all(t * .08),
                        child: Image.asset('assets/capi/filhote.webp'),
                      )
                    : const CustomPaint(
                        painter: FolhinhaPintor(
                          cor: corDaFolhinha,
                          escala: 1.5,
                        ),
                      ),
              ),
            ),
            Positioned(
              right: -t * .22,
              bottom: -t * .18,
              child: Container(
                width: t * .5,
                height: t * .5,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Tema.laranja,
                  shape: BoxShape.circle,
                  border: Border.all(color: Tema.creme, width: 1.2),
                ),
                child: Text(
                  duplo ? '2' : '1',
                  style: Tema.titulo(t * .34, cor: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Demonstração de um gesto no tutorial: um bloco grande e um dedo que
/// toca sozinho, em ciclo (1 toque deixa a folhinha; 2 toques rápidos
/// mostram a capivara). O jogador também pode tocar no bloco para testar:
/// a partir daí o ciclo para e o bloco responde como no tabuleiro.
class DemoDoToque extends StatefulWidget {
  const DemoDoToque({super.key, required this.duplo, this.lado = 104});
  final bool duplo;
  final double lado;

  @override
  State<DemoDoToque> createState() => _DemoDoToqueState();
}

enum _EstadoDemo { livre, folha, capi }

class _DemoDoToqueState extends State<DemoDoToque>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ciclo = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  /// null enquanto o jogador não tocou (vale o ciclo automático).
  _EstadoDemo? _doJogador;
  DateTime? _folhaEm;
  bool _semAnimacao = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _semAnimacao = MediaQuery.disableAnimationsOf(context);
    if (_semAnimacao) {
      _ciclo.stop();
    } else if (_doJogador == null && !_ciclo.isAnimating) {
      _ciclo.repeat();
    }
  }

  @override
  void dispose() {
    _ciclo.dispose();
    super.dispose();
  }

  // Instantes dos toques do dedo no ciclo (0 a 1).
  List<double> get _toques => widget.duplo ? const [.10, .22] : const [.12];

  _EstadoDemo _doCiclo(double t) {
    if (_semAnimacao) {
      return widget.duplo ? _EstadoDemo.capi : _EstadoDemo.folha;
    }
    if (t >= .86 || t < _toques.first + .02) return _EstadoDemo.livre;
    if (widget.duplo && t >= _toques.last + .02) return _EstadoDemo.capi;
    return _EstadoDemo.folha;
  }

  void _tocar() {
    final agora = DateTime.now();
    final atual = _doJogador ?? _EstadoDemo.livre;
    final folhaEm = _folhaEm;
    _folhaEm = null;
    _ciclo.stop();
    setState(() {
      if (widget.duplo &&
          atual == _EstadoDemo.folha &&
          folhaEm != null &&
          agora.difference(folhaEm) <= janelaDoToqueDuplo) {
        _doJogador = _EstadoDemo.capi;
      } else if (atual == _EstadoDemo.livre) {
        _doJogador = _EstadoDemo.folha;
        _folhaEm = agora;
      } else {
        _doJogador = _EstadoDemo.livre;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final lado = widget.lado;
    final cor = widget.duplo ? Tema.piscinas[2] : Tema.piscinas[3];
    return ExcludeSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tocar,
        child: SizedBox(
          width: lado * 1.5,
          height: lado * 1.18,
          child: AnimatedBuilder(
            animation: _ciclo,
            builder: (context, _) {
              final t = _ciclo.value;
              final estado = _doJogador ?? _doCiclo(t);
              // Força de cada "toque" do dedo (0 a 1), para o anel.
              var aperto = 0.0;
              var anel = 0.0;
              if (_doJogador == null && !_semAnimacao) {
                for (final k in _toques) {
                  final d = t - k;
                  if (d > -.04 && d < .04) {
                    aperto = max(aperto, 1 - d.abs() / .04);
                  }
                  if (d >= 0 && d < .16) anel = max(anel, 1 - d / .16);
                }
              }
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: lado * .25,
                    top: 0,
                    width: lado,
                    height: lado,
                    child: _blocoDaDemo(cor, estado, lado),
                  ),
                  // Selo com o número de toques, como na legenda da partida.
                  Positioned(
                    left: lado * .25 - lado * .12,
                    top: -lado * .1,
                    width: lado * .34,
                    height: lado * .34,
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Tema.laranja,
                        shape: BoxShape.circle,
                        border: Border.all(color: Tema.creme, width: 2.5),
                      ),
                      child: Text(
                        widget.duplo ? '2' : '1',
                        style: Tema.titulo(lado * .22, cor: Colors.white),
                      ),
                    ),
                  ),
                  if (anel > 0)
                    Positioned(
                      left: lado * .75 - lado * .3,
                      top: lado * .5 - lado * .3,
                      width: lado * .6,
                      height: lado * .6,
                      child: Transform.scale(
                        scale: 1.4 - .6 * anel,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Tema.laranja.withValues(alpha: anel),
                              width: 3,
                            ),
                          ),
                        ),
                      ),
                    ),
                  // O dedo, com a ponta no meio do bloco.
                  if (_doJogador == null)
                    Positioned(
                      left: lado * .62,
                      top: lado * .44 + aperto * lado * .05,
                      child: Transform.scale(
                        scale: 1 - aperto * .1,
                        alignment: Alignment.topLeft,
                        child: Icon(
                          Icons.touch_app_rounded,
                          size: lado * .62,
                          color: Tema.tinta,
                          shadows: const [
                            Shadow(color: Tema.creme, blurRadius: 6),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _blocoDaDemo(Color cor, _EstadoDemo estado, double lado) {
    final conteudo = switch (estado) {
      _EstadoDemo.livre => const SizedBox.expand(key: ValueKey('livre')),
      _EstadoDemo.folha => const CustomPaint(
        key: ValueKey('folha'),
        size: Size.infinite,
        painter: FolhinhaPintor(cor: corDaFolhinha, escala: 1.2),
      ),
      _EstadoDemo.capi => Padding(
        key: const ValueKey('capi'),
        padding: EdgeInsets.all(lado * .1),
        child: Image.asset('assets/capi/filhote.webp', fit: BoxFit.contain),
      ),
    };
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(lado * .16),
        color: cor,
      ),
      child: _semAnimacao
          ? conteudo
          : AnimatedSwitcher(
              duration: const Duration(milliseconds: 160),
              transitionBuilder: (child, a) =>
                  ScaleTransition(scale: a, child: child),
              child: conteudo,
            ),
    );
  }
}

/// Selo das fases de desafio: um raio, com ou sem a palavra "Desafio".
class SeloDesafio extends StatelessWidget {
  const SeloDesafio({super.key, this.comTexto = true, this.tamanho = 14});
  final bool comTexto;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: comTexto ? tamanho * .5 : tamanho * .15,
        vertical: tamanho * .15,
      ),
      decoration: BoxDecoration(
        color: Tema.desafio,
        borderRadius: BorderRadius.circular(tamanho),
        border: Border.all(color: Tema.creme, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bolt_rounded, color: Tema.ouro, size: tamanho * 1.15),
          if (comTexto) ...[
            const SizedBox(width: 2),
            Text(
              tr('Desafio'),
              maxLines: 1,
              style: Tema.titulo(tamanho, cor: Colors.white),
            ),
          ],
        ],
      ),
    );
  }
}

/// Uma casinha por cor do tabuleiro: vazia enquanto a capivara daquela cor
/// está escondida, com a capivara quando ela é achada. Mostra de relance
/// que cores ainda faltam.
class CoresAchadas extends StatelessWidget {
  const CoresAchadas({super.key, required this.partida});
  final Partida partida;

  @override
  Widget build(BuildContext context) {
    final p = partida.p;
    final achadas = {
      for (var c = 0; c < p.casas; c++)
        if (partida.marcas[c] == capivara) p.regioes[c],
    };
    return Semantics(
      label: tr('Capivaras {a} de {b}', {'a': achadas.length, 'b': p.n}),
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var r = 0; r < p.n; r++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: SizedBox.square(
                  dimension: 28,
                  child: achadas.contains(r)
                      ? DecoratedBox(
                          decoration: BoxDecoration(
                            color: Tema.piscinas[r % Tema.piscinas.length],
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Image.asset('assets/capi/filhote.webp'),
                        )
                      : CustomPaint(
                          painter: _SilhuetaPintor(
                            Tema.piscinas[r % Tema.piscinas.length],
                          ),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Silhueta de capivara ainda escondida: cabeça larga e duas orelhinhas.
class _SilhuetaPintor extends CustomPainter {
  const _SilhuetaPintor(this.cor);
  final Color cor;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final tinta = Paint()..color = cor;
    canvas.drawCircle(Offset(w * .24, h * .24), w * .13, tinta);
    canvas.drawCircle(Offset(w * .76, h * .24), w * .13, tinta);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * .1, h * .18, w * .9, h * .92),
        Radius.circular(w * .32),
      ),
      tinta,
    );
  }

  @override
  bool shouldRepaint(covariant _SilhuetaPintor old) => old.cor != cor;
}
