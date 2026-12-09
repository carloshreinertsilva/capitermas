import 'package:flutter/foundation.dart';

import '../core/calendario.dart';
import 'en.dart';
import 'es.dart';

/// Os idiomas do jogo. O português é o original: todo texto no código é
/// escrito nele e serve também de chave da tradução.
enum Idioma {
  pt('Português'),
  en('English'),
  es('Español');

  const Idioma(this.nome);

  /// O nome do idioma nele mesmo (para as configurações).
  final String nome;

  /// O idioma do aparelho, ou inglês para um que o jogo não fala.
  static Idioma doAparelho(String codigo) => switch (codigo) {
    'pt' => Idioma.pt,
    'es' => Idioma.es,
    _ => Idioma.en,
  };
}

abstract final class Lingua {
  /// O idioma que o jogo está mostrando. Testes e código Dart puro começam
  /// em português; o `main` escolhe pelo que está salvo ou pelo aparelho.
  static final atual = ValueNotifier<Idioma>(Idioma.pt);

  static Idioma get idioma => atual.value;

  /// Código do idioma do aparelho ("pt", "en"...). Trocável nos testes.
  static String Function() aparelho = () =>
      PlatformDispatcher.instance.locale.languageCode;
}

/// Valor salvo no [Progresso] quando o jogo segue o idioma do aparelho.
const idiomaAutomatico = 'auto';

/// O idioma do jogo: o escolhido nas configurações ([salvo] é 'pt', 'en'
/// ou 'es') ou, no automático, o do aparelho.
Idioma escolherIdioma(String salvo) {
  for (final i in Idioma.values) {
    if (i.name == salvo) return i;
  }
  return Idioma.doAparelho(Lingua.aparelho());
}

/// O texto [pt] (escrito em português, como no código) no idioma atual.
/// Os campos `{nome}` recebem os [args]. Um texto ainda sem tradução cai
/// no inglês e depois no original em português.
String tr(String pt, [Map<String, Object?> args = const {}]) {
  var s = switch (Lingua.idioma) {
    Idioma.pt => pt,
    Idioma.en => en[pt] ?? pt,
    Idioma.es => es[pt] ?? en[pt] ?? pt,
  };
  for (final a in args.entries) {
    s = s.replaceAll('{${a.key}}', '${a.value}');
  }
  return s;
}

/// Escolhe a forma singular ou plural de um texto em português por [n]
/// (as duas são traduzidas como chaves próprias). `{n}` recebe [n].
String trN(
  int n,
  String um,
  String varios, [
  Map<String, Object?> args = const {},
]) => tr(n == 1 ? um : varios, {'n': n, ...args});

const _mesesEn = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Data curta no idioma atual: "08/12/2026" (português e espanhol) ou
/// "Dec 8, 2026" (inglês, sem a ambiguidade de dia/mês).
String dataNoIdioma(DateTime d) => switch (Lingua.idioma) {
  Idioma.en => '${_mesesEn[d.month - 1]} ${d.day}, ${d.year}',
  _ => dataCurta(d),
};

/// Nome do dia da semana ([DateTime.weekday], 1 = segunda), minúsculo em
/// português e espanhol.
String diaDaSemana(int weekday) => switch (weekday) {
  DateTime.monday => tr('segunda'),
  DateTime.tuesday => tr('terça'),
  DateTime.wednesday => tr('quarta'),
  DateTime.thursday => tr('quinta'),
  DateTime.friday => tr('sexta'),
  DateTime.saturday => tr('sábado'),
  _ => tr('domingo'),
};
