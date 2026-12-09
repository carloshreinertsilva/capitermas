import 'dart:io';
import 'dart:typed_data';

import 'package:capi_termas/l10n/idioma.dart';
import 'package:flutter_test/flutter_test.dart';

/// Os caracteres que a fonte [arquivo] (TrueType/OpenType) desenha, lidos
/// da tabela `cmap` (subtabelas Unicode de formato 4 e 12).
Set<int> caracteresDaFonte(String arquivo) {
  final b = ByteData.sublistView(File(arquivo).readAsBytesSync());
  final nTabelas = b.getUint16(4);
  int? cmap;
  for (var i = 0; i < nTabelas; i++) {
    final r = 12 + 16 * i;
    final tag = String.fromCharCodes([
      for (var k = 0; k < 4; k++) b.getUint8(r + k),
    ]);
    if (tag == 'cmap') cmap = b.getUint32(r + 8);
  }
  if (cmap == null) throw StateError('$arquivo sem cmap');
  final out = <int>{};
  final nSub = b.getUint16(cmap + 2);
  for (var i = 0; i < nSub; i++) {
    final r = cmap + 4 + 8 * i;
    final plataforma = b.getUint16(r);
    final codificacao = b.getUint16(r + 2);
    final unicode =
        plataforma == 0 ||
        (plataforma == 3 && (codificacao == 1 || codificacao == 10));
    if (!unicode) continue;
    final t = cmap + b.getUint32(r + 4);
    final formato = b.getUint16(t);
    if (formato == 4) {
      final segs = b.getUint16(t + 6) ~/ 2;
      final fins = t + 14;
      final inicios = fins + 2 * segs + 2;
      final deltas = inicios + 2 * segs;
      final offsets = deltas + 2 * segs;
      for (var s = 0; s < segs; s++) {
        final fim = b.getUint16(fins + 2 * s);
        final inicio = b.getUint16(inicios + 2 * s);
        final delta = b.getUint16(deltas + 2 * s);
        final offset = b.getUint16(offsets + 2 * s);
        for (var c = inicio; c <= fim && c != 0xFFFF; c++) {
          int glifo;
          if (offset == 0) {
            glifo = (c + delta) & 0xFFFF;
          } else {
            final p = offsets + 2 * s + offset + 2 * (c - inicio);
            glifo = b.getUint16(p);
            if (glifo != 0) glifo = (glifo + delta) & 0xFFFF;
          }
          if (glifo != 0) out.add(c);
        }
      }
    } else if (formato == 12) {
      final n = b.getUint32(t + 12);
      for (var g = 0; g < n; g++) {
        final r2 = t + 16 + 12 * g;
        final inicio = b.getUint32(r2);
        final fim = b.getUint32(r2 + 4);
        final glifo = b.getUint32(r2 + 8);
        for (var c = inicio; c <= fim; c++) {
          if (glifo + (c - inicio) != 0) out.add(c);
        }
      }
    }
  }
  return out;
}

void main() {
  const fontes = {
    'Lilita': 'assets/fonts/LilitaOne-Regular.ttf',
    'Fredoka': 'assets/fonts/Fredoka-Variable.ttf',
  };

  // Todo caractere dos textos traduzidos (e dos nomes dos idiomas) tem de
  // existir nas duas fontes do jogo: um que falte vira quadradinho ou cai
  // numa fonte do sistema que não combina. Única exceção: o espaço
  // inseparável do francês (U+00A0, veja espacosDoFrances) não existe na
  // Lilita One; por ser um espaço, a fonte de reserva não muda o desenho.
  const toleradosNaLilita = {0x00A0};
  for (final MapEntry(key: familia, value: arquivo) in fontes.entries) {
    test('a fonte $familia tem todos os caracteres dos idiomas', () {
      final temNaFonte = caracteresDaFonte(arquivo);
      expect(temNaFonte.length, greaterThan(200));
      final faltam = <String, Set<String>>{};
      for (final idioma in Idioma.values) {
        final textos = [
          idioma.nome,
          for (final e in idioma.tabela.entries) ...[
            e.key,
            idioma == Idioma.fr ? espacosDoFrances(e.value) : e.value,
          ],
        ];
        for (final t in textos) {
          for (final c in t.runes) {
            if (c == 0x0A || temNaFonte.contains(c)) continue;
            if (familia == 'Lilita' && toleradosNaLilita.contains(c)) continue;
            faltam
                .putIfAbsent(idioma.name, () => {})
                .add(
                  'U+${c.toRadixString(16).toUpperCase().padLeft(4, '0')} '
                  '${String.fromCharCode(c)}',
                );
          }
        }
      }
      expect(faltam, isEmpty, reason: 'caracteres sem glifo em $familia');
    });
  }

  test('o espaço inseparável existe na Fredoka (textos corridos)', () {
    expect(caracteresDaFonte(fontes['Fredoka']!), contains(0x00A0));
  });
}
