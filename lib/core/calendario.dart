/// Contas de calendário da fase do dia. Tudo em datas "de parede"
/// (ano, mês, dia), sem fuso, para não pular dias no horário de verão.
library;

final DateTime _marcoZero = DateTime.utc(2026, 1, 1);

/// Só a data, sem horário.
DateTime soData(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// Dias desde 01/01/2026 (negativo antes disso).
int diasDesdeMarco(DateTime d) => soData(d).difference(_marcoZero).inDays;

/// Índice em `diarias` da fase do dia [d]: (dias desde 2026-01-01) % 60.
int indiceDaDiaria(DateTime d, {int total = 60}) => diasDesdeMarco(d) % total;

/// Chave usada para guardar o dia: "2026-12-08".
String chaveDoDia(DateTime d) {
  final s = soData(d);
  String dois(int v) => v.toString().padLeft(2, '0');
  return '${s.year}-${dois(s.month)}-${dois(s.day)}';
}

/// "08/12/2026".
String dataCurta(DateTime d) {
  String dois(int v) => v.toString().padLeft(2, '0');
  return '${dois(d.day)}/${dois(d.month)}/${d.year}';
}

/// Quantos dias seguidos o jogador concluiu, contando de hoje para trás
/// (se hoje ainda não foi feito, a sequência vale até ontem).
int sequenciaDeDias(Set<String> concluidos, DateTime hoje) {
  var d = soData(hoje);
  if (!concluidos.contains(chaveDoDia(d))) {
    d = d.subtract(const Duration(days: 1));
  }
  var seq = 0;
  while (concluidos.contains(chaveDoDia(d))) {
    seq++;
    d = d.subtract(const Duration(days: 1));
  }
  return seq;
}

/// "1:05" ou "1:02:03".
String formatarTempo(Duration t) {
  final h = t.inHours, m = t.inMinutes % 60, s = t.inSeconds % 60;
  String dois(int v) => v.toString().padLeft(2, '0');
  return h > 0 ? '$h:${dois(m)}:${dois(s)}' : '$m:${dois(s)}';
}
