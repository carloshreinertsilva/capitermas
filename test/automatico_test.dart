import 'package:capi_termas/core/automatico.dart';
import 'package:capi_termas/services/progresso.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Clube: sempre pode, em qualquer fase e na fase do dia', () {
    for (final fase in [1, 5, 6, 60, null]) {
      expect(
        podeUsarAutomatico(clube: true, fase: fase, liberadoPorAnuncio: false),
        isTrue,
        reason: 'fase $fase',
      );
    }
  });

  test('fases iniciais grátis para todos; depois, não', () {
    for (var f = 1; f <= ultimaFaseComAutomaticoGratis; f++) {
      expect(
        podeUsarAutomatico(clube: false, fase: f, liberadoPorAnuncio: false),
        isTrue,
        reason: 'fase $f',
      );
    }
    expect(ultimaFaseComAutomaticoGratis, 5);
    for (final f in [6, 7, 30, 60]) {
      expect(
        podeUsarAutomatico(clube: false, fase: f, liberadoPorAnuncio: false),
        isFalse,
        reason: 'fase $f',
      );
    }
  });

  test('fase do dia não é grátis', () {
    expect(
      podeUsarAutomatico(clube: false, fase: null, liberadoPorAnuncio: false),
      isFalse,
    );
  });

  test('o anúncio libera a partida em que foi visto', () {
    expect(
      podeUsarAutomatico(clube: false, fase: 12, liberadoPorAnuncio: true),
      isTrue,
    );
    expect(
      podeUsarAutomatico(clube: false, fase: null, liberadoPorAnuncio: true),
      isTrue,
    );
  });

  test('"Sem anúncios" sozinho não dá o Automático', () async {
    SharedPreferences.setMockInitialValues({});
    final prog = await Progresso.carregar();
    prog.definirSemAnuncios(true);
    expect(prog.livreDeAnuncios, isTrue);
    expect(prog.clube, isFalse);
    expect(
      podeUsarAutomatico(
        clube: prog.clube,
        fase: 10,
        liberadoPorAnuncio: false,
      ),
      isFalse,
    );
    prog.definirClube(true);
    expect(
      podeUsarAutomatico(
        clube: prog.clube,
        fase: 10,
        liberadoPorAnuncio: false,
      ),
      isTrue,
    );
  });
}
