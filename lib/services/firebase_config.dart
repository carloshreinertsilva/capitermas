import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// O projeto do CapiFind! no Firebase (só as estatísticas), com um app por
/// plataforma. Os valores saem do `google-services.json` (Android) e do
/// `GoogleService-Info.plist` (iOS), que não entram no repositório: só os
/// valores, aqui. São identificadores, não segredos: vão dentro de qualquer
/// app publicado.
///
/// Os do Android também estão em
/// `android/app/src/main/res/values/firebase.xml`: mudou um, mude o outro.
/// **Vazios, o Firebase fica desligado** e o jogo não mede nada.
abstract final class FirebaseConfig {
  /// "Número do projeto" (`project_number` / `GCM_SENDER_ID`).
  static const _numero = '50851959205';

  /// "ID do projeto" (`project_id` / `PROJECT_ID`).
  static const _projeto = 'capifind';

  static const android = FirebaseOptions(
    // `current_key`
    apiKey: 'AIzaSyBSLb4dxt01PJwtjQPPQz1-IkUDWMz7uTY',
    // `mobilesdk_app_id`
    appId: '1:50851959205:android:9a5ef70e0f063f608b984c',
    messagingSenderId: _numero,
    projectId: _projeto,
  );

  static const ios = FirebaseOptions(
    // `API_KEY`
    apiKey: 'AIzaSyBWOCe7sprhJgk6Ow1CM2QF6TWVlFLu-qo',
    // `GOOGLE_APP_ID`
    appId: '1:50851959205:ios:66a25d25d3c5020b8b984c',
    messagingSenderId: _numero,
    projectId: _projeto,
    iosBundleId: 'com.capifind.app',
  );

  /// O app desta plataforma, ou nulo onde não há (ou ainda não foi
  /// configurado).
  static FirebaseOptions? get atual =>
      configurado(switch (defaultTargetPlatform) {
        TargetPlatform.android => android,
        TargetPlatform.iOS => ios,
        _ => null,
      });

  /// [o], se estiver preenchido.
  static FirebaseOptions? configurado(FirebaseOptions? o) =>
      o == null || o.appId.isEmpty || o.apiKey.isEmpty ? null : o;
}
