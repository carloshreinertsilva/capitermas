import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/idioma.dart';
import '../ui/tema.dart';
import 'estatisticas.dart';

/// Regras de quando um anúncio pode aparecer. Pura: o tempo entra por
/// parâmetro, então dá para testar sem relógio de verdade.
///
/// * Sem banner, e nada durante a partida por iniciativa do jogo.
/// * O premiado, que o próprio jogador pede (dica, lupa, ajudas,
///   liberar o "marcar automático" na fase), pode aparecer durante a partida.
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

/// Quanto um anúncio rendeu, segundo o AdMob (`onPaidEvent`): vira o
/// evento `ad_revenue` (docs/estatisticas.md). [micros] é o valor em
/// milionésimos de [moeda]; [formato] é `recompensado` ou `intersticial`;
/// [precisao] é a do AdMob (`estimated`, `precise`...).
void registrarReceitaDeAnuncio({
  required double micros,
  required String moeda,
  required String formato,
  required String precisao,
}) {
  if (micros < 0 || moeda.isEmpty) return;
  Estatisticas.evento('ad_revenue', {
    'value': micros / 1000000,
    'currency': moeda,
    'formato': formato,
    'precisao': precisao,
  });
}

/// Serviço de anúncios usado pelas telas.
abstract class ServicoDeAnuncios {
  /// Avisado quando um anúncio de tela cheia abre (true) e fecha (false):
  /// a música abaixa e pausa enquanto isso (veja services/audio.dart).
  void Function(bool aberto)? aoTelaCheia;

  /// Roda [mostrar] avisando [aoTelaCheia] antes e depois.
  @protected
  Future<T> emTelaCheia<T>(Future<T> Function() mostrar) async {
    aoTelaCheia?.call(true);
    try {
      return await mostrar();
    } finally {
      aoTelaCheia?.call(false);
    }
  }

  /// Existem vídeos premiados de verdade. Sem eles (site de demonstração),
  /// as telas não prometem "ver anúncio": a recompensa vem direto.
  bool get temVideos => true;

  /// As configurações precisam oferecer "Opções de privacidade" (o
  /// consentimento de anúncios, onde a lei exige).
  bool get opcoesDePrivacidade => false;

  /// Prepara os anúncios depois que o app abre: consentimento, SDK e os
  /// primeiros anúncios pré-carregados.
  Future<void> iniciar() async {}

  /// Mostra de novo o formulário de consentimento.
  Future<void> mostrarOpcoesDePrivacidade() async {}

  /// Anúncio premiado pedido pelo jogador. true = assistiu até o fim
  /// e ganha a recompensa. [premio] só descreve a recompensa ao jogador
  /// (já no idioma do jogo; sem ele, "1 dica").
  Future<bool> mostrarPremiado({String? premio});

  /// Mostra um intersticial se a política deixar. Chamado só entre fases,
  /// depois do toque em "Próxima fase".
  Future<void> talvezMostrarIntersticial(int faseConcluida);
}

/// Site de demonstração (web, lançamento): não há AdMob. Nenhum
/// intersticial; a recompensa do premiado vem sem anúncio, e as telas
/// trocam "Ver anúncio" por um botão simples ([temVideos] é false).
class AnunciosDesligados extends ServicoDeAnuncios {
  @override
  bool get temVideos => false;

  @override
  Future<bool> mostrarPremiado({String? premio}) async => true;

  @override
  Future<void> talvezMostrarIntersticial(int faseConcluida) async {}
}

/// O que aconteceu com um premiado que chegou a ser pedido ao SDK.
enum ResultadoDoPremiado {
  /// Assistiu até o fim: ganha a recompensa.
  assistiu,

  /// Apareceu, mas foi fechado antes do fim.
  fechou,

  /// Não apareceu (falhou ao abrir).
  falhou,
}

/// A entrega dos anúncios pelo SDK (AdMob em `admob.dart`; uma falsa nos
/// testes). Só sabe carregar e mostrar: quem decide quando é
/// [AnunciosReais], com a [PoliticaDeAnuncios].
abstract class EntregaDeAnuncios {
  /// Consentimento (UMP) e, se ele deixar, o SDK e o pré-carregamento.
  Future<void> iniciar();

  bool get opcoesDePrivacidade;
  Future<void> mostrarOpcoesDePrivacidade();

  /// Há um premiado carregado e dentro da validade.
  bool get premiadoPronto;

  /// Pede um premiado (se não houver um a caminho) e espera até [limite].
  Future<void> esperarPremiado(Duration limite);

