import 'package:flutter/material.dart';

import '../l10n/idioma.dart';
import '../servicos.dart';
import '../ui/desenhos.dart';
import '../ui/tema.dart';
import 'jogo.dart';

/// Grade das 60 fases, separadas pelos blocos da campanha.
class TelaFases extends StatelessWidget {
  const TelaFases({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Escopo.of(context);
    final prog = s.progresso;
    final total = s.fases.campanha.length;
    return Scaffold(
      body: FundoDoJogo(
        animado: false,
        child: SafeArea(
          child: Centralizado(
            maximo: 640,
            child: Column(
              children: [
                BarraDeTopo(titulo: tr('Fases')),
                Expanded(
                  child: ListenableBuilder(
                    listenable: prog,
                    builder: (context, _) => CustomScrollView(
                      slivers: [
                        for (final b in blocos)
                          if (b.de <= total) ...[
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  18,
                                  14,
                                  18,
                                  8,
                                ),
                                child: Semantics(
                                  header: true,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tr(b.titulo),
                                        style: Tema.titulo(24),
                                      ),
                                      Text(
                                        tr('{bloco} · fases {de} a {ate}', {
                                          'bloco': tr(b.subtitulo),
                                          'de': b.de,
                                          'ate': b.ate,
                                        }),
                                        style: Tema.texto(
                                          14,
                                          cor: Tema.madeira,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SliverPadding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              sliver: SliverGrid.builder(
                                gridDelegate:
                                    const SliverGridDelegateWithMaxCrossAxisExtent(
                                      maxCrossAxisExtent: 84,
                                      mainAxisSpacing: 12,
                                      crossAxisSpacing: 12,
                                      childAspectRatio: .9,
                                    ),
                                itemCount:
                                    (b.ate > total ? total : b.ate) - b.de + 1,
                                itemBuilder: (context, i) =>
                                    _Ladrilho(fase: b.de + i),
                              ),
                            ),
                          ],
                        const SliverToBoxAdapter(child: SizedBox(height: 24)),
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
}

class _Ladrilho extends StatelessWidget {
  const _Ladrilho({required this.fase});
  final int fase;

  @override
  Widget build(BuildContext context) {
    final prog = Escopo.of(context).progresso;
    final recorde = prog.fases[fase];
    final desafio = Escopo.of(context).fases.campanha[fase - 1].desafio;
    final liberada = prog.liberada(fase);
    final atual = liberada && recorde == null;
    final rotulo = recorde != null
        ? trN(
            recorde.estrelas,
            'Fase {fase}, {n} estrela',
            'Fase {fase}, {n} estrelas',
            {'fase': fase},
          )
        : (liberada
              ? tr('Fase {fase}, liberada', {'fase': fase})
              : tr('Fase {fase}, bloqueada', {'fase': fase}));
    final cor = recorde != null
        ? Tema.creme
        : atual
        ? (desafio ? Tema.desafio : Tema.laranja)
        : const Color(0xFFE3CDB6);
    final corBorda = desafio
        ? Tema.desafioEscuro
        : (atual ? Tema.laranjaEscura : Tema.madeira);
    return Semantics(
      label: desafio ? '$rotulo · ${tr('Desafio')}' : rotulo,
      button: true,
      excludeSemantics: true,
      onTap: () => _tocar(context, liberada),
      child: GestureDetector(
        onTap: () => _tocar(context, liberada),
        child: Container(
          decoration: BoxDecoration(
            color: cor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: corBorda, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: atual || desafio ? corBorda : Tema.madeiraEscura,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!liberada)
                    const Icon(
                      Icons.lock_rounded,
                      color: Tema.madeira,
                      size: 26,
                    )
                  else
                    Text(
                      '$fase',
                      style: Tema.titulo(
                        26,
                        cor: atual ? Colors.white : Tema.tinta,
                      ),
                    ),
                  const SizedBox(height: 2),
                  if (recorde != null)
                    Estrelas(qtd: recorde.estrelas, tamanho: 16)
                  else if (!liberada)
                    Text('$fase', style: Tema.texto(12, cor: Tema.madeira)),
                ],
              ),
              if (desafio)
                const Positioned(
                  top: -8,
                  right: -6,
                  child: SeloDesafio(comTexto: false, tamanho: 18),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _tocar(BuildContext context, bool liberada) {
    if (liberada) {
      abrirFase(context, fase);
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            tr('Conclua a fase {n} para avançar.', {
              'n': Escopo.of(context).progresso.faseAtual,
            }),
            style: Tema.texto(16, cor: Colors.white),
          ),
          backgroundColor: Tema.madeiraEscura,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}
