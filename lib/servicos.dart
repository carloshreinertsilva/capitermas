import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'core/calendario.dart';
import 'core/puzzle.dart';
import 'services/anuncios.dart';
import 'services/audio.dart';
import 'services/loja.dart';
import 'services/progresso.dart';

/// Versão do jogo mostrada nas configurações (a mesma do `pubspec.yaml`;
/// um teste confere).
const versaoDoJogo = '0.4.0';

/// As fases do jogo, lidas de `assets/fases.json`.
class Fases {
  const Fases(this.campanha, this.diarias);
  final List<Puzzle> campanha;
  final List<Puzzle> diarias;

  factory Fases.doJson(String texto) {
    final j = jsonDecode(texto) as Map<String, dynamic>;
    List<Puzzle> ler(String k) => [
      for (final e in j[k] as List) Puzzle.fromJson(e as Map<String, dynamic>),
    ];
    return Fases(ler('fases'), ler('diarias'));
  }

  static Future<Fases> carregar() async =>
      Fases.doJson(await rootBundle.loadString('assets/fases.json'));

  Puzzle diariaDe(DateTime dia) =>
      diarias[indiceDaDiaria(dia, total: diarias.length)];
}

/// Tudo o que as telas usam, num lugar só.
class Servicos {
  Servicos({
    required this.fases,
    required this.progresso,
    required this.anuncios,
    required this.loja,
    required this.navegador,
    this.relogio = DateTime.now,
    Audio? audio,
  }) : audio = audio ?? Audio(progresso: progresso, motor: MotorMudo());

  final Fases fases;
  final Progresso progresso;
  final ServicoDeAnuncios anuncios;
  final ServicoDeLoja loja;
  final GlobalKey<NavigatorState> navegador;
  final DateTime Function() relogio;

  /// Música e efeitos (mudo, se ninguém passar um de verdade: os testes).
  final Audio audio;

  DateTime get hoje => soData(relogio());
}

/// Dá acesso aos [Servicos] a qualquer tela.
class Escopo extends InheritedWidget {
  const Escopo({super.key, required this.servicos, required super.child});
  final Servicos servicos;

  static Servicos of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Escopo>()!.servicos;

  /// Os [Servicos], se houver (sem criar dependência): para widgets que
  /// também aparecem fora do jogo, como o `BotaoGrande`.
  static Servicos? talvez(BuildContext context) =>
      context.getInheritedWidgetOfExactType<Escopo>()?.servicos;

  @override
  bool updateShouldNotify(Escopo old) => old.servicos != servicos;
}

/// Bloco da campanha, com título.
class Bloco {
  const Bloco(this.titulo, this.subtitulo, this.de, this.ate);
  final String titulo;
  final String subtitulo;
  final int de;
  final int ate;
}

const blocos = <Bloco>[
  Bloco('Quintal', 'Para aquecer', 1, 10),
  Bloco('Jardim', 'Grades até 8×8', 11, 20),
  Bloco('Pomar', 'Aparecem as laranjas', 21, 30),
  Bloco('Bosque', 'Grades até 10×10', 31, 45),
  Bloco('Labirinto', 'Para quem já é craque', 46, 60),
];
