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
  });

  final String id;
  final String nome;
  final String descricao;

  /// Preço exibido. Na versão real vem da loja (App Store / Google Play).
  final String preco;
  final TipoDeProduto tipo;

  /// "mês" ou "ano", só para assinaturas.
  final String? periodo;

  /// Quantas dicas o pacote dá (consumíveis).
  final int dicas;

  /// [nome] e [descricao] são escritos em português (chaves da tradução);
  /// estes são os textos no idioma do jogo.
  String get nomeLocal => tr(nome);
  String get descricaoLocal => tr(descricao);

  /// "R$ 9,90 por mês" (assinaturas) ou só o preço.
  String get precoComPeriodo => switch (periodo) {
    'mês' => tr('{preco} por mês', {'preco': preco}),
    'ano' => tr('{preco} por ano', {'preco': preco}),
    _ => preco,
  };
}

/// Catálogo único do jogo.
// preços a definir pelo Carlos
const List<Produto> catalogo = [
  Produto(
    id: 'clube_mensal',
    nome: 'Clube das Termas · mensal',
    descricao:
        'Sem anúncios, dicas ilimitadas e todas as fases do dia anteriores.',
    preco: r'R$ 9,90',
    tipo: TipoDeProduto.assinatura,
    periodo: 'mês',
  ),
  Produto(
    id: 'clube_anual',
    nome: 'Clube das Termas · anual',
    descricao:
        'Sem anúncios, dicas ilimitadas e todas as fases do dia anteriores.',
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
];

Produto produtoPorId(String id) => catalogo.firstWhere((p) => p.id == id);

/// Serviço de compras usado pelas telas.
abstract class ServicoDeLoja {
  List<Produto> get produtos;

  /// Compra o produto. true = comprado e já entregue ao jogador.
  Future<bool> comprar(String id);

  /// Restaura compras não consumíveis (exigência da Apple).
  /// Devolve quantas foram restauradas.
  Future<int> restaurarCompras();
}

/// Implementação do protótipo: um diálogo de confirmação no lugar da loja.
///
/// Na versão real, troque por uma que use `in_app_purchase` (ou RevenueCat):
/// os preços vêm da loja, as assinaturas são validadas pelo recibo e
/// [restaurarCompras] chama `InAppPurchase.instance.restorePurchases()`.
class LojaSimulada implements ServicoDeLoja {
  LojaSimulada({required this.navegador, required this.progresso});

  final GlobalKey<NavigatorState> navegador;
  final Progresso progresso;

  @override
  List<Produto> get produtos => catalogo;

  @override
  Future<bool> comprar(String id) async {
    final produto = produtoPorId(id);
    final ctx = navegador.currentContext;
    if (ctx == null) return false;
    final ok = await showDialog<bool>(
      context: ctx,
      builder: (c) => AlertDialog(
        backgroundColor: Tema.creme,
        title: Text(tr('Compra simulada — confirmar?'), style: Tema.titulo(22)),
        content: Text(
          '${produto.nomeLocal}\n${produto.precoComPeriodo}\n\n'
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
    if (ok != true) return false;
    _entregar(produto);
    return true;
  }

  void _entregar(Produto produto) {
    switch (produto.id) {
      case 'sem_anuncios':
        progresso.definirSemAnuncios(true);
      case 'clube_mensal' || 'clube_anual':
        progresso.definirClube(true);
      default:
        if (produto.dicas > 0) progresso.ganharDicas(produto.dicas);
    }
  }

  @override
  Future<int> restaurarCompras() async {
    // No protótipo as compras já ficam salvas no aparelho; aqui só
    // contamos o que haveria para restaurar.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return (progresso.semAnuncios ? 1 : 0) + (progresso.clube ? 1 : 0);
  }
}
