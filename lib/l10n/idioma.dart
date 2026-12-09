import 'package:flutter/foundation.dart';

import '../core/calendario.dart';
import 'de.dart';
import 'en.dart';
import 'es.dart';
import 'fr.dart';
import 'it.dart';

/// Os idiomas do jogo. O português é o original: todo texto no código é
/// escrito nele e serve também de chave da tradução.
///
/// Para acrescentar um idioma: um valor aqui (com o código ISO 639-1 como
/// nome), o arquivo `lib/l10n/<código>.dart` com a tabela, a linha em
/// [_tabelas] e o código no `CFBundleLocalizations`/`knownRegions` do iOS.
/// O seletor, a detecção pelo aparelho e os testes seguem sozinhos.
enum Idioma {
  pt('Português'),
  en('English'),
  es('Español'),
  fr('Français'),
  de('Deutsch'),
  it('Italiano');

  const Idioma(this.nome);

  /// O nome do idioma nele mesmo (para as configurações).
  final String nome;

  /// As traduções deste idioma, pela chave em português (vazia no
  /// português, que é o original).
  Map<String, String> get tabela => _tabelas[this]!;

  /// O idioma do aparelho, ou inglês para um que o jogo não fala.
  static Idioma doAparelho(String codigo) {
    for (final i in values) {
      if (i.name == codigo) return i;
    }
    return Idioma.en;
  }
}

final Map<Idioma, Map<String, String>> _tabelas = {
  Idioma.pt: const {},
  Idioma.en: en,
  Idioma.es: es,
  Idioma.fr: fr,
  Idioma.de: de,
  Idioma.it: it,
};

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

/// O idioma do jogo: o escolhido nas configurações ([salvo] é o código de
/// um [Idioma], como 'pt' ou 'en') ou, no automático, o do aparelho.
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
  final idioma = Lingua.idioma;
  var s = idioma == Idioma.pt ? pt : idioma.tabela[pt] ?? en[pt] ?? pt;
  for (final a in args.entries) {
    s = s.replaceAll('{${a.key}}', '${a.value}');
  }
  if (idioma == Idioma.fr) s = espacosDoFrances(s);
  return s;
}

/// No francês, o espaço antes de ! ? : ; vira espaço inseparável, para a
/// pontuação não cair sozinha no começo da linha. (A Lilita One, dos
/// títulos, não tem esse caractere: o sistema o desenha com outra fonte,
/// e por ser um espaço não aparece diferença; veja test/glifos_test.dart.)
String espacosDoFrances(String s) =>
    s.replaceAllMapped(RegExp(r' ([!?:;])'), (m) => '\u00A0${m[1]}');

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

/// Data curta no idioma atual: "08/12/2026" (português, espanhol, francês
/// e italiano), "08.12.2026" (alemão) ou "Dec 8, 2026" (inglês, sem a
/// ambiguidade de dia/mês).
String dataNoIdioma(DateTime d) => switch (Lingua.idioma) {
  Idioma.en => '${_mesesEn[d.month - 1]} ${d.day}, ${d.year}',
  Idioma.de => dataCurta(d).replaceAll('/', '.'),
  _ => dataCurta(d),
};

/// Nome do dia da semana ([DateTime.weekday], 1 = segunda), minúsculo em
/// português, espanhol, francês e italiano.
String diaDaSemana(int weekday) => switch (weekday) {
  DateTime.monday => tr('segunda'),
  DateTime.tuesday => tr('terça'),
  DateTime.wednesday => tr('quarta'),
  DateTime.thursday => tr('quinta'),
  DateTime.friday => tr('sexta'),
  DateTime.saturday => tr('sábado'),
  _ => tr('domingo'),
};
