import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/idioma.dart';
import '../ui/tema.dart';

/// Endereços das páginas legais do jogo (um lugar só para trocar).
abstract final class Links {
  static const termos = 'https://capitermas.vercel.app/termos';
  static const privacidade = 'https://capitermas.vercel.app/privacidade';

  /// Onde o jogador gerencia ou cancela a assinatura, na própria loja.
  static const assinaturasApple =
      'https://apps.apple.com/account/subscriptions';
  static const assinaturasGoogle =
      'https://play.google.com/store/account/subscriptions'
      '?package=com.capifind.app';

  /// A página de assinaturas da loja deste aparelho.
  static String get assinaturas =>
      defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS
      ? assinaturasApple
      : assinaturasGoogle;
}

/// Abre [url] no navegador. Se não der, avisa o jogador.
Future<void> abrirLink(BuildContext context, String url) async {
  var ok = false;
  try {
    ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {
    ok = false;
  }
  if (ok || !context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          tr('Não deu para abrir a página. Tente de novo mais tarde.'),
          style: Tema.texto(16, cor: Colors.white),
        ),
        backgroundColor: Tema.madeiraEscura,
        behavior: SnackBarBehavior.floating,
      ),
    );
}
