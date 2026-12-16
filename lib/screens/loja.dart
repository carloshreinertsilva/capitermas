import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../l10n/idioma.dart';
import '../servicos.dart';
import '../services/loja.dart';
import '../services/progresso.dart';
import '../services/links.dart';
import '../ui/desenhos.dart';
import '../ui/tema.dart';

/// Aviso curto no rodapé da tela.
void _avisar(BuildContext context, String texto, {Color? cor}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(texto, style: Tema.texto(16, cor: Colors.white)),
        backgroundColor: cor ?? Tema.madeiraEscura,
        behavior: SnackBarBehavior.floating,
      ),
    );
}

/// Restaura as compras e avisa o jogador (usado na loja e nas configurações).
Future<void> restaurarCompras(BuildContext context) async {
  final s = Escopo.of(context);
  final qtd = await s.loja.restaurarCompras();
  if (!context.mounted) return;
  _avisar(context, switch (qtd) {
    null => tr('Não deu para falar com a loja. Tente de novo mais tarde.'),
    0 => tr('Nenhuma compra para restaurar.'),
    _ => tr('Compras restauradas: {n}.', {'n': qtd}),
  });
}

/// Texto legal das assinaturas, como a Apple e o Google pedem.
String textoDaAssinatura(ServicoDeLoja loja) {
  if (!loja.existe) {
    return tr('As compras só podem ser feitas no app para Android e iPhone.');
  }
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    return tr(
      'O valor é cobrado na sua conta Apple ao confirmar. A assinatura '
      'renova automaticamente pelo mesmo preço e período, a menos que seja '
      'cancelada pelo menos 24 horas antes do fim do período atual. '
      'Gerencie ou cancele em Ajustes › seu nome › Assinaturas.',
    );
  }
  return tr(
    'O valor é cobrado na sua conta do Google Play ao confirmar. A '
    'assinatura renova automaticamente pelo mesmo preço e período até você '
    'cancelar. Gerencie ou cancele no Google Play › Perfil › Pagamentos e '
    'assinaturas › Assinaturas.',
  );
}

class TelaLoja extends StatefulWidget {
  const TelaLoja({super.key});

  @override
  State<TelaLoja> createState() => _TelaLojaState();
}

