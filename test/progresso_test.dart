import 'package:capi_termas/services/progresso.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('começa com 3 dicas, fase 1 e nada concluído', () async {
    final p = await Progresso.carregar();
    expect(p.dicas, 3);
    expect(p.faseAtual, 1);
    expect(p.liberada(1), isTrue);
    expect(p.liberada(2), isFalse);
  });

  test('estrelas e laranjas só na primeira vez', () async {
    final p = await Progresso.carregar();
    final r1 = p.registrarFase(1, const Duration(seconds: 50), 2);
    expect(r1.estrelas, 1);
    expect(r1.laranjasGanhas, 10);
    expect(p.faseAtual, 2);
    // Repetiu sem dica: ganha só as 2 estrelas novas.
    final r2 = p.registrarFase(1, const Duration(seconds: 40), 0);
    expect(r2.estrelas, 3);
    expect(r2.laranjasGanhas, 20);
    expect(r2.novoRecorde, isTrue);
    // De novo: nada a ganhar.
    final r3 = p.registrarFase(1, const Duration(seconds: 60), 0);
    expect(r3.laranjasGanhas, 0);
    expect(p.laranjas, 30);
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
    expect(q.dicas, 2);
    expect(q.marcarAutomatico, isTrue);
    expect(q.viuTutorial('regras'), isTrue);
    expect(q.laranjas, 20 + 30);
  });

  test('clube tem dica ilimitada', () async {
    final p = await Progresso.carregar();
    p.definirClube(true);
    for (var i = 0; i < 5; i++) {
      p.gastarDica();
    }
    expect(p.dicas, 3);
    expect(p.temDica, isTrue);
    expect(p.livreDeAnuncios, isTrue);
  });
}
