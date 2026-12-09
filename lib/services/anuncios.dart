import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/idioma.dart';
import '../ui/tema.dart';

/// Regras de quando um anúncio pode aparecer. Pura: o tempo entra por
/// parâmetro, então dá para testar sem relógio de verdade.
///
/// * Sem banner, e nada durante a partida.
/// * Intersticial só entre fases, nunca antes da fase 6 concluída.
/// * Nada nos primeiros 5 minutos da sessão.
/// * Pelo menos 6 minutos entre anúncios de tela cheia (o premiado,
///   que o jogador pede, também zera esse relógio).
/// * Nunca para quem comprou "sem anúncios" ou é do clube.
class PoliticaDeAnuncios {
  PoliticaDeAnuncios({required this.inicioDaSessao});

  static const faseMinima = 6;
  static const carenciaDaSessao = Duration(minutes: 5);
  static const intervaloMinimo = Duration(minutes: 6);

  final DateTime inicioDaSessao;
  DateTime? ultimoTelaCheia;

  bool podeMostrarIntersticial({
    required int faseConcluida,
    required DateTime agora,
    required bool semAnuncios,
    required bool clube,
    bool emPartida = false,
  }) {
    if (semAnuncios || clube || emPartida) return false;
    if (faseConcluida < faseMinima) return false;
    if (agora.difference(inicioDaSessao) < carenciaDaSessao) return false;
    final ultimo = ultimoTelaCheia;
    if (ultimo != null && agora.difference(ultimo) < intervaloMinimo) {
      return false;
    }
    return true;
  }

  /// Chamar sempre que um anúncio de tela cheia (intersticial ou premiado)
  /// terminar de aparecer.
  void registrarTelaCheia(DateTime agora) => ultimoTelaCheia = agora;
}

/// Serviço de anúncios usado pelas telas.
abstract class ServicoDeAnuncios {
  /// Anúncio premiado pedido pelo jogador. true = assistiu até o fim
  /// e ganha a recompensa. [premio] só descreve a recompensa ao jogador
  /// (já no idioma do jogo; sem ele, "1 dica").
  Future<bool> mostrarPremiado({String? premio});

  /// Mostra um intersticial se a política deixar. Chamado só entre fases,
  /// depois do toque em "Próxima fase".
  Future<void> talvezMostrarIntersticial(int faseConcluida);
}

/// Implementação do protótipo: um diálogo de tela cheia que finge ser
/// um anúncio.
///
/// Para a versão de verdade, troque esta classe por uma que use o pacote
/// `google_mobile_ads`:
/// * [mostrarPremiado] → `RewardedAd.load(...)` e `ad.show(onUserEarnedReward: ...)`;
/// * [talvezMostrarIntersticial] → `InterstitialAd.load(...)` e `ad.show()`,
///   sempre depois de consultar a mesma [PoliticaDeAnuncios].
/// Os IDs de bloco de anúncio e o `MobileAds.instance.initialize()` entram
/// no `main.dart`.
class AnunciosSimulados implements ServicoDeAnuncios {
  AnunciosSimulados({
    required this.navegador,
    required this.politica,
    required this.livreDeAnuncios,
    this.relogio = DateTime.now,
  });

  final GlobalKey<NavigatorState> navegador;
  final PoliticaDeAnuncios politica;

  /// (semAnuncios, clube) no momento da consulta.
  final ({bool semAnuncios, bool clube}) Function() livreDeAnuncios;
  final DateTime Function() relogio;

  @override
  Future<bool> mostrarPremiado({String? premio}) async {
    final ok = await _mostrar(premiado: true, premio: premio ?? tr('1 dica'));
    politica.registrarTelaCheia(relogio());
    return ok;
  }

  @override
  Future<void> talvezMostrarIntersticial(int faseConcluida) async {
    final livre = livreDeAnuncios();
    final pode = politica.podeMostrarIntersticial(
      faseConcluida: faseConcluida,
      agora: relogio(),
      semAnuncios: livre.semAnuncios,
      clube: livre.clube,
    );
    if (!pode) return;
    await _mostrar(premiado: false);
    politica.registrarTelaCheia(relogio());
  }

  Future<bool> _mostrar({required bool premiado, String premio = ''}) async {
    final ctx = navegador.currentContext;
    if (ctx == null) return false;
    final r = await showGeneralDialog<bool>(
      context: ctx,
      barrierDismissible: false,
      barrierColor: Colors.black87,
      pageBuilder: (_, _, _) =>
          _AnuncioSimulado(premiado: premiado, premio: premio),
    );
    return r ?? false;
  }
}

class _AnuncioSimulado extends StatefulWidget {
  const _AnuncioSimulado({required this.premiado, required this.premio});
  final bool premiado;
  final String premio;

  @override
  State<_AnuncioSimulado> createState() => _AnuncioSimuladoState();
}

class _AnuncioSimuladoState extends State<_AnuncioSimulado> {
  int _restante = 3;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _restante--);
      if (_restante <= 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pronto = _restante <= 0;
    return Material(
      color: const Color(0xFF2B2B33),
      child: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.tv, color: Colors.white54, size: 72),
                  const SizedBox(height: 16),
                  Text(
                    tr('Anúncio (simulado)'),
                    style: Tema.titulo(28, cor: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.premiado
                        ? tr('Assista até o fim para ganhar {premio}.', {
                            'premio': widget.premio,
                          })
                        : tr('Aqui entraria um anúncio entre as fases.'),
                    style: Tema.texto(16, cor: Colors.white70),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    pronto ? tr('Pronto!') : '$_restante',
                    style: Tema.titulo(40, cor: Colors.white),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Semantics(
                label: tr('Fechar anúncio'),
                button: true,
                enabled: pronto,
                child: IconButton(
                  iconSize: 36,
                  color: pronto ? Colors.white : Colors.white24,
                  onPressed: pronto
                      ? () => Navigator.of(context).pop(widget.premiado)
                      : null,
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
