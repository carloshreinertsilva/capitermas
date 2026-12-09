import 'package:flutter/material.dart';

import '../l10n/idioma.dart';
import '../servicos.dart';
import '../services/loja.dart';
import '../services/links.dart';
import '../ui/desenhos.dart';
import '../ui/tema.dart';

/// Restaura as compras e avisa o jogador (usado na loja e nas configurações).
Future<void> restaurarCompras(BuildContext context) async {
  final s = Escopo.of(context);
  final qtd = await s.loja.restaurarCompras();
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        qtd == 0
            ? tr('Nenhuma compra para restaurar.')
            : tr('Compras restauradas: {n}.', {'n': qtd}),
        style: Tema.texto(16, cor: Colors.white),
      ),
      backgroundColor: Tema.madeiraEscura,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

class TelaLoja extends StatelessWidget {
  const TelaLoja({super.key});

  Future<void> _comprar(BuildContext context, Produto p) async {
    final ok = await Escopo.of(context).loja.comprar(p.id);
    if (!ok || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tr('Pronto: {produto}!', {'produto': p.nomeLocal}),
          style: Tema.texto(16, cor: Colors.white),
        ),
        backgroundColor: Tema.turquesaEscura,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Escopo.of(context);
    final prog = s.progresso;
    final produtos = s.loja.produtos;
    final assinaturas = produtos
        .where((p) => p.tipo == TipoDeProduto.assinatura)
        .toList();
    final unicos = produtos.where((p) => p.tipo == TipoDeProduto.unico);
    final dicas = produtos.where((p) => p.tipo == TipoDeProduto.consumivel);

    return Scaffold(
      body: FundoDoJogo(
        animado: false,
        child: SafeArea(
          child: Centralizado(
            child: Column(
              children: [
                BarraDeTopo(
                  titulo: tr('Loja'),
                  direita: ListenableBuilder(
                    listenable: prog,
                    builder: (_, _) => Contador(
                      rotulo: prog.clube
                          ? tr('Dicas ilimitadas')
                          : trN(prog.dicas, '{n} dica', '{n} dicas'),
                      icone: const IconeDica(),
                      valor: prog.clube ? '∞' : '${prog.dicas}',
                    ),
                  ),
                ),
                Expanded(
                  child: ListenableBuilder(
                    listenable: prog,
                    builder: (context, _) => ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                      children: [
                        // Clube CapiFind.
                        Painel(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Image.asset(
                                    'assets/capi/feliz_caramelo.webp',
                                    height: 72,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          tr('Clube CapiFind'),
                                          style: Tema.titulo(
                                            24,
                                            cor: Tema.turquesaEscura,
                                          ),
                                        ),
                                        Text(
                                          tr(
                                            'Sem anúncios · dicas ilimitadas · '
                                            'todas as fases do dia anteriores',
                                          ),
                                          style: Tema.texto(14),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (prog.clube)
                                Semantics(
                                  label: tr('Você já é do Clube CapiFind'),
                                  excludeSemantics: true,
                                  child: Text(
                                    tr('Você já é do clube. Boa procura!'),
                                    textAlign: TextAlign.center,
                                    style: Tema.titulo(18, cor: Tema.turquesa),
                                  ),
                                )
                              else
                                for (final p in assinaturas) ...[
                                  BotaoGrande(
                                    rotulo: tr('Assinar {produto}, {preco}', {
                                      'produto': p.nomeLocal,
                                      'preco': p.precoComPeriodo,
                                    }),
                                    texto: p.precoComPeriodo,
                                    subtitulo: p.periodo == 'ano'
                                        ? tr('Plano anual')
                                        : tr('Plano mensal'),
                                    cor: Tema.turquesa,
                                    corBorda: Tema.turquesaEscura,
                                    altura: 66,
                                    tamanhoTexto: 22,
                                    largura: double.infinity,
                                    aoTocar: () => _comprar(context, p),
                                  ),
                                  const SizedBox(height: 10),
                                ],
                              Text(
                                tr(
                                  'Renova automaticamente. Cancele quando quiser.',
                                ),
                                textAlign: TextAlign.center,
                                style: Tema.texto(13, cor: Tema.madeira),
                              ),
                              const SizedBox(height: 4),
                              Wrap(
                                alignment: WrapAlignment.center,
                                children: [
                                  LinkDeTexto(
                                    texto: tr('Termos de Uso'),
                                    aoTocar: () =>
                                        abrirLink(context, Links.termos),
                                  ),
                                  Text(' · ', style: Tema.texto(13)),
                                  LinkDeTexto(
                                    texto: tr('Política de Privacidade'),
                                    aoTocar: () =>
                                        abrirLink(context, Links.privacidade),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        for (final p in unicos)
                          _ItemDaLoja(
                            produto: p,
                            comprado: prog.semAnuncios,
                            icone: Icons.block_rounded,
                            aoComprar: () => _comprar(context, p),
                          ),
                        const SizedBox(height: 8),
                        Text(tr('Dicas'), style: Tema.titulo(22)),
                        const SizedBox(height: 8),
                        for (final p in dicas)
                          _ItemDaLoja(
                            produto: p,
                            comprado: false,
                            icone: Icons.lightbulb_rounded,
                            aoComprar: () => _comprar(context, p),
                          ),
                        const SizedBox(height: 16),
                        BotaoGrande(
                          rotulo: tr('Restaurar compras'),
                          texto: tr('Restaurar compras'),
                          icone: Icons.restore_rounded,
                          cor: Tema.madeira,
                          corBorda: Tema.madeiraEscura,
                          altura: 54,
                          tamanhoTexto: 19,
                          largura: double.infinity,
                          aoTocar: () => restaurarCompras(context),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          tr('Protótipo: nenhuma compra é cobrada de verdade.'),
                          textAlign: TextAlign.center,
                          style: Tema.texto(13, cor: Tema.madeira),
                        ),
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

class _ItemDaLoja extends StatelessWidget {
  const _ItemDaLoja({
    required this.produto,
    required this.comprado,
    required this.icone,
    required this.aoComprar,
  });

  final Produto produto;
  final bool comprado;
  final IconData icone;
  final VoidCallback aoComprar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Painel(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        child: Row(
          children: [
            Icon(icone, color: Tema.laranja, size: 34),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(produto.nomeLocal, style: Tema.titulo(19)),
                  Text(produto.descricaoLocal, style: Tema.texto(13)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            BotaoGrande(
              rotulo: comprado
                  ? tr('{produto}, já comprado', {'produto': produto.nomeLocal})
                  : tr('Comprar {produto}, {preco}', {
                      'produto': produto.nomeLocal,
                      'preco': produto.preco,
                    }),
              texto: comprado ? tr('Comprado') : produto.preco,
              altura: 46,
              tamanhoTexto: 16,
              aoTocar: comprado ? null : aoComprar,
            ),
          ],
        ),
      ),
    );
  }
}
