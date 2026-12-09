import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'l10n/idioma.dart';
import 'screens/inicio.dart';
import 'servicos.dart';
import 'services/anuncios.dart';
import 'services/loja.dart';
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

  // Protótipo: anúncios e loja simulados. Na versão real, inicialize aqui
  // o google_mobile_ads (MobileAds.instance.initialize()) e a loja, e troque
  // AnunciosSimulados / LojaSimulada pelas implementações de verdade.
  final anuncios = AnunciosSimulados(
    navegador: navegador,
    politica: PoliticaDeAnuncios(inicioDaSessao: DateTime.now()),
    livreDeAnuncios: () =>
        (semAnuncios: progresso.semAnuncios, clube: progresso.clube),
  );
  final loja = LojaSimulada(navegador: navegador, progresso: progresso);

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