class _TelaLojaState extends State<TelaLoja> {
  /// Produto sendo comprado agora (um por vez).
  String? _comprando;
  bool _iniciou = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_iniciou) return;
    _iniciou = true;
    // A loja pode não ter respondido na abertura do jogo: pergunta de novo.
    Escopo.of(context).loja.iniciar();
  }

  /// Todo produto fica tocável (diretriz 2.1 da Apple): se a loja ainda não
  /// o trouxe, a compra pergunta de novo (com tempo limite) e, sem
  /// resposta, avisa por cima da tela.
  Future<void> _comprar(Produto p) async {
    if (_comprando != null) return;
    final loja = Escopo.of(context).loja;
    if (!loja.existe) {
      _avisar(context, textoDaAssinatura(loja));
      return;
    }
    setState(() => _comprando = p.id);
    final r = await loja.comprar(p.id);
    if (!mounted) return;
    setState(() => _comprando = null);
    switch (r) {
      case ResultadoCompra.ok:
        _avisar(
          context,
          tr('Pronto: {produto}!', {'produto': p.nomeLocal}),
          cor: Tema.turquesaEscura,
        );
      case ResultadoCompra.cancelada:
        // O próprio jogador desistiu: nada a avisar.
        break;
      case ResultadoCompra.pendente:
        _avisar(
          context,
          tr('Pagamento pendente: o item chega assim que a loja aprovar.'),
        );
      case ResultadoCompra.erro:
        _avisar(context, tr('Não deu para concluir a compra. Tente de novo.'));
      case ResultadoCompra.indisponivel:
        _avisar(
          context,
          loja.temProduto(p.id)
              ? tr('Este item não está disponível agora. Tente mais tarde.')
              : tr('A loja não respondeu. Confira a conexão e tente de novo.'),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Escopo.of(context);
    final prog = s.progresso;
    final loja = s.loja;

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
                    listenable: Listenable.merge([prog, loja]),
                    builder: (context, _) => _lista(context, prog, loja),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _lista(BuildContext context, Progresso prog, ServicoDeLoja loja) {
    final produtos = loja.produtos;
    final assinaturas = produtos.where((p) => p.assinatura).toList();
    final unicos = produtos.where((p) => p.tipo == TipoDeProduto.unico);
    final dicas = produtos.where((p) => p.consumivel);
    final esperando = loja.carregando;
    final faltam = !produtos.every((p) => loja.temProduto(p.id));
    final plano = loja.planoAtivo;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        // No topo, à vista sem rolar (diretriz 3.1.1 da Apple). O das
        // configurações continua lá.
        BotaoGrande(
          rotulo: tr('Restaurar compras'),
          texto: tr('Restaurar compras'),
          icone: Icons.restore_rounded,
          cor: Tema.madeira,
          corBorda: Tema.madeiraEscura,
          altura: 50,
          tamanhoTexto: 18,
          largura: double.infinity,
          aoTocar: loja.existe ? () => restaurarCompras(context) : null,
        ),
        const SizedBox(height: 12),
        if (loja.existe && esperando)
          const _EstadoDaLoja(conectando: true)
        else if (loja.existe && faltam)
          _EstadoDaLoja(conectando: false, aoTentar: loja.iniciar),
        // Clube CapiFind.
        Painel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Image.asset('assets/capi/feliz_caramelo.webp', height: 72),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Clube CapiFind'),
                          style: Tema.titulo(24, cor: Tema.turquesaEscura),
                        ),
                        Text(
                          tr(
                            'Sem anúncios · dicas e ajudas ilimitadas · '
                            'marcar automático · '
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
              // Quem já é sócio continua vendo os dois planos (pode trocar
              // de plano); o atual aparece marcado quando a loja diz qual é.
              if (prog.clube) ...[
                Semantics(
                  label: tr('Você já é do Clube CapiFind'),
                  excludeSemantics: true,
                  child: Text(
                    tr('Você já é do clube. Boa procura!'),
                    textAlign: TextAlign.center,
                    style: Tema.titulo(18, cor: Tema.turquesa),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              for (final p in assinaturas) ...[
                _BotaoDeAssinatura(
                  produto: p,
                  preco: loja.preco(p),
                  atual: prog.clube && plano == p.id,
                  comprando: _comprando == p.id,
                  aoTocar: _comprando == null ? () => _comprar(p) : null,
                ),
                const SizedBox(height: 10),
              ],
              Text(
                textoDaAssinatura(loja),
                textAlign: TextAlign.center,
                style: Tema.texto(13, cor: Tema.madeira),
              ),
              const SizedBox(height: 4),
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  LinkDeTexto(
                    texto: tr('Termos de Uso'),
                    aoTocar: () => abrirLink(context, Links.termos),
                  ),
                  Text(' · ', style: Tema.texto(13)),
                  LinkDeTexto(
                    texto: tr('Política de Privacidade'),
                    aoTocar: () => abrirLink(context, Links.privacidade),
                  ),
                  if (loja.existe) ...[
                    Text(' · ', style: Tema.texto(13)),
                    LinkDeTexto(
                      texto: tr('Gerenciar assinatura'),
                      aoTocar: () => abrirLink(context, Links.assinaturas),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        for (final p in unicos)
          _ItemDaLoja(
            produto: p,
            preco: loja.preco(p),
            comprado: prog.semAnuncios,
            comprando: _comprando == p.id,
            icone: Icons.block_rounded,
            aoComprar: _comprando == null ? () => _comprar(p) : null,
          ),
        const SizedBox(height: 8),
        Text(tr('Dicas e ajudas'), style: Tema.titulo(22)),
        const SizedBox(height: 8),
        for (final p in dicas)
          _ItemDaLoja(
            produto: p,
            preco: loja.preco(p),
            comprado: false,
            comprando: _comprando == p.id,
            icone: p.ajudas > 0
                ? Icons.card_giftcard_rounded
                : Icons.lightbulb_rounded,
            aoComprar: _comprando == null ? () => _comprar(p) : null,
          ),
      ],
    );
  }
}

/// "Conectando à loja…" enquanto ela não responde (com tempo limite), ou o
/// aviso de que ela não respondeu, com "Tentar de novo".
class _EstadoDaLoja extends StatelessWidget {
  const _EstadoDaLoja({required this.conectando, this.aoTentar});

  final bool conectando;
  final VoidCallback? aoTentar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Painel(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        child: conectando
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Tema.turquesaEscura,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      tr('Conectando à loja…'),
                      style: Tema.texto(15, cor: Tema.madeiraEscura),
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    tr(
                      'A loja não respondeu. Confira a conexão e tente de novo.',
                    ),
                    textAlign: TextAlign.center,
                    style: Tema.texto(14, cor: Tema.madeiraEscura),
                  ),
                  const SizedBox(height: 8),
                  // Nó próprio: o leitor de tela lê o aviso e o botão
                  // separados.
                  Semantics(
                    container: true,
                    child: BotaoGrande(
                      rotulo: tr('Tentar de novo'),
                      texto: tr('Tentar de novo'),
                      icone: Icons.refresh_rounded,
                      altura: 46,
                      tamanhoTexto: 17,
                      largura: double.infinity,
                      aoTocar: aoTentar,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _BotaoDeAssinatura extends StatelessWidget {
  const _BotaoDeAssinatura({
    required this.produto,
    required this.preco,
    required this.atual,
    required this.comprando,
    required this.aoTocar,
  });

  final Produto produto;

  /// O preço da loja, ou null enquanto ela não respondeu.
  final String? preco;

  /// É o plano que o jogador já assina.
  final bool atual;
  final bool comprando;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final valor = preco == null
        ? tr('Ver preço')
        : produto.precoComPeriodo(preco);
    final plano = produto.periodo == 'ano'
        ? tr('Plano anual')
        : tr('Plano mensal');
    return BotaoGrande(
      rotulo: atual
          ? tr('{produto}, seu plano atual', {'produto': produto.nomeLocal})
          : tr('Assinar {produto}, {preco}', {
              'produto': produto.nomeLocal,
              'preco': valor,
            }),
      texto: comprando
          ? tr('Aguarde…')
          : atual
          ? tr('Seu plano atual')
          : valor,
      subtitulo: plano,
      cor: Tema.turquesa,
      corBorda: Tema.turquesaEscura,
      altura: 66,
      tamanhoTexto: 22,
      largura: double.infinity,
      aoTocar: atual || comprando ? null : aoTocar,
    );
  }
}

class _ItemDaLoja extends StatelessWidget {
  const _ItemDaLoja({
    required this.produto,
    required this.preco,
    required this.comprado,
    required this.comprando,
    required this.icone,
    required this.aoComprar,
  });

  final Produto produto;

  /// O preço da loja, ou null enquanto ela não respondeu.
  final String? preco;
  final bool comprado;
  final bool comprando;
  final IconData icone;
  final VoidCallback? aoComprar;

  @override
  Widget build(BuildContext context) {
    final valor = preco ?? tr('Ver preço');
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
                      'preco': valor,
                    }),
              texto: comprado
                  ? tr('Comprado')
                  : comprando
                  ? tr('Aguarde…')
                  : valor,
              altura: 46,
              tamanhoTexto: 16,
              aoTocar: comprado || comprando ? null : aoComprar,
            ),
          ],
        ),
      ),
    );
  }
}
