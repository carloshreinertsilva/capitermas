import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/idioma.dart';
import '../servicos.dart';
import '../services/audio.dart';

/// Cores e estilos do CapiFind!: quintal ao entardecer, madeira e blocos
/// coloridos onde as capivaras se escondem.
abstract final class Tema {
  static const creme = Color(0xFFFFF4E2);
  static const pessego = Color(0xFFFFC7A1);
  static const entardecer = Color(0xFFF59E7B);
  static const madeira = Color(0xFF9A6240);
  static const madeiraEscura = Color(0xFF6E4029);
  static const madeiraClara = Color(0xFFC8946A);
  static const tinta = Color(0xFF4A2C1D);
  static const laranja = Color(0xFFEE7B30);
  static const laranjaEscura = Color(0xFFC25A17);
  static const turquesa = Color(0xFF3FA3A6);
  static const turquesaEscura = Color(0xFF2A7A7D);
  static const folha = Color(0xFF5E9E3C);
  static const ouro = Color(0xFFFFC233);
  static const conflito = Color(0xFFE5484D);

  /// Fases de desafio: um roxo que não aparece em mais nada.
  static const desafio = Color(0xFF7A4FB5);
  static const desafioEscuro = Color(0xFF55348A);

  /// Cores das regiões: 10 tons vivos e suaves, escolhidos por cálculo
  /// para ficarem bem separados entre si, inclusive com daltonismo
  /// (protanopia e deuteranopia). A última só aparece nas grades 10×10.
  static const piscinas = <Color>[
    Color(0xFF6FDDFB), // azul
    Color(0xFFF2EC8A), // amarela
    Color(0xFFFFBFCA), // rosa
    Color(0xFF74CF8B), // verde
    Color(0xFF8A84F3), // lilás
    Color(0xFFFFA64F), // pêssego
    Color(0xFF5BAAB8), // verde-água
    Color(0xFF547087), // azul-escura
    Color(0xFFB98468), // bege
    Color(0xFFC257BD), // magenta
  ];

  static TextStyle titulo(double tamanho, {Color cor = tinta}) => TextStyle(
    fontFamily: 'Lilita',
    fontSize: tamanho,
    color: cor,
    height: 1.1,
  );

  static TextStyle texto(
    double tamanho, {
    Color cor = tinta,
    FontWeight peso = FontWeight.w500,
  }) => TextStyle(
    fontFamily: 'Fredoka',
    fontSize: tamanho,
    color: cor,
    fontWeight: peso,
    height: 1.25,
  );

  static ThemeData get dados => ThemeData(
    useMaterial3: true,
    fontFamily: 'Fredoka',
    colorScheme: ColorScheme.fromSeed(
      seedColor: laranja,
      surface: creme,
      primary: laranja,
    ),
    scaffoldBackgroundColor: creme,
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.all(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? turquesa : madeiraClara,
      ),
    ),
  );
}

/// Fundo em degradê quente; nas telas de menu, folhinhas e confetes
/// caindo devagar.
class FundoDoJogo extends StatefulWidget {
  const FundoDoJogo({super.key, required this.child, this.animado = true});
  final Widget child;
  final bool animado;

  @override
  State<FundoDoJogo> createState() => _FundoDoJogoState();
}

class _FundoDoJogoState extends State<FundoDoJogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 22),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animado) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Tema.creme, Tema.pessego, Color(0xFFF7B08C)],
          stops: [0, 0.65, 1],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (widget.animado)
            IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(painter: _FolhasDeFundo(_c)),
              ),
            ),
          widget.child,
        ],
      ),
    );
  }
}

