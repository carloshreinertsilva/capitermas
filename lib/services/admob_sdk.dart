import 'dart:async';
import 'dart:io';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'anuncios.dart';
import 'config_anuncios.dart';

EntregaDeAnuncios? criarEntregaAdMob() =>
    Platform.isAndroid || Platform.isIOS ? EntregaAdMob() : null;

/// As estatísticas de uso só são medidas onde a mensagem de consentimento
/// do Google não é exigida (como a medição de campanhas do CapiBlocks).
/// Onde ela é exigida (Espaço Econômico Europeu, Reino Unido, Suíça...), ou
/// enquanto o UMP não respondeu, nada é medido: o jogo não tem uma chave
/// de estatísticas para a pessoa escolher.
bool medicaoPermitidaCom(ConsentStatus status) =>
    status == ConsentStatus.notRequired;

/// Anúncios do Google AdMob (como no CapiBlocks).
///
/// Primeiro a mensagem de consentimento do Google (UMP): onde a lei exige
/// (Espaço Econômico Europeu, Reino Unido, Suíça, estados dos EUA com lei de
/// privacidade), ela pergunta; no iPhone, se a mensagem de IDFA estiver
/// ligada no AdMob, é ela que mostra o pedido de rastreamento da Apple
/// (ATT). Nenhum anúncio é pedido antes de o UMP dizer que pode
/// (`canRequestAds`). Depois, mantém um premiado e um intersticial
/// carregados.
class EntregaAdMob implements EntregaDeAnuncios {
  /// Anúncios carregados vencem em uma hora; os mais velhos são trocados.
  static const _validade = Duration(minutes: 55);

  bool _podePedir = false;
  bool _sdkIniciado = false;
  bool _opcoesDePrivacidade = false;
  bool _medicaoPermitida = false;

  RewardedAd? _premiado;
  DateTime? _premiadoEm;
  Completer<void>? _carregandoPremiado;

  InterstitialAd? _intersticial;
  DateTime? _intersticialEm;
  bool _carregandoIntersticial = false;

  @override
  bool get opcoesDePrivacidade => _opcoesDePrivacidade;

  @override
  bool get medicaoPermitida => _medicaoPermitida;

  @override
  Future<void> iniciar() async {
    if (!ConfigDeAnuncios.ativo) return;
    // O consentimento de uma sessão anterior fica guardado: com ele, os
    // anúncios já podem carregar enquanto a informação se atualiza.
    await _depoisDoConsentimento();
    final pronto = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired((_) {
        if (!pronto.isCompleted) pronto.complete();
      }),
      (_) {
        if (!pronto.isCompleted) pronto.complete();
      },
    );
    await pronto.future;
    await _depoisDoConsentimento();
  }

  Future<void> _depoisDoConsentimento() async {
    final info = ConsentInformation.instance;
    _opcoesDePrivacidade =
        await info.getPrivacyOptionsRequirementStatus() ==
        PrivacyOptionsRequirementStatus.required;
    _medicaoPermitida = medicaoPermitidaCom(await info.getConsentStatus());
    _podePedir = await info.canRequestAds();
    if (!_podePedir) return;
    if (!_sdkIniciado) {
      _sdkIniciado = true;
      // Público de 13 anos ou mais (não é app infantil): só anúncios
      // adequados ao público geral, como no CapiBlocks.
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(maxAdContentRating: MaxAdContentRating.pg),
      );
      await MobileAds.instance.initialize();
    }
    _carregarPremiado();
    _carregarIntersticial();
  }

  @override
  Future<void> mostrarOpcoesDePrivacidade() async {
    final feito = Completer<void>();
    await ConsentForm.showPrivacyOptionsForm((_) {
      if (!feito.isCompleted) feito.complete();
    });
    await feito.future;
    await _depoisDoConsentimento();
  }

  static bool _novo(DateTime? em) =>
      em != null && DateTime.now().difference(em) < _validade;

  @override
  bool get premiadoPronto => _premiado != null && _novo(_premiadoEm);

  void _carregarPremiado() {
    if (!_podePedir || _carregandoPremiado != null) return;
    if (_premiado != null) {
      if (_novo(_premiadoEm)) return;
      _premiado!.dispose();
      _premiado = null;
    }
    final carregando = _carregandoPremiado = Completer<void>();
    RewardedAd.load(
      adUnitId: ConfigDeAnuncios.premiado,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _premiado = ad;
          _premiadoEm = DateTime.now();
          _carregandoPremiado = null;
          carregando.complete();
        },
        onAdFailedToLoad: (_) {
          _carregandoPremiado = null;
          carregando.complete();
        },
      ),
    );
  }

  @override
  Future<void> esperarPremiado(Duration limite) async {
    _carregarPremiado();
    final carregando = _carregandoPremiado;
    if (carregando == null) return;
    await carregando.future.timeout(limite, onTimeout: () {});
  }

  @override
  Future<ResultadoDoPremiado> mostrarPremiado() async {
    final ad = _premiado;
    if (ad == null) return ResultadoDoPremiado.falhou;
    _premiado = null;
    var assistiu = false;
    final fim = Completer<ResultadoDoPremiado>();
    void terminar(RewardedAd ad, ResultadoDoPremiado r) {
      ad.dispose();
      if (!fim.isCompleted) fim.complete(r);
      _carregarPremiado();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) => terminar(
        ad,
        assistiu ? ResultadoDoPremiado.assistiu : ResultadoDoPremiado.fechou,
      ),
      onAdFailedToShowFullScreenContent: (ad, _) =>
          terminar(ad, ResultadoDoPremiado.falhou),
    );
    await ad.show(onUserEarnedReward: (_, _) => assistiu = true);
    return fim.future;
  }

  void _carregarIntersticial() {
    if (!_podePedir || _carregandoIntersticial) return;
    if (_intersticial != null) {
      if (_novo(_intersticialEm)) return;
      _intersticial!.dispose();
      _intersticial = null;
    }
    _carregandoIntersticial = true;
    InterstitialAd.load(
      adUnitId: ConfigDeAnuncios.intersticial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _intersticial = ad;
          _intersticialEm = DateTime.now();
          _carregandoIntersticial = false;
        },
        onAdFailedToLoad: (_) => _carregandoIntersticial = false,
      ),
    );
  }

  @override
  Future<bool> mostrarIntersticial() async {
    final ad = _intersticial;
    if (ad == null || !_novo(_intersticialEm)) {
      // Não está pronto: pula este, sem fazer o jogador esperar.
      _carregarIntersticial();
      return false;
    }
    _intersticial = null;
    final fim = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!fim.isCompleted) fim.complete(true);
        _carregarIntersticial();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        if (!fim.isCompleted) fim.complete(false);
        _carregarIntersticial();
      },
    );
    await ad.show();
    return fim.future;
  }
}
