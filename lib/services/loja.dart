import 'package:flutter/material.dart';

import '../l10n/idioma.dart';
import '../ui/tema.dart';
import 'progresso.dart';

enum TipoDeProduto { unico, assinatura, consumivel }

class Produto {
  const Produto({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.preco,
    required this.tipo,
    this.periodo,
    this.dicas = 0,
    this.ajudas = 0,
  });

  final String id;
  final String nome;
  final String descricao;

  /// Preço de referência, em reais. O que o jogador vê é o que a loja
  /// devolve ([ServicoDeLoja.preco]); este só aparece na loja simulada
  /// (testes e web em depuração). Com a loja de verdade, enquanto ela não
  /// respondeu, a tela mostra "Ver preço" no lugar.
  final String preco;
  final TipoDeProduto tipo;

  /// "mês" ou "ano", só para assinaturas.
  final String? periodo;

  /// Quantas dicas o pacote dá (consumíveis).
  final int dicas;

  /// Quantas de cada ajuda (core/ajudas.dart) o pacote dá.
  final int ajudas;

  /// [nome] e [descricao] são escritos em português (chaves da tradução);
  /// estes são os textos no idioma do jogo.
  String get nomeLocal => tr(nome);
  String get descricaoLocal => tr(descricao);

  bool get assinatura => tipo == TipoDeProduto.assinatura;
  bool get consumivel => tipo == TipoDeProduto.consumivel;

  /// Duração de um período da assinatura.
  Duration get duracao =>
      periodo == 'ano' ? const Duration(days: 365) : const Duration(days: 31);

  /// "R$ 9,90 por mês" (assinaturas) ou só o preço, com o [valor] dado
  /// (o da loja) ou o de reserva.
  String precoComPeriodo([String? valor]) {
    final v = valor ?? preco;
    return switch (periodo) {
      'mês' => tr('{preco} por mês', {'preco': v}),
      'ano' => tr('{preco} por ano', {'preco': v}),
      _ => v,
    };
  }
}

/// Catálogo único do jogo. Os ids são os das lojas (Play Console e App
/// Store Connect): veja docs/compras.md.
const List<Produto> catalogo = [
  Produto(
    id: 'clube_mensal',
    nome: 'Clube CapiFind · mensal',
    descricao:
        'Sem anúncios, dicas ilimitadas, marcar automático e todas as '
        'fases do dia anteriores.',
    preco: r'R$ 9,90',
    tipo: TipoDeProduto.assinatura,
    periodo: 'mês',
  ),
  Produto(
    id: 'clube_anual',
    nome: 'Clube CapiFind · anual',
    descricao:
        'Sem anúncios, dicas ilimitadas, marcar automático e todas as '
        'fases do dia anteriores.',
    preco: r'R$ 59,90',
    tipo: TipoDeProduto.assinatura,
    periodo: 'ano',
  ),
  Produto(
    id: 'sem_anuncios',
    nome: 'Sem anúncios',
    descricao: 'Compra única: nunca mais aparece anúncio entre as fases.',
    preco: r'R$ 14,90',
    tipo: TipoDeProduto.unico,
  ),
  Produto(
    id: 'dicas_5',
    nome: '5 dicas',
    descricao: 'Um empurrãozinho para as fases difíceis.',
    preco: r'R$ 4,90',
    tipo: TipoDeProduto.consumivel,
    dicas: 5,
  ),
  Produto(
    id: 'dicas_20',
    nome: '20 dicas',
    descricao: 'Estoque farto de dicas.',
    preco: r'R$ 12,90',
    tipo: TipoDeProduto.consumivel,
    dicas: 20,
  ),
  Produto(
    id: 'ajudas_5',
    nome: 'Pacote de ajudas',
    descricao: '5 de cada: Achar capi, Folhinhas e Voltar erro.',
    preco: r'R$ 9,90',
    tipo: TipoDeProduto.consumivel,
    ajudas: 5,
  ),
];

Produto produtoPorId(String id) => catalogo.firstWhere((p) => p.id == id);

Produto? produtoOuNulo(String id) {
  for (final p in catalogo) {
    if (p.id == id) return p;
  }
  return null;
}

/// Quanto o clube vale sem a loja confirmar de novo (sem internet, por
/// exemplo). Com a loja respondendo, a assinatura é conferida a cada
/// abertura do jogo e o clube acaba junto com ela.
const toleranciaDoClube = Duration(days: 7);

/// Entrega ao jogador o que a loja confirmou. [compraId] identifica a
/// transação: um consumível nunca é entregue duas vezes.
void entregarProduto(
  Progresso progresso,
  Produto produto, {
  required String compraId,
}) {
  switch (produto.tipo) {
    case TipoDeProduto.unico:
      if (!progresso.semAnuncios) progresso.definirSemAnuncios(true);
    case TipoDeProduto.assinatura:
      progresso.renovarClube(progresso.relogio().add(toleranciaDoClube));
    case TipoDeProduto.consumivel:
      progresso.entregarPacote(
        compraId,
        dicas: produto.dicas,
        deCadaAjuda: produto.ajudas,
      );
  }
}

