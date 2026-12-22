import 'package:capi_termas/core/ajudas.dart';
import 'package:capi_termas/services/progresso.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('começa com 1 dica, 1 ajuda de cada, fase 1 e nada concluído', () async {
    final p = await Progresso.carregar();
    expect(p.dicas, 1);
    expect(p.ajudas.values, everyElement(1));
    expect(p.faseAtual, 1);
    expect(p.liberada(1), isTrue);
    expect(p.liberada(2), isFalse);
  });

  test('estrelas: fica o melhor resultado', () async {
    final p = await Progresso.carregar();
    final r1 = p.registrarFase(1, const Duration(seconds: 50), 2);
    expect(r1.estrelas, 1);
    expect(p.faseAtual, 2);
    final r2 = p.registrarFase(1, const Duration(seconds: 40), 0);
    expect(r2.estrelas, 3);
    expect(r2.novoRecorde, isTrue);
    p.registrarFase(1, const Duration(seconds: 60), 0);
    expect(p.fases[1]!.tempoMs, 40000);
  });

  test('erros contam nas estrelas junto com as dicas', () async {
    final p = await Progresso.carregar();
    final r1 = p.registrarFase(1, const Duration(seconds: 50), 0, erros: 1);
    expect(r1.estrelas, 2);
    expect(r1.erros, 1);
    expect(r1.dicas, 0);
    final r2 = p.registrarFase(2, const Duration(seconds: 50), 1, erros: 1);
    expect(r2.estrelas, 1);
    final r3 = p.registrarDiaria(
      DateTime(2026, 12, 8),
      const Duration(seconds: 30),
      0,
      erros: 0,
    );
    expect(r3.estrelas, 3);
  });

  test('salva e lê de volta', () async {
    final p = await Progresso.carregar();
    p.registrarFase(1, const Duration(seconds: 12), 1);
    p.registrarDiaria(DateTime(2026, 12, 8), const Duration(seconds: 70), 0);
    p.gastarDica();
    p.definirMarcarAutomatico(true);
    p.marcarTutorial('regras');
    await Future<void>.delayed(Duration.zero);
    final q = await Progresso.carregar();
    expect(q.fases[1]!.estrelas, 2);
    expect(q.diariaFeita(DateTime(2026, 12, 8)), isTrue);
    expect(q.dicas, 0);
    expect(q.marcarAutomatico, isTrue);
    expect(q.viuTutorial('regras'), isTrue);
  });

  test('clube tem dica ilimitada', () async {
    final p = await Progresso.carregar();
    p.definirClube(true);
    for (var i = 0; i < 5; i++) {
      p.gastarDica();
    }
    expect(p.dicas, 1);
    expect(p.temDica, isTrue);
    expect(p.livreDeAnuncios, isTrue);
  });

  test('ajudas: o estoque fica guardado', () async {
    final p = await Progresso.carregar();
    for (final a in Ajuda.values) {
      expect(p.ajudas[a], a.inicial);
    }
    p.gastarAjuda(Ajuda.capi);
    p.gastarAjuda(Ajuda.capi); // já zerado: não fica negativo
    expect(p.ajudas[Ajuda.capi], 0);
    p.ganharAjuda(Ajuda.capi);
    p.gastarAjuda(Ajuda.folhas);
    await Future<void>.delayed(Duration.zero);
    final q = await Progresso.carregar();
    expect(q.ajudas[Ajuda.capi], 1);
    expect(q.ajudas[Ajuda.folhas], Ajuda.folhas.inicial - 1);
  });

  test('Desafio vencido dá uma só ajuda, em rodízio e uma vez', () async {
    final p = await Progresso.carregar();
    const t = Duration(seconds: 30);
    int total() => p.ajudas.values.fold(0, (a, b) => a + b);
    final inicio = total();
    expect(p.registrarFase(4, t, 0).premio, isNull);
    expect(p.registrarFase(5, t, 0, desafio: true).premio, Ajuda.folhas);
    expect(total(), inicio + 1);
    expect(p.ajudas[Ajuda.folhas], Ajuda.folhas.inicial + 1);
    // Repetir o mesmo Desafio não dá outra.
    expect(p.registrarFase(5, t, 0, desafio: true).premio, isNull);
    expect(total(), inicio + 1);
    expect(
      [
        for (final f in [10, 15, 20]) premioDoDesafio(f),
      ],
      [Ajuda.volta, Ajuda.capi, Ajuda.folhas],
    );
    await Future<void>.delayed(Duration.zero);
    final q = await Progresso.carregar();
    expect(q.ajudas[Ajuda.folhas], Ajuda.folhas.inicial + 1);
  });
}
