import 'package:flutter/material.dart';

import '../core/album.dart';
import '../l10n/idioma.dart';
import '../servicos.dart';
import '../ui/tema.dart';

/// Uma capi do álbum: colorida, ou só a silhueta se ainda não foi achada.
class ImagemDaCapi extends StatelessWidget {
  const ImagemDaCapi(this.capi, {super.key, required this.achada});
  final CapiDoAlbum capi;
  final bool achada;

  @override
  Widget build(BuildContext context) {
    final img = Image.asset(capi.imagem, fit: BoxFit.contain);
    if (achada) return img;
    return ColorFiltered(
      colorFilter: const ColorFilter.mode(Color(0xFFC9A98C), BlendMode.srcIn),
      child: img,
    );
  }
}

Future<void> abrirAlbum(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const TelaAlbum()));

class TelaAlbum extends StatelessWidget {
  const TelaAlbum({super.key});

  @override
  Widget build(BuildContext context) {
    final prog = Escopo.of(context).progresso;
    return Scaffold(
      body: FundoDoJogo(
        animado: false,
        child: SafeArea(
          child: Centralizado(
            maximo: 640,
            child: ListenableBuilder(
              listenable: prog,
              builder: (context, _) {
                final achadas = prog.capisAchadas;
                return Column(
                  children: [
                    BarraDeTopo(titulo: tr('Álbum de capis')),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            achadas == album.length
                                ? tr('Álbum completo!')
                                : tr('{n} de {total} achadas', {
                                    'n': achadas,
                                    'total': album.length,
                                  }),
                            style: Tema.titulo(22),
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: ExcludeSemantics(
                              child: LinearProgressIndicator(
                                value: achadas / album.length,
                                minHeight: 12,
                                color: Tema.laranja,
                                backgroundColor: Tema.creme,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            tr('Cada Desafio vencido revela uma capi.'),
                            style: Tema.texto(15, cor: Tema.madeira),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 150,
                              mainAxisExtent: 160,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                            ),
                        itemCount: album.length,
                        itemBuilder: (_, i) => _Figurinha(
                          capi: album[i],
                          achada: prog.achouCapi(album[i]),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Figurinha extends StatelessWidget {
  const _Figurinha({required this.capi, required this.achada});
  final CapiDoAlbum capi;
  final bool achada;

  @override
  Widget build(BuildContext context) {
    final fase = tr('Fase {n}', {'n': capi.fase});
    void tocar() => achada ? mostrarCapi(context, capi) : _falta(context);
    return Semantics(
      label: achada
          ? tr(capi.nome)
          : tr('Capi ainda escondida, {fase}', {'fase': fase}),
      button: true,
      excludeSemantics: true,
      onTap: tocar,
      child: GestureDetector(
        onTap: tocar,
        child: Container(
          padding: const EdgeInsets.fromLTRB(6, 8, 6, 6),
          decoration: BoxDecoration(
            color: achada ? Tema.creme : const Color(0xFFF1DDC8),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: achada ? Tema.laranja : Tema.madeiraClara,
              width: 2.5,
            ),
            boxShadow: [
              if (achada)
                const BoxShadow(
                  color: Tema.laranjaEscura,
                  offset: Offset(0, 3),
                ),
            ],
          ),
          child: Column(
            children: [
              Expanded(child: ImagemDaCapi(capi, achada: achada)),
              const SizedBox(height: 4),
              SizedBox(
                height: 36,
                child: Center(
                  child: achada
                      ? Text(
                          tr(capi.nome),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: Tema.titulo(15).copyWith(height: 1.1),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.lock_rounded,
                              size: 15,
                              color: Tema.madeira,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                fase,
                                maxLines: 1,
                                style: Tema.texto(14, cor: Tema.madeira),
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
    );
  }

  void _falta(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            tr('Vença o Desafio da fase {n} para achar esta capi.', {
              'n': capi.fase,
            }),
            style: Tema.texto(16, cor: Colors.white),
          ),
          backgroundColor: Tema.madeiraEscura,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

/// A figurinha aberta: a capi grande, o nome e onde ela se escondia.
Future<void> mostrarCapi(
  BuildContext context,
  CapiDoAlbum capi,
) => showDialog<void>(
  context: context,
  builder: (context) => Dialog(
    backgroundColor: Colors.transparent,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Painel(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 220, child: ImagemDaCapi(capi, achada: true)),
              const SizedBox(height: 12),
              Text(
                tr(capi.nome),
                textAlign: TextAlign.center,
                style: Tema.titulo(28, cor: Tema.laranjaEscura),
              ),
              const SizedBox(height: 10),
              Text(tr('Esconderijo'), style: Tema.texto(14, cor: Tema.madeira)),
              Text(
                tr(capi.esconderijo),
                textAlign: TextAlign.center,
                style: Tema.texto(18),
              ),
              const SizedBox(height: 16),
              BotaoGrande(
                rotulo: tr('Fechar'),
                texto: tr('Fechar'),
                altura: 54,
                largura: double.infinity,
                aoTocar: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    ),
  ),
);