/// Folhinhas e confetes nas cores das regiões, caindo e balançando.
class _FolhasDeFundo extends CustomPainter {
  _FolhasDeFundo(this.anim) : super(repaint: anim);
  final Animation<double> anim;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (var i = 0; i < 9; i++) {
      final fase = (anim.value + i / 9) % 1.0;
      final x =
          size.width * ((i * 0.41 + 0.07) % 1.0) +
          sin((fase * 3 + i) * pi) * 22;
      final y = size.height * (fase * 1.1 - 0.05);
      final alfa = (sin(fase * pi) * 0.3).clamp(0.0, 1.0);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(sin((fase * 2 + i * .3) * pi) * .9);
      if (i.isEven) {
        // Folhinha.
        final folha = Path()
          ..moveTo(-9, 0)
          ..quadraticBezierTo(-2, -8, 9, 0)
          ..quadraticBezierTo(-2, 8, -9, 0)
          ..close();
        paint.color = Tema.folha.withValues(alpha: alfa);
        canvas.drawPath(folha, paint);
      } else {
        // Confete arredondado.
        paint.color = Tema.piscinas[i % Tema.piscinas.length].withValues(
          alpha: alfa * 1.6,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 10, height: 10),
            const Radius.circular(3),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _FolhasDeFundo old) => false;
}

/// Botão grande, arredondado, com "degrau" embaixo (como madeira laqueada).
class BotaoGrande extends StatefulWidget {
  const BotaoGrande({
    super.key,
    required this.rotulo,
    required this.aoTocar,
    this.texto,
    this.subtitulo,
    this.icone,
    this.cor = Tema.laranja,
    this.corBorda = Tema.laranjaEscura,
    this.corTexto = Colors.white,
    this.altura = 64,
    this.tamanhoTexto = 24,
    this.largura,
  });

  /// Rótulo de acessibilidade (e dos testes).
  final String rotulo;
  final String? texto;
  final String? subtitulo;
  final IconData? icone;
  final VoidCallback? aoTocar;
  final Color cor;
  final Color corBorda;
  final Color corTexto;
  final double altura;
  final double tamanhoTexto;
  final double? largura;

  @override
  State<BotaoGrande> createState() => _BotaoGrandeState();
}

class _BotaoGrandeState extends State<BotaoGrande> {
  bool _apertado = false;

  /// O toque com o "toc" de botão (se o som estiver ligado).
  void _tocar() {
    Escopo.talvez(context)?.audio.tocar(Som.botao);
    widget.aoTocar?.call();
  }

  @override
  Widget build(BuildContext context) {
    final ativo = widget.aoTocar != null;
    final degrau = _apertado ? 1.0 : 5.0;
    final cor = ativo ? widget.cor : Color.lerp(widget.cor, Colors.grey, .6)!;
    final borda = ativo
        ? widget.corBorda
        : Color.lerp(widget.corBorda, Colors.grey, .6)!;
    return Semantics(
      label: widget.rotulo,
      button: true,
      enabled: ativo,
      excludeSemantics: true,
      onTap: ativo ? _tocar : null,
      child: GestureDetector(
        onTapDown: ativo ? (_) => setState(() => _apertado = true) : null,
        onTapCancel: () => setState(() => _apertado = false),
        onTapUp: (_) => setState(() => _apertado = false),
        onTap: ativo ? _tocar : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          width: widget.largura,
          height: widget.altura,
          margin: EdgeInsets.only(top: 5 - degrau),
          decoration: BoxDecoration(
            color: cor,
            borderRadius: BorderRadius.circular(widget.altura * 0.38),
            border: Border.all(color: borda, width: 2.5),
            boxShadow: [
              BoxShadow(color: borda, offset: Offset(0, degrau)),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                offset: Offset(0, degrau + 4),
                blurRadius: 8,
              ),
            ],
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color.lerp(cor, Colors.white, .22)!, cor],
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icone != null)
                Icon(
                  widget.icone,
                  color: widget.corTexto,
                  size: widget.tamanhoTexto * 1.2,
                ),
              if (widget.icone != null && widget.texto != null)
                const SizedBox(width: 8),
              if (widget.texto != null)
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Texto mais longo (em outro idioma) encolhe em vez
                      // de ser cortado.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.texto!,
                          maxLines: 1,
                          style: Tema.titulo(
                            widget.tamanhoTexto,
                            cor: widget.corTexto,
                          ),
                        ),
                      ),
                      if (widget.subtitulo != null)
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.subtitulo!,
                            maxLines: 1,
                            style: Tema.texto(
                              widget.tamanhoTexto * 0.55,
                              cor: widget.corTexto.withValues(alpha: 0.9),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Botão redondo de ícone (voltar, engrenagem...).
class BotaoRedondo extends StatelessWidget {
  const BotaoRedondo({
    super.key,
    required this.rotulo,
    required this.icone,
    required this.aoTocar,
    this.tamanho = 48,
  });

  final String rotulo;
  final IconData icone;
  final VoidCallback? aoTocar;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: rotulo,
      button: true,
      excludeSemantics: true,
      onTap: aoTocar,
      child: GestureDetector(
        onTap: aoTocar,
        child: Container(
          width: tamanho,
          height: tamanho,
          decoration: BoxDecoration(
            color: Tema.madeira,
            shape: BoxShape.circle,
            border: Border.all(color: Tema.madeiraEscura, width: 2.5),
            boxShadow: const [
              BoxShadow(color: Tema.madeiraEscura, offset: Offset(0, 3)),
            ],
          ),
          child: Icon(icone, color: Tema.creme, size: tamanho * 0.56),
        ),
      ),
    );
  }
}

