import 'package:flutter/foundation.dart';

/// IDs do Google AdMob, num lugar só (os blocos de anúncio). Os IDs do
/// **app** ficam onde o SDK os lê, um lugar cada:
///
/// * Android: `android/app/src/main/AndroidManifest.xml`
///   (`com.google.android.gms.ads.APPLICATION_ID`);
/// * iPhone: `ios/Runner/Info.plist` (`GADApplicationIdentifier`).
///
/// Os IDs de app e os blocos de produção abaixo são os do CapiFind! no
/// AdMob. Antes de publicar, rode `dart run tool/verificar_ids.dart`: ele
/// falha se sobrar marcador ou ID de teste. Passo a passo em
/// `docs/admob.md`.
///
/// Compilações de depuração, e as feitas com
/// `--dart-define=ADMOB_TESTE=true`, usam os blocos de teste do Google
/// (anúncios com o selo "Test Ad", que nunca contam como tráfego inválido).
abstract final class ConfigDeAnuncios {
  /// Editor (publisher) da conta AdMob da CHS TECH.
  static const editor = 'ca-app-pub-2477171262502738';

  // Blocos de produção, criados no console do AdMob (docs/admob.md).
  static const premiadoAndroid = '$editor/8855757546';
  static const intersticialAndroid = '$editor/4916512536';
  static const premiadoIos = '$editor/8400461976';
  static const intersticialIos = '$editor/9570073417';

  // Blocos de teste oficiais do Google.
  static const testePremiadoAndroid = 'ca-app-pub-3940256099942544/5224354917';
  static const testeIntersticialAndroid =
      'ca-app-pub-3940256099942544/1033173712';
  static const testePremiadoIos = 'ca-app-pub-3940256099942544/1712485313';
  static const testeIntersticialIos = 'ca-app-pub-3940256099942544/4411468910';

  static const forcarTeste = bool.fromEnvironment('ADMOB_TESTE');

  /// Anúncios de teste: depuração ou `ADMOB_TESTE=true`.
  static bool get usarTeste => kDebugMode || forcarTeste;

  static bool get _ios => defaultTargetPlatform == TargetPlatform.iOS;

  /// Um ID ainda por criar no console.
  static bool marcador(String id) => id.contains('TODO');

  static String get _premiadoProducao => _ios ? premiadoIos : premiadoAndroid;
  static String get _intersticialProducao =>
      _ios ? intersticialIos : intersticialAndroid;

  /// Há blocos para pedir anúncios. Numa compilação de lançamento com
  /// marcador, nenhum anúncio é pedido (o premiado avisa que não há vídeo);
  /// a verificação de `tool/verificar_ids.dart` impede publicar assim.
  static bool get ativo =>
      usarTeste ||
      (!marcador(_premiadoProducao) && !marcador(_intersticialProducao));

  static String get premiado => usarTeste
      ? (_ios ? testePremiadoIos : testePremiadoAndroid)
      : _premiadoProducao;

  static String get intersticial => usarTeste
      ? (_ios ? testeIntersticialIos : testeIntersticialAndroid)
      : _intersticialProducao;
}
