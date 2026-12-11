import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/idioma.dart';
import '../main.dart';
import '../servicos.dart';
import '../ui/desenhos.dart';
import '../ui/tema.dart';

/// Imagens que a tela de carregamento deixa prontas para o jogo.
const imagensDoJogo = [
  'assets/capi/feliz_caramelo.webp',
  'assets/capi/aponta_caramelo.webp',
  'assets/capi/comemora_caramelo.webp',
  'assets/capi/filhote.webp',
  'assets/capi/filhote_dormindo.webp',
];

/// Quantas etapas a carga tem (cada uma acende uma folhinha).
const etapasDoCarregamento = 5;

/// Carrega o jogo. Chama [avancar] a cada etapa concluída.
typedef CarregarJogo = Future<Servicos> Function(VoidCallback avancar);

/// O app do começo ao fim: a tela de carregamento (logo no primeiro
/// quadro, no mesmo pêssego da abertura nativa) enquanto [carregar]
/// trabalha, e depois o jogo, que aparece por baixo dela num fade.
class AberturaDoJogo extends StatefulWidget {
  const AberturaDoJogo({
    super.key,
    required this.carregar,
    this.aoAbrir,
    this.duracaoMinima = const Duration(milliseconds: 1200),
    this.imagens = imagensDoJogo,
  });

  final CarregarJogo carregar;

  /// Chamado depois do primeiro quadro da tela inicial (o consentimento
  /// de anúncios e a loja começam aqui).
  final void Function(Servicos)? aoAbrir;

  /// Para a tela não só piscar quando a carga é rápida.
  final Duration duracaoMinima;

  /// Imagens a pré-carregar (vazio nos testes).
  final List<String> imagens;

  @override
  State<AberturaDoJogo> createState() => _AberturaDoJogoState();
}

class _AberturaDoJogoState extends State<AberturaDoJogo> {
  Servicos? _servicos;
  int _etapas = 0;
  bool _falhou = false;

  /// A tela de carregamento ainda está na frente (some no fim do fade).
  bool _cobrindo = true;
  bool _sumindo = false;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _falhou = false;
      _etapas = 0;
    });
    final relogio = Stopwatch()..start();
    void avancar() {
      if (mounted) setState(() => _etapas++);
    }

    try {
      final s = await widget.carregar(avancar);
      if (!mounted) return;
      for (final img in widget.imagens) {
        // Uma imagem que não carrega não impede o jogo de abrir.
        unawaited(precacheImage(AssetImage(img), context, onError: (_, _) {}));
      }
      await s.audio.preparar();
      avancar();
      final resta = widget.duracaoMinima - relogio.elapsed;
      if (resta > Duration.zero) await Future<void>.delayed(resta);
      if (!mounted) return;
      setState(() {
        _etapas = etapasDoCarregamento;
        _servicos = s;
        _sumindo = true;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.aoAbrir?.call(s);
      });
    } catch (e, pilha) {
      debugPrint('Carregamento: $e\n$pilha');
      if (mounted) setState(() => _falhou = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _servicos;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (s != null) CapiTermasApp(key: const ValueKey('app'), servicos: s),
          if (_cobrindo)
            IgnorePointer(
              key: const ValueKey('carregando'),
              ignoring: _sumindo,
              child: AnimatedOpacity(
                opacity: _sumindo ? 0 : 1,
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOut,
                onEnd: () {
                  if (_sumindo) setState(() => _cobrindo = false);
                },
                child: MediaQuery.fromView(
                  view: View.of(context),
                  child: TelaDeCarregamento(
                    etapas: _etapas,
                    falhou: _falhou,
                    aoTentarDeNovo: _carregar,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A capivara, o nome e as folhinhas que vão acendendo. Se a carga falhar,
/// uma mensagem curta e "Tentar de novo".
class TelaDeCarregamento extends StatelessWidget {
  const TelaDeCarregamento({
    super.key,
    required this.etapas,
    required this.falhou,
    required this.aoTentarDeNovo,
  });

  final int etapas;
  final bool falhou;
  final VoidCallback aoTentarDeNovo;

  @override
  Widget build(BuildContext context) {
    final lado = MediaQuery.sizeOf(context).shortestSide;
    final capi = (lado * 0.42).clamp(120.0, 220.0);
    return ColoredBox(
      color: Tema.pessego,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/capi/feliz_caramelo.webp',
                  height: capi,
                  excludeFromSemantics: true,
                  // Aparece de mansinho assim que a imagem fica pronta.
                  frameBuilder: (_, child, quadro, sincrono) => AnimatedOpacity(
                    opacity: sincrono || quadro != null ? 1 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: child,
                  ),
                  errorBuilder: (_, _, _) => SizedBox(height: capi),
                ),
                const SizedBox(height: 12),
                Text(
                  'CapiFind!',
                  style: Tema.titulo(48, cor: Tema.madeiraEscura),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 64,
                  child: falhou
                      ? const SizedBox.shrink()
                      : Folhinhas(acesas: etapas),
                ),
                if (falhou) ...[
                  Text(
                    tr('Não deu para carregar o jogo.'),
                    style: Tema.texto(18, cor: Tema.madeiraEscura),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  BotaoGrande(
                    rotulo: tr('Tentar de novo'),
                    texto: tr('Tentar de novo'),
                    icone: Icons.refresh_rounded,
                    altura: 56,
                    tamanhoTexto: 22,
                    aoTocar: aoTentarDeNovo,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Fileira de folhinhas: cada etapa da carga acende uma.
class Folhinhas extends StatelessWidget {
  const Folhinhas({super.key, required this.acesas});
  final int acesas;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: tr('Carregando o jogo'),
      value: '${(100 * acesas / etapasDoCarregamento).round()}%',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < etapasDoCarregamento; i++)
            TweenAnimationBuilder<double>(
              tween: Tween(end: i < acesas ? 1 : 0),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutBack,
              builder: (_, t, _) => Transform.scale(
                scale: 0.8 + 0.2 * t,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: CustomPaint(
                    painter: FolhinhaPintor(
                      cor: Color.lerp(
                        Tema.madeiraClara.withValues(alpha: 0.45),
                        Tema.folha,
                        t.clamp(0, 1),
                      )!,
                      escala: 2.2,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
