import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// O projeto do CapiFind! no Firebase (só as estatísticas), com um app por
/// plataforma. Os valores saem do `google-services.json` (Android) e do
/// `GoogleService-Info.plist` (iOS), que não entram no repositório: só os
/// valores, aqui. São identificadores, não segredos: vão dentro de qualquer
/// app publicado.
///
/// **Vazios, o Firebase fica desligado** e o jogo não mede nada. Para
/// ligar, siga docs/estatisticas.md (os valores do Android também vão em
/// `android/app/src/main/res/values/firebase.xml`).
abstract final class FirebaseConfig {
  /// "Número do projeto" (`project_number` / `GCM_SENDER_ID`).
  static const _numero = '';

  /// "ID do projeto" (`project_id` / `PROJECT_ID`).
  static const _projeto = '';

  static const android = FirebaseOptions(
    // `current_key`
    apiKey: '',
    // `mobilesdk_app_id`
    appId: '',
    messagingSenderId: _numero,
    projectId: _projeto,
  );

  static const ios = FirebaseOptions(
    // `API_KEY`
    apiKey: '',
    // `GOOGLE_APP_ID`
    appId: '',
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
