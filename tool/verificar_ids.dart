// Confere, antes de publicar, que os IDs do AdMob são os de produção.
//
//   dart run tool/verificar_ids.dart
//
// Sai com erro (código 1) listando cada marcador `TODO_...` ou ID de teste
// do Google que sobrou em:
//   * lib/services/config_anuncios.dart  (blocos premiado e intersticial);
//   * android/app/src/main/AndroidManifest.xml  (ID do app Android);
//   * ios/Runner/Info.plist  (ID do app iOS).
// Também confere que web/app-ads.txt tem a linha do editor. Não roda no CI
// (o CI compila com os marcadores); é para rodar à mão antes de enviar uma
// versão de produção. Passo a passo em docs/admob.md.
import 'dart:io';

/// Editor (publisher) da conta AdMob.
const editor = 'ca-app-pub-2477171262502738';

/// Editor dos IDs de teste do Google.
const editorDeTeste = 'ca-app-pub-3940256099942544';

final _idAdMob = RegExp(r'ca-app-pub-[0-9]+[~/][A-Za-z0-9_]+');

/// O que ainda falta, uma linha por pendência (vazio = pronto). [raiz] é a
/// pasta do projeto.
List<String> pendencias(String raiz) {
  final out = <String>[];
  String? ler(String caminho) {
    final f = File('$raiz/$caminho');
    if (!f.existsSync()) {
      out.add('$caminho: arquivo não encontrado');
      return null;
    }
    return f.readAsStringSync();
  }

  void conferir(String caminho, String nome, String? valor) {
    if (valor == null) {
      out.add('$caminho: $nome não encontrado');
    } else if (valor.contains('TODO')) {
      out.add('$caminho: $nome ainda é o marcador "$valor"');
    } else if (valor.startsWith(editorDeTeste)) {
      out.add('$caminho: $nome ainda é o ID de teste do Google "$valor"');
    } else if (!valor.startsWith(editor)) {
      out.add('$caminho: $nome "$valor" não é do editor $editor');
    }
  }

  // Blocos de anúncio (as constantes de produção do Dart).
  const config = 'lib/services/config_anuncios.dart';
  final dart = ler(config);
  if (dart != null) {
    for (final nome in [
      'premiadoAndroid',
      'intersticialAndroid',
      'premiadoIos',
      'intersticialIos',
    ]) {
      final m = RegExp('static const $nome\\s*=\\s*\'([^\']*)\'')
          .firstMatch(dart);
      conferir(config, nome, m?.group(1)?.replaceAll(r'$editor', editor));
    }
  }

  // ID do app Android.
  const manifesto = 'android/app/src/main/AndroidManifest.xml';
  final xml = ler(manifesto);
  if (xml != null) {
    final m = RegExp(
      r'android:name="com\.google\.android\.gms\.ads\.APPLICATION_ID"\s+'
      r'android:value="([^"]*)"',
    ).firstMatch(xml);
    conferir(manifesto, 'ID do app Android', m?.group(1));
  }

  // ID do app iOS.
  const plist = 'ios/Runner/Info.plist';
  final ios = ler(plist);
  if (ios != null) {
    final m = RegExp(
      r'<key>GADApplicationIdentifier</key>\s*<string>([^<]*)</string>',
    ).firstMatch(ios);
    conferir(plist, 'ID do app iOS', m?.group(1));
  }

  // app-ads.txt do site.
  const appAds = 'web/app-ads.txt';
  final txt = ler(appAds);
  if (txt != null &&
      !txt.contains('google.com, pub-${editor.split('-').last}, DIRECT')) {
    out.add('$appAds: falta a linha do Google para o editor');
  }

  // Nenhum ID de teste esquecido em outro lugar do código.
  for (final f in Directory('$raiz/lib').listSync(recursive: true)) {
    if (f is! File || !f.path.endsWith('.dart')) continue;
    if (f.path.replaceAll(r'\', '/').endsWith(config)) continue;
    for (final m in _idAdMob.allMatches(f.readAsStringSync())) {
      if (m[0]!.startsWith(editorDeTeste)) {
        out.add('${f.path}: ID de teste do Google "${m[0]}"');
      }
    }
  }
  return out;
}

void main(List<String> args) {
  final raiz = args.isEmpty ? Directory.current.path : args.first;
  final falta = pendencias(raiz);
  if (falta.isEmpty) {
    stdout.writeln('IDs do AdMob prontos para produção.');
    return;
  }
  stderr.writeln('Ainda não dá para publicar. Falta trocar:');
  for (final f in falta) {
    stderr.writeln('  - $f');
  }
  stderr.writeln('Passo a passo: docs/admob.md');
  exitCode = 1;
}
