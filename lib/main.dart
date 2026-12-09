import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'l10n/idioma.dart';
import 'screens/inicio.dart';
import 'servicos.dart';
import 'services/admob.dart';
import 'services/anuncios.dart';
import 'services/loja.dart';
import 'services/loja_plataforma.dart';
import 'services/progresso.dart';
import 'ui/tema.dart';

/// Ligado com `--dart-define=TESTE=true`: força a árvore de acessibilidade
/// para os testes automáticos (Playwright) acharem os rótulos.
const bool modoTeste = bool.fromEnvironment('TESTE');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (modoTeste) SemanticsBinding.instance.ensureSemantics();

  final fases = await Fases.carregar();
  final progresso = await Progresso.carregar(
    totalDeFases: fases.campanha.length,
  );
  if (modoTeste) {
    // Os testes do navegador rodam em português, a não ser que o endereço
    // peça outro idioma (`?lang=en`, `?lang=es`).
    Lingua.aparelho = () => Uri.base.queryParameters['lang'] ?? 'pt';
  }
  Lingua.atual.value = escolherIdioma(progresso.idioma);
  final navegador = GlobalKey<NavigatorState>();

  final anuncios = criarAnuncios(navegador: navegador, progresso: progresso);
  final loja = criarLoja(navegador: navegador, progresso: progresso);

  runApp(
    CapiTermasApp(
      servicos: Servicos(
        fases: fases,
        progresso: progresso,
        anuncios: anuncios,
        loja: loja,
        navegador: navegador,
      ),
    ),
  );
  // Depois do primeiro quadro: o consentimento (UMP) aparece por cima do
  // jogo, e só depois dele algum anúncio é pedido.
  unawaited(anuncios.iniciar());
  unawaited(loja.iniciar());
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
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    Lingua.atual.removeListener(_trocouIdioma);
    super.dispose();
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
      child: MaterialApp(
        title: 'CapiTermas',
        debugShowCheckedModeBanner: false,
        navigatorKey: servicos.navegador,
        theme: Tema.dados,
        home: const TelaInicio(),
      ),
    );
  }
}
