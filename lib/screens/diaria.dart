import 'package:flutter/material.dart';

import '../core/calendario.dart';
import '../l10n/idioma.dart';
import '../servicos.dart';
import '../ui/tema.dart';
import 'jogo.dart';
import 'loja.dart';

/// Fase do dia: a de hoje e os últimos 7 dias (estes, só para o clube).
class TelaDiaria extends StatelessWidget {
  const TelaDiaria({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Escopo.of(context);
    final prog = s.progresso;
    final hoje = s.hoje;
    return Scaffold(
      body: FundoDoJogo(
        child: SafeArea(
          child: Centralizado(
            child: Column(
              children: [
                BarraDeTopo(titulo: tr('Fase do dia')),
                Expanded(
                  child: ListenableBuilder(
                    listenable: prog,
                    builder: (context, _) {
                      final seq = prog.sequencia(hoje);
                      final feita = prog.diarias[chaveDoDia(hoje)];
                      final p = s.fases.diariaDe(hoje);
                      return ListView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        children: [
                          Painel(
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Image.asset(
                                      'assets/capi/feliz_caramelo.webp',
                                      height: 90,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            tr('Hoje, {dia}', {
                                              'dia': diaDaSemana(hoje.weekday),
                                            }),
                                            style: Tema.titulo(24),
                                          ),
                                          Text(
                                            tr('{data} · grade {n}×{n}', {
                                              'data': dataNoIdioma(hoje),
                                              'n': p.n,
                                            }),
                                            style: Tema.texto(
                                              15,
                                              cor: Tema.madeira,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Semantics(
                                            label: trN(
                                              seq,
                                              '{n} dia seguido',
                                              '{n} dias seguidos',
                                            ),
                                            excludeSemantics: true,
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons
                                                      .local_fire_department_rounded,
                                                  color: Tema.laranja,
                                                ),
                                                const SizedBox(width: 4),
                                                Flexible(
                                                  child: Text(
                                                    trN(
                                                      seq,
                                                      '{n} dia seguido',
                                                      '{n} dias seguidos',
                                                    ),
                                                    style: Tema.titulo(18),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                if (feita != null) ...[
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Estrelas(
                                        qtd: feita.estrelas,
                                        tamanho: 26,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        tr('Feita em {tempo}', {
                                          'tempo': formatarTempo(
                                            Duration(
                                              milliseconds: feita.tempoMs,
                                            ),
                                          ),
                                        }),
                                        style: Tema.texto(16),
                                      ),
                                    ],
                                  ),
                                ],
                                const SizedBox(height: 14),
                                BotaoGrande(
                                  rotulo: feita == null
                                      ? tr('Jogar a fase de hoje')
                                      : tr('Jogar de novo a fase de hoje'),
                                  texto: feita == null
                                      ? tr('Jogar a de hoje')
                                      : tr('Jogar de novo'),
                                  icone: Icons.play_arrow_rounded,
                                  largura: double.infinity,
                                  altura: 66,
                                  aoTocar: () => abrirDiaria(context, hoje),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 22),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  tr('Últimos 7 dias'),
                                  style: Tema.titulo(22),
                                ),
                              ),
                              if (!prog.clube)
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.workspace_premium_rounded,
                                      color: Tema.turquesa,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      tr('Clube'),
                                      style: Tema.texto(14, cor: Tema.turquesa),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          for (var i = 1; i <= 7; i++)
                            _DiaAnterior(
                              dia: hoje.subtract(Duration(days: i)),
                              nomeDia: diaDaSemana(
                                hoje.subtract(Duration(days: i)).weekday,
                              ),
                            ),
                        ],
                      );
                    },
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

class _DiaAnterior extends StatelessWidget {
  const _DiaAnterior({required this.dia, required this.nomeDia});
  final DateTime dia;
  final String nomeDia;

  @override
  Widget build(BuildContext context) {
    final prog = Escopo.of(context).progresso;
    final feita = prog.diarias[chaveDoDia(dia)];
    final liberado = prog.clube;
    final rotulo = [
      tr('Fase do dia {data}', {'data': dataNoIdioma(dia)}),
      if (feita != null) trN(feita.estrelas, '{n} estrela', '{n} estrelas'),
      if (!liberado) tr('só para o Clube CapiFind'),
    ].join(', ');
    void tocar() {
      if (liberado) {
        abrirDiaria(context, dia);
      } else {
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => const TelaLoja()));
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        label: rotulo,
        button: true,
        excludeSemantics: true,
        onTap: tocar,
        child: GestureDetector(
          onTap: tocar,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Tema.creme.withValues(alpha: liberado ? 1 : .75),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Tema.madeiraClara, width: 2),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${nomeDia[0].toUpperCase()}${nomeDia.substring(1)}',
                        style: Tema.titulo(18),
                      ),
                      Text(
                        dataNoIdioma(dia),
                        style: Tema.texto(14, cor: Tema.madeira),
                      ),
                    ],
                  ),
                ),
                if (feita != null)
                  Estrelas(qtd: feita.estrelas, tamanho: 20)
                else if (!liberado)
                  const SizedBox.shrink(),
                const SizedBox(width: 10),
                Icon(
                  liberado
                      ? Icons.play_circle_fill_rounded
                      : Icons.lock_rounded,
                  color: liberado ? Tema.laranja : Tema.madeira,
                  size: 32,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
