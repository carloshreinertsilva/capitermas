// Lista, em JSON, os passos lógicos que resolvem uma fase da campanha, na
// ordem em que a dica do jogo os daria. Usado por tool/gerar_capturas.py
// para montar um tabuleiro "no meio da partida" e pedir a próxima dica.
//
//   dart run tool/passos_da_fase.dart 39
import 'dart:convert';
import 'dart:io';

import 'package:capi_termas/core/puzzle.dart';
import 'package:capi_termas/core/solver.dart';

void main(List<String> args) {
  final fase = args.isEmpty ? 39 : int.parse(args.first);
  final j = jsonDecode(
    File('assets/fases.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final p = Puzzle.fromJson(
    (j['fases'] as List)[fase - 1] as Map<String, dynamic>,
  );
  final logica = Logica(p);
  final st = logica.estadoInicial();
  final passos = <Map<String, Object?>>[];
  while (passos.length < 200) {
    final passo = logica.proximoPasso(st);
    if (passo == null) break;
    passos.add({
      'texto': passo.texto,
      'nivel': passo.nivel,
      'colocar': passo.colocar,
      'eliminar': passo.eliminar,
    });
    logica.aplicar(st, passo);
  }
  stdout.writeln(const JsonEncoder.withIndent('  ').convert(passos));
}
