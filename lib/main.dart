import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'l10n/idioma.dart';
import 'screens/carregamento.dart';
import 'screens/inicio.dart';
import 'servicos.dart';
import 'services/admob.dart';
import 'services/anuncios.dart';
import 'services/audio.dart';
import 'services/estatisticas.dart';
import 'services/loja.dart';
import 'services/loja_plataforma.dart';
import 'services/progresso.dart';
import 'ui/tema.dart';

/// Ligado com `--dart-define=TESTE=true`: força a árvore de acessibilidade
/// para os testes automáticos (Playwright) acharem os rótulos.
const bool modoTeste = bool.fromEnvironment('TESTE');

Future<void> main() async {
  final relogio = Stopwatch()..start();
  WidgetsFlutterBinding.ensureInitialized();
  if (modoTeste) {
    SemanticsBinding.instance.ensureSemantics();
    // Os testes do navegador rodam em português, a não ser que o endereço
    // peça outro idioma (`?lang=en`, `?lang=es`).
    Lingua.aparelho = () => Uri.base.queryParameters['lang'] ?? 'pt';
  }
  // A tela de carregamento já fala o idioma do aparelho; o salvo vem logo
  // depois, com o progresso.
  Lingua.atual.value = escolherIdioma(idiomaAutomatico);
  runApp(
    AberturaDoJogo(
      carregar: carregarJogo,
      // Depois do primeiro quadro da tela inicial: o consentimento (UMP)
      // aparece por cima do jogo, e só depois dele algum anúncio é pedido.
      aoAbrir: (s) {
        Estatisticas.evento('abertura', {
          'ms': relogio.elapsedMilliseconds,
          'primeira': !s.progresso.viuTutorial('regras'),
        });
        unawaited(abrirAnunciosEEstatisticas(s.anuncios));
        unawaited(s.loja.iniciar());
      },
    ),
  );
}

/// Primeiro o consentimento dos anúncios (UMP); as estatísticas só abrem
/// depois dele, e só medem onde ele não é exigido. O que aconteceu até lá
/// fica na fila de [Estatisticas] e sai, ou é jogado fora, conforme a
/// resposta. Sem o Firebase configurado, nada é medido de qualquer jeito.
Future<void> abrirAnunciosEEstatisticas(
  ServicoDeAnuncios anuncios, {
  Future<DestinoEstatisticas?> Function()? criar,
}) async {
  try {
    await anuncios.iniciar();
  } finally {
    final ligada = anuncios.medicaoPermitida;
    await (criar == null
        ? Estatisticas.iniciar(ligada: ligada)
        : Estatisticas.iniciar(ligada: ligada, criar: criar));
  }
}

/// Carrega as fases e o progresso e monta os serviços (anúncios, loja,
/// áudio). Cada etapa acende uma folhinha da tela de carregamento.
Future<Servicos> carregarJogo(VoidCallback avancar) async {
  final fases = await Fases.carregar();
  avancar();
  final progresso = await Progresso.carregar(
    totalDeFases: fases.campanha.length,
  );
  avancar();
  Lingua.atual.value = escolherIdioma(progresso.idioma);
  final navegador = GlobalKey<NavigatorState>();

  final audio = Audio(progresso: progresso, motor: MotorAudioplayers());
  final anuncios = criarAnuncios(navegador: navegador, progresso: progresso)
    // A música abaixa e pausa enquanto um anúncio ocupa a tela.
    ..aoTelaCheia = audio.emAnuncio;
  final loja = criarLoja(navegador: navegador, progresso: progresso);
  avancar();
  return Servicos(
    fases: fases,
    progresso: progresso,
    anuncios: anuncios,
    loja: loja,
    navegador: navegador,
    audio: audio,
  );
}

/// AdMob no Android e no iPhone. Na web não há AdMob: anúncios
/// desligados, ou o simulado em depuração e nos testes do navegador.
ServicoDeAnuncios criarAnuncios({
  required GlobalKey<NavigatorState> navegador,
  required Progresso progresso,
}) {
  final politica = PoliticaDeAnuncios(inicioDaSessao: DateTime.now());
  ({bool semAnuncios, bool clube}) livre() =>
      (semAnuncios: progresso.semAnuncios, clube: progresso.clube);
  final entrega = criarEntregaAdMob();
  if (entrega != null) {
    return AnunciosReais(
      entrega: entrega,
      navegador: navegador,
      politica: politica,
      livreDeAnuncios: livre,
    );
  }
  if (kDebugMode || modoTeste) {
    return AnunciosSimulados(
      navegador: navegador,
      politica: politica,
      livreDeAnuncios: livre,
    );
  }
  return AnunciosDesligados();
}

/// Google Play / App Store nos celulares. Na web não há loja: os produtos
/// aparecem desabilitados (a loja simulada só em depuração e nos testes do
/// navegador; numa compilação de lançamento nada é entregue sem loja).
ServicoDeLoja criarLoja({
  required GlobalKey<NavigatorState> navegador,
  required Progresso progresso,
}) {
  final loja = criarLojaDasLojas(progresso);
  if (loja != null) return loja;
  if (kDebugMode || modoTeste) {
    return LojaSimulada(navegador: navegador, progresso: progresso);
  }
  return SemLoja();
}

class CapiTermasApp extends StatefulWidget {
  const CapiTermasApp({super.key, required this.servicos});
  final Servicos servicos;

  @override
  State<CapiTermasApp> createState() => _CapiTermasAppState();
}

class _CapiTermasAppState extends State<CapiTermasApp>
    with WidgetsBindingObserver {
  Servicos get servicos => widget.servicos;

  @override
  void initState() {
    super.initState();
    Lingua.atual.addListener(_trocouIdioma);
    WidgetsBinding.instance.addObserver(this);
    // A tela inicial está aparecendo: a música do menu começa junto.
    servicos.audio.comecar();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    Lingua.atual.removeListener(_trocouIdioma);
    super.dispose();
  }

  /// A música pausa com o app em segundo plano e volta com ele.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        servicos.audio.emSegundoPlano(false);
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        servicos.audio.emSegundoPlano(true);
      case AppLifecycleState.inactive:
        break;
    }
  }

  /// No automático, acompanha o idioma do aparelho se ele mudar.
  @override
  void didChangeLocales(List<Locale>? locales) {
    Lingua.atual.value = escolherIdioma(servicos.progresso.idioma);
  }

  /// Idioma novo: redesenha todas as telas abertas (sem perder a pilha de
  /// navegação nem a partida em andamento).
  void _trocouIdioma() {
    if (!mounted) return;
    void marcar(Element e) {
      e.markNeedsBuild();
      e.visitChildren(marcar);
    }

    (context as Element).visitChildren(marcar);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Escopo(
      servicos: servicos,
      // No navegador, o som só pode começar depois do primeiro toque.
      child: Listener(
        onPointerDown: (_) => servicos.audio.liberar(),
        child: MaterialApp(
          title: 'CapiFind!',
          debugShowCheckedModeBanner: false,
          navigatorKey: servicos.navegador,
          theme: Tema.dados,
          home: const TelaInicio(),
        ),
      ),
    );
  }
}
