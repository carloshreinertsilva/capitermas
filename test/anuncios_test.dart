import 'package:capi_termas/services/anuncios.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final inicio = DateTime(2026, 12, 8, 10);
  DateTime mais(int min) => inicio.add(Duration(minutes: min));

  bool pode(
    PoliticaDeAnuncios p, {
    int fase = 10,
    int minuto = 30,
    bool semAnuncios = false,
    bool clube = false,
    bool emPartida = false,
  }) => p.podeMostrarIntersticial(
    faseConcluida: fase,
    agora: mais(minuto),
    semAnuncios: semAnuncios,
    clube: clube,
    emPartida: emPartida,
  );

  test('caso comum: pode', () {
    expect(pode(PoliticaDeAnuncios(inicioDaSessao: inicio)), isTrue);
  });

  test('nunca antes da fase 6 concluída', () {
    final p = PoliticaDeAnuncios(inicioDaSessao: inicio);
    expect(pode(p, fase: 5), isFalse);
    expect(pode(p, fase: 6), isTrue);
  });

  test('nunca nos primeiros 5 minutos da sessão', () {
    final p = PoliticaDeAnuncios(inicioDaSessao: inicio);
    expect(pode(p, minuto: 4), isFalse);
    expect(pode(p, minuto: 5), isTrue);
  });

  test('mínimo de 6 minutos entre anúncios de tela cheia', () {
    final p = PoliticaDeAnuncios(inicioDaSessao: inicio)
      ..registrarTelaCheia(mais(10));
    expect(pode(p, minuto: 15), isFalse);
    expect(pode(p, minuto: 16), isTrue);
  });

  test('o premiado também zera o relógio', () {
    // Mesmo registro: o serviço chama registrarTelaCheia após o premiado.
    final p = PoliticaDeAnuncios(inicioDaSessao: inicio)
      ..registrarTelaCheia(mais(20));
    expect(pode(p, minuto: 25), isFalse);
    expect(pode(p, minuto: 26), isTrue);
  });

  test('nunca para quem comprou sem anúncios ou é do clube', () {
    final p = PoliticaDeAnuncios(inicioDaSessao: inicio);
    expect(pode(p, semAnuncios: true), isFalse);
    expect(pode(p, clube: true), isFalse);
  });

  test('nada durante a partida', () {
    final p = PoliticaDeAnuncios(inicioDaSessao: inicio);
    expect(pode(p, emPartida: true), isFalse);
  });
}