enum ResultadoCompra {
  /// Paga e já entregue.
  ok,

  /// O jogador desistiu.
  cancelada,

  /// Pagamento ainda não aprovado (boleto, Pix, aprovação dos pais): chega
  /// quando a loja aprovar.
  pendente,

  /// A loja recusou ou falhou.
  erro,

  /// Sem loja, ou o produto não veio dela.
  indisponivel,
}

/// Serviço de compras usado pelas telas.
abstract class ServicoDeLoja extends ChangeNotifier {
  List<Produto> get produtos => catalogo;

  /// Este aparelho tem loja (false no site de demonstração).
  bool get existe => true;

  /// Perguntando à loja pelos produtos agora.
  bool get carregando => false;

  /// O produto veio da loja e pode ser comprado.
  bool temProduto(String id);

  /// Começa a ouvir as compras (também as que terminaram com o jogo
  /// fechado) e confere as assinaturas. Chamado de novo, pergunta outra
  /// vez pelos produtos que não vieram.
  Future<void> iniciar() async {}

  /// O preço que a loja devolve, já na moeda do jogador, ou null enquanto
  /// ela não respondeu (a tela mostra "Ver preço": nunca um valor fixo em
  /// reais num aparelho de verdade).
  String? preco(Produto produto) => null;

  /// A assinatura do Clube que a loja confirmou neste aparelho
  /// (`clube_mensal` ou `clube_anual`), ou null se não se sabe qual é.
  String? get planoAtivo => null;

  Future<ResultadoCompra> comprar(String id);

  /// Restaura compras não consumíveis e assinaturas (exigência da Apple).
  /// Devolve quantas voltaram, ou null se não deu para falar com a loja.
  Future<int?> restaurarCompras();
}

/// Site de demonstração (web, lançamento): não há loja. Os produtos
/// aparecem, mas tocar neles só avisa que as compras são no app; nada é
/// entregue.
class SemLoja extends ServicoDeLoja {
  @override
  bool get existe => false;

  @override
  bool temProduto(String id) => false;

  @override
  Future<ResultadoCompra> comprar(String id) async =>
      ResultadoCompra.indisponivel;

  @override
  Future<int?> restaurarCompras() async => null;
}

/// Loja de mentira: um diálogo de confirmação no lugar da loja. Só nos
/// testes e na web em depuração (nunca numa compilação de lançamento).
class LojaSimulada extends ServicoDeLoja {
  LojaSimulada({required this.navegador, required this.progresso});

  final GlobalKey<NavigatorState> navegador;
  final Progresso progresso;
  var _compras = 0;
  String? _plano;

  @override
  bool temProduto(String id) => true;

  /// A loja simulada mostra os preços de referência.
  @override
  String? preco(Produto produto) => produto.preco;

  @override
  String? get planoAtivo => progresso.clube ? _plano : null;

  @override
  Future<ResultadoCompra> comprar(String id) async {
    final produto = produtoPorId(id);
    final ctx = navegador.currentContext;
    if (ctx == null) return ResultadoCompra.erro;
    final ok = await showDialog<bool>(
      context: ctx,
      builder: (c) => AlertDialog(
        backgroundColor: Tema.creme,
        title: Text(tr('Compra simulada — confirmar?'), style: Tema.titulo(22)),
        content: Text(
          '${produto.nomeLocal}\n${produto.precoComPeriodo()}\n\n'
          '${tr('Nenhum valor será cobrado: isto é só um protótipo.')}',
          style: Tema.texto(16),
        ),
        actions: [
          Semantics(
            label: tr('Cancelar compra'),
            button: true,
            excludeSemantics: true,
            child: TextButton(
              onPressed: () => Navigator.of(c).pop(false),
              child: Text(tr('Cancelar'), style: Tema.texto(16)),
            ),
          ),
          Semantics(
            label: tr('Confirmar compra'),
            button: true,
            excludeSemantics: true,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Tema.laranja),
              onPressed: () => Navigator.of(c).pop(true),
              child: Text(
                tr('Confirmar'),
                style: Tema.texto(16, cor: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return ResultadoCompra.cancelada;
    entregarProduto(progresso, produto, compraId: 'simulada-${_compras++}');
    if (produto.assinatura) _plano = produto.id;
    notifyListeners();
    return ResultadoCompra.ok;
  }

  @override
  Future<int?> restaurarCompras() async {
    // As compras simuladas ficam salvas no aparelho; aqui só contamos o que
    // haveria para restaurar.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return (progresso.semAnuncios ? 1 : 0) + (progresso.clube ? 1 : 0);
  }
}
