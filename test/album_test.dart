import 'dart:io';

import 'package:capi_termas/core/album.dart';
import 'package:capi_termas/l10n/idioma.dart';
import 'package:capi_termas/screens/jogo.dart';
import 'package:capi_termas/screens/vitoria.dart';
import 'package:capi_termas/services/progresso.dart';
import 'package:capi_termas/servicos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'telas_test.dart' show montar, tocar;
import 'traducoes_test.dart' show textosCortados;

void main() {
  const t = Duration(seconds: 30);
  tearDown(() => Lingua.atual.value = Idioma.pt);

  test('há uma capi para cada Desafio da campanha, com imagem', () {
    final fases = Fases.doJson(File('assets/fases.json').readAsStringSync());
    final desafios = [
      for (var i = 0; i < fases.campanha.length; i++)
        if (fases.campanha[i].desafio) i + 1,
    ];
    expect([for (final c in album) c.fase], desafios);
    expect({for (final c in album) c.id}, hasLength(album.length));
    for (final c in album) {
      expect(capiDaFase(c.fase), c);
      expect(File(c.imagem).existsSync(), isTrue, reason: c.imagem);
    }
    expect(capiDaFase(4), isNull);
    expect(capiDaFase(65), isNull);
  });

  test('a capi é revelada só na primeira vitória do Desafio', () async {
    SharedPreferences.setMockInitialValues({});
    final p = await Progresso.carregar();
    expect(p.registrarFase(4, t, 0).novaCapi, isNull);
    expect(p.capisAchadas, 0);
    expect(p.registrarFase(5, t, 0, desafio: true).novaCapi, album.first);
    expect(p.achouCapi(album.first), isTrue);
    expect(p.achouCapi(album[1]), isFalse);
    expect(p.registrarFase(5, t, 0, desafio: true).novaCapi, isNull);
    // Quem já tinha passado do Desafio antes do álbum encontra a capi.
    expect((await Progresso.carregar()).capisAchadas, 1);
  });

  for (final idioma in Idioma.values) {
    for (final tela in const [Size(360, 640), Size(430, 932)]) {
      testWidgets('álbum em ${idioma.name} em ${tela.width}×${tela.height}', (
        tester,
      ) async {
        final s = await montar(tester, tela);
        Lingua.atual.value = idioma;
        await tester.pump();
        await tocar(tester, tr('Álbum de capis'));
        expect(
          find.text(tr('{n} de {total} achadas', {'n': 0, 'total': 12})),
          findsOneWidget,
        );
        expect(textosCortados(tester), isEmpty);
        await tocar(
          tester,
          tr('Capi ainda escondida, {fase}', {
            'fase': tr('Fase {n}', {'n': 5}),
          }),
        );
        expect(
          find.text(
            tr('Vença o Desafio da fase {n} para achar esta capi.', {'n': 5}),
          ),
          findsOneWidget,
        );
        expect(textosCortados(tester), isEmpty);

        for (final c in album) {
          s.progresso.registrarFase(c.fase, t, 0, desafio: true);
        }
        await tester.pump();
        expect(find.text(tr('Álbum completo!')), findsOneWidget);
        for (final c in album) {
          final f = find.bySemanticsLabel(tr(c.nome));
          await tester.scrollUntilVisible(
            f,
            120,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.ensureVisible(f);
          await tester.pump(const Duration(seconds: 5));
          await tester.pump(const Duration(seconds: 1));
          expect(textosCortados(tester), isEmpty);
          await tocar(tester, f);
          expect(find.text(tr(c.esconderijo)), findsOneWidget);
          expect(textosCortados(tester), isEmpty);
          await tocar(tester, tr('Fechar'));
        }
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  for (final idioma in Idioma.values) {
    testWidgets('a vitória no Desafio mostra a capi nova em ${idioma.name}', (
      tester,
    ) async {
      final s = await montar(tester, const Size(360, 640));
      Lingua.atual.value = idioma;
      final r = s.progresso.registrarFase(5, t, 0, desafio: true);
      s.navegador.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => TelaVitoria(
            jogo: Jogo.fase(s.fases.campanha[4], 5),
            resultado: r,
            tempo: t,
          ),
        ),
      );
      for (var i = 0; i < 16; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(textosCortados(tester), isEmpty);
      await tocar(
        tester,
        tr('Nova no álbum: {capi}', {'capi': tr(album.first.nome)}),
      );
      expect(find.text(tr('Álbum de capis')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
