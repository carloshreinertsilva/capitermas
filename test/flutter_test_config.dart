import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

/// Carrega as fontes de verdade nos testes de tela, para que o layout
/// (e os estouros de espaço) fiquem iguais aos do aparelho.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  Future<void> carregar(String familia, String arquivo) async {
    final bytes = File(arquivo).readAsBytesSync();
    final loader = FontLoader(familia)
      ..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  }

  await carregar('Lilita', 'assets/fonts/LilitaOne-Regular.ttf');
  await carregar('Fredoka', 'assets/fonts/Fredoka-Variable.ttf');
  await testMain();
}