  Future<ResultadoDoPremiado> mostrarPremiado();

  /// Há um intersticial carregado e dentro da validade.
  bool get intersticialPronto;

  /// true = o intersticial apareceu. Sem um carregado, não espera: só
  /// pede outro para a próxima vez e devolve false.
  Future<bool> mostrarIntersticial();
}

/// Anúncios de verdade: a [PoliticaDeAnuncios] decide, a [entrega] mostra.
class AnunciosReais extends ServicoDeAnuncios {
  AnunciosReais({
    required this.entrega,
    required this.navegador,
    required this.politica,
    required this.livreDeAnuncios,
    this.relogio = DateTime.now,
    this.esperaDoVideo = const Duration(seconds: 8),
  });

  final EntregaDeAnuncios entrega;
  final GlobalKey<NavigatorState> navegador;
  final PoliticaDeAnuncios politica;

  /// (semAnuncios, clube) no momento da consulta.
  final ({bool semAnuncios, bool clube}) Function() livreDeAnuncios;
  final DateTime Function() relogio;

  /// Quanto o jogador espera por um vídeo que ainda está carregando.
  final Duration esperaDoVideo;

  @override
  bool get opcoesDePrivacidade => entrega.opcoesDePrivacidade;

  @override
  Future<void> iniciar() => entrega.iniciar();

  @override
  Future<void> mostrarOpcoesDePrivacidade() =>
      entrega.mostrarOpcoesDePrivacidade();

  @override
  Future<bool> mostrarPremiado({String? premio}) async {
    if (!entrega.premiadoPronto) {
      await _comEspera(entrega.esperarPremiado(esperaDoVideo));
    }
    if (!entrega.premiadoPronto) {
      _semVideo();
      return false;
    }
    final r = await emTelaCheia(entrega.mostrarPremiado);
    if (r == ResultadoDoPremiado.falhou) {
      _semVideo();
      return false;
    }
    politica.registrarTelaCheia(relogio());
    return r == ResultadoDoPremiado.assistiu;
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
    // Sem anúncio pronto (rede, sem preenchimento): simplesmente não aparece,
    // e a entrega só pede outro para a próxima vez. Nada abre em tela cheia,
    // então a música nem é avisada: pausar e retomar no mesmo instante a
    // deixava muda pelo resto da fase.
    if (!entrega.intersticialPronto) {
      await entrega.mostrarIntersticial();
      return;
    }
    if (await emTelaCheia(entrega.mostrarIntersticial)) {
      Estatisticas.evento('interstitial_ad');
      politica.registrarTelaCheia(relogio());
    }
  }

  /// Uma rodinha sobre o jogo enquanto o vídeo termina de carregar.
  Future<void> _comEspera(Future<void> carregando) async {
    final ctx = navegador.currentContext;
    if (ctx == null) {
      await carregando;
      return;
    }
    final nav = navegador.currentState!;
    var aberto = true;
    unawaited(
      showDialog<void>(
        context: ctx,
        barrierDismissible: false,
        builder: (_) => Center(
          child: Semantics(
            label: tr('Carregando vídeo'),
            child: const CircularProgressIndicator(color: Colors.white),
          ),
        ),
      ).whenComplete(() => aberto = false),
    );
    await carregando;
    if (aberto) nav.pop();
  }

  void _semVideo() {
    final ctx = navegador.currentContext;
    if (ctx == null) return;
    ScaffoldMessenger.maybeOf(ctx)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            tr('Nenhum vídeo disponível agora. Tente de novo daqui a pouco.'),
            style: Tema.texto(16, cor: Colors.white),
          ),
          backgroundColor: Tema.madeiraEscura,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

/// Anúncio de mentira: um diálogo de tela cheia que finge ser um anúncio.
/// Usado nos testes e na web em depuração (e nos testes do navegador).
class AnunciosSimulados extends ServicoDeAnuncios {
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
    Estatisticas.evento('interstitial_ad');
    politica.registrarTelaCheia(relogio());
  }

  Future<bool> _mostrar({required bool premiado, String premio = ''}) async {
    final ctx = navegador.currentContext;
    if (ctx == null) return false;
    final r = await emTelaCheia(
      () => showGeneralDialog<bool>(
        context: ctx,
        barrierDismissible: false,
        barrierColor: Colors.black87,
        pageBuilder: (_, _, _) =>
            _AnuncioSimulado(premiado: premiado, premio: premio),
      ),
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