/// Plaquinha de madeira com ícone e número (laranjas, dicas, sequência).
class Contador extends StatelessWidget {
  const Contador({
    super.key,
    required this.rotulo,
    required this.icone,
    required this.valor,
  });

  final String rotulo;
  final Widget icone;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: rotulo,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(6, 4, 12, 4),
        decoration: BoxDecoration(
          color: Tema.creme.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Tema.madeiraClara, width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: 26, height: 26, child: icone),
            const SizedBox(width: 6),
            Text(valor, style: Tema.titulo(18)),
          ],
        ),
      ),
    );
  }
}

/// Fileira de 3 estrelas.
class Estrelas extends StatelessWidget {
  const Estrelas({super.key, required this.qtd, this.tamanho = 18});
  final int qtd;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Icon(
            i < qtd ? Icons.star_rounded : Icons.star_outline_rounded,
            size: tamanho,
            color: i < qtd ? Tema.ouro : Tema.madeiraClara,
            shadows: i < qtd
                ? const [
                    Shadow(color: Tema.laranjaEscura, offset: Offset(0, 1)),
                  ]
                : null,
          ),
      ],
    );
  }
}

/// Painel de madeira clara para cartões.
class Painel extends StatelessWidget {
  const Painel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Tema.creme,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Tema.madeira, width: 3),
        boxShadow: const [
          BoxShadow(color: Tema.madeiraEscura, offset: Offset(0, 4)),
        ],
      ),
      child: child,
    );
  }
}

/// Barra de topo comum: voltar + título.
class BarraDeTopo extends StatelessWidget {
  const BarraDeTopo({super.key, required this.titulo, this.direita});
  final String titulo;
  final Widget? direita;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        children: [
          BotaoRedondo(
            rotulo: tr('Voltar'),
            icone: Icons.arrow_back_rounded,
            aoTocar: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              titulo,
              style: Tema.titulo(26),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ?direita,
        ],
      ),
    );
  }
}

/// Largura máxima do conteúdo em telas largas.
class Centralizado extends StatelessWidget {
  const Centralizado({super.key, required this.child, this.maximo = 520});
  final Widget child;
  final double maximo;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maximo),
      child: child,
    ),
  );
}

/// Texto sublinhado que abre um link (termos, privacidade...).
class LinkDeTexto extends StatelessWidget {
  const LinkDeTexto({super.key, required this.texto, required this.aoTocar});
  final String texto;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: texto,
      link: true,
      excludeSemantics: true,
      onTap: aoTocar,
      child: GestureDetector(
        onTap: aoTocar,
        child: Text(
          texto,
          style: Tema.texto(
            13,
            cor: Tema.turquesaEscura,
          ).copyWith(decoration: TextDecoration.underline),
        ),
      ),
    );
  }
}
