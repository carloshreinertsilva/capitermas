import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/idioma.dart';
import '../servicos.dart';
import '../ui/desenhos.dart';
import '../ui/tema.dart';
import 'configuracoes.dart';
import 'diaria.dart';
import 'fases.dart';
import 'jogo.dart';
import 'loja.dart';
import 'mais_jogos.dart';

class TelaInicio extends StatefulWidget {
  const TelaInicio({super.key});

  @override
  State<TelaInicio> createState() => _TelaInicioState();
}

class _TelaInicioState extends State<TelaInicio>
    with SingleTickerProviderStateMixin {
  late final AnimationController _boia = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  )..repeat();

  @override
  void dispose() {
    _boia.dispose();
    super.dispose();
  }

  void _ir(Widget tela) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => tela));

  @override
  Widget build(BuildContext context) {
    final s = Escopo.of(context);
    final prog = s.progresso;
    return Scaffold(
      body: FundoDoJogo(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: prog,
            builder: (context, _) {
              final fase = prog.faseAtual;
              final seq = prog.sequencia(s.hoje);
              final feitaHoje = prog.diariaFeita(s.hoje);
              return Centralizado(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                      child: Row(
                        children: [
                          Contador(
                            rotulo: trN(
                              prog.laranjas,
                              '{n} laranja',
                              '{n} laranjas',
                            ),
                            icone: const IconeLaranja(),
                            valor: '${prog.laranjas}',
                          ),
                          const SizedBox(width: 8),
                          Contador(
                            rotulo: prog.clube
                                ? tr('Dicas ilimitadas')
                                : trN(prog.dicas, '{n} dica', '{n} dicas'),
                            icone: const IconeDica(),
                            valor: prog.clube ? '∞' : '${prog.dicas}',
                          ),
                          const Spacer(),
                          // Discreto, ao lado da engrenagem: não disputa
                          // com o Jogar.
                          BotaoRedondo(
                            rotulo: rotuloDoMaisJogos(),
                            icone: iconeDoMaisJogos,
                            aoTocar: () => mostrarMaisJogos(context),
                          ),
                          const SizedBox(width: 8),
                          BotaoRedondo(
                            rotulo: tr('Configurações'),
                            icone: Icons.settings_rounded,
                            aoTocar: () => _ir(const TelaConfiguracoes()),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, c) {
                          final img = min(c.maxHeight * .5, 260.0);
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'CapiFind!',
                                style: Tema.titulo(54, cor: Tema.laranja)
                                    .copyWith(
                                      shadows: const [
                                        Shadow(
                                          color: Tema.madeiraEscura,
                                          offset: Offset(0, 3),
                                        ),
                                      ],
                                    ),
                              ),
                              Text(
                                tr('Encontre o capi'),
                                style: Tema.texto(
                                  18,
                                  cor: Tema.madeira,
                                  peso: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: c.maxHeight * .03),
                              Semantics(
                                label: tr(
                                  'Capivara espiando atrás dos blocos coloridos',
                                ),
                                image: true,
                                child: _CapiEspiando(anim: _boia, altura: img),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      child: Column(
                        children: [
                          BotaoGrande(
                            rotulo: prog.campanhaCompleta
                                ? tr('Jogar · Todas as fases concluídas')
                                : tr('Jogar · Fase {n}', {'n': fase}),
                            texto: prog.campanhaCompleta
                                ? tr('Jogar · Fases')
                                : tr('Jogar · Fase {n}', {'n': fase}),
                            icone: Icons.play_arrow_rounded,
                            altura: 76,
                            tamanhoTexto: 30,
                            largura: double.infinity,
                            aoTocar: () => prog.campanhaCompleta
                                ? _ir(const TelaFases())
                                : abrirFase(context, fase),
                          ),
                          const SizedBox(height: 14),
                          BotaoGrande(
                            rotulo: trN(
                              seq,
                              'Fase do dia, {n} dia seguido',
                              'Fase do dia, {n} dias seguidos',
                            ),
                            texto: tr('Fase do dia'),
                            subtitulo: feitaHoje
                                ? trN(
                                    seq,
                                    'Feita hoje · {n} dia seguido',
                                    'Feita hoje · {n} dias seguidos',
                                  )
                                : (seq > 0
                                      ? trN(
                                          seq,
                                          '{n} dia seguido · não perca!',
                                          '{n} dias seguidos · não perca!',
                                        )
                                      : tr('Uma fase nova todo dia')),
                            icone: Icons.wb_twilight_rounded,
                            cor: Tema.turquesa,
                            corBorda: Tema.turquesaEscura,
                            altura: 70,
                            largura: double.infinity,
                            aoTocar: () => _ir(const TelaDiaria()),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: BotaoGrande(
                                  rotulo: tr('Fases'),
                                  texto: tr('Fases'),
                                  icone: Icons.grid_view_rounded,
                                  cor: Tema.madeira,
                                  corBorda: Tema.madeiraEscura,
                                  altura: 60,
                                  tamanhoTexto: 22,
                                  aoTocar: () => _ir(const TelaFases()),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: BotaoGrande(
                                  rotulo: tr('Loja'),
                                  texto: tr('Loja'),
                                  icone: Icons.storefront_rounded,
                                  cor: Tema.madeira,
                                  corBorda: Tema.madeiraEscura,
                                  altura: 60,
                                  tamanhoTexto: 22,
                                  aoTocar: () => _ir(const TelaLoja()),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Arte da tela inicial: a capivara espia por trás de um pedaço de
/// tabuleiro (blocos coloridos com moldura de madeira), e uma lupa ao lado.
class _CapiEspiando extends StatelessWidget {
  const _CapiEspiando({required this.anim, required this.altura});
  final Animation<double> anim;
  final double altura;

  @override
  Widget build(BuildContext context) {
    final a = altura;
    return SizedBox(
      width: a * 1.25,
      height: a,
      child: AnimatedBuilder(
        animation: anim,
        builder: (_, _) {
          // Sobe para espiar, para um instante, abaixa um pouco e volta.
          final t = anim.value;
          final espia = (sin(t * pi * 2) * .5 + .5);
          final y = a * (.16 - espia * .1);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: a * .2,
                top: y,
                child: Transform.rotate(
                  angle: sin(t * pi * 4) * .03,
                  child: Image.asset(
                    'assets/capi/feliz_caramelo.webp',
                    height: a * .78,
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: a * .42,
                child: const CustomPaint(painter: _MuroDeBlocos()),
              ),
              Positioned(
                right: -a * .02,
                top: a * .14,
                child: Transform.rotate(
                  angle: -.35 + sin(t * pi * 2 + 1) * .08,
                  child: SizedBox.square(
                    dimension: a * .34,
                    child: const CustomPaint(painter: LupaPintor(1)),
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

/// Pedaço de tabuleiro: 2 × 5 blocos em 4 cores, com uma folhinha.
class _MuroDeBlocos extends CustomPainter {
  const _MuroDeBlocos();

  static const _regioes = [
    [0, 0, 1, 2, 2],
    [3, 1, 1, 1, 2],
  ];
  static const _cores = [0, 1, 2, 3];

  @override
  void paint(Canvas canvas, Size s) {
    final moldura = s.height * .08;
    final fora = RRect.fromRectAndRadius(
      Offset.zero & s,
      Radius.circular(moldura * 2.2),
    );
    canvas.drawRRect(
      fora.shift(const Offset(0, 5)),
      Paint()..color = const Color(0x40000000),
    );
    canvas.drawRRect(
      fora,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Tema.madeiraClara, Tema.madeira, Tema.madeiraEscura],
        ).createShader(Offset.zero & s),
    );
    final dentro = Rect.fromLTWH(
      moldura,
      moldura,
      s.width - moldura * 2,
      s.height - moldura * 2,
    );
    final cw = dentro.width / 5, ch = dentro.height / 2;
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(dentro, Radius.circular(moldura * .8)),
    );
    for (var l = 0; l < 2; l++) {
      for (var c = 0; c < 5; c++) {
        final r = Rect.fromLTWH(
          dentro.left + c * cw,
          dentro.top + l * ch,
          cw + .5,
          ch + .5,
        );
        final cor = Tema.piscinas[_cores[_regioes[l][c]]];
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
    final grossa = Paint()
      ..color = Tema.madeiraEscura
      ..strokeWidth = max(3.0, cw * .07)
      ..strokeCap = StrokeCap.round;
    final fina = Paint()
      ..color = Colors.white.withValues(alpha: .55)
      ..strokeWidth = 1;
    for (var l = 0; l < 2; l++) {
      for (var c = 0; c < 5; c++) {
        final x = dentro.left + (c + 1) * cw, y = dentro.top + (l + 1) * ch;
        if (c < 4) {
          canvas.drawLine(
            Offset(x, dentro.top + l * ch),
            Offset(x, dentro.top + (l + 1) * ch),
            _regioes[l][c] == _regioes[l][c + 1] ? fina : grossa,
          );
        }
        if (l < 1) {
          canvas.drawLine(
            Offset(dentro.left + c * cw, y),
            Offset(x, y),
            _regioes[l][c] == _regioes[l + 1][c] ? fina : grossa,
          );
        }
      }
    }
    // Folhinha de "já olhei aqui" num bloco de baixo.
    canvas.save();
    canvas.translate(dentro.left + 3 * cw, dentro.top + ch);
    const FolhinhaPintor().paint(canvas, Size(cw, ch));
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MuroDeBlocos old) => false;
}
