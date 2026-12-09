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

class TelaInicio extends StatefulWidget {
  const TelaInicio({super.key});

  @override
  State<TelaInicio> createState() => _TelaInicioState();
}

class _TelaInicioState extends State<TelaInicio>
    with SingleTickerProviderStateMixin {
  late final AnimationController _boia = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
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
      body: FundoTermas(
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
                                'CapiTermas',
                                style: Tema.titulo(52, cor: Tema.laranja)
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
                                tr('Uma capivara por banho'),
                                style: Tema.texto(16, cor: Tema.madeira),
                              ),
                              SizedBox(height: c.maxHeight * .03),
                              AnimatedBuilder(
                                animation: _boia,
                                builder: (_, child) => Transform.translate(
                                  offset: Offset(
                                    0,
                                    sin(_boia.value * pi * 2) * 5,
                                  ),
                                  child: child,
                                ),
                                child: Semantics(
                                  label: tr('Capivara relaxando nas termas'),
                                  image: true,
                                  child: Image.asset(
                                    'assets/capi/feliz_caramelo.webp',
                                    height: img,
                                  ),
                                ),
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
                            cor: Tema.agua,
                            corBorda: Tema.aguaEscura,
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
