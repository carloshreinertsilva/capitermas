import 'estatisticas_stub.dart'
    if (dart.library.io) 'estatisticas_firebase.dart'
    as impl;

/// Para onde vão as estatísticas de uso.
abstract interface class DestinoEstatisticas {
  void registrar(String nome, Map<String, Object> dados);
  Future<void> ligar(bool sim);
}

/// Estatísticas anônimas de uso: em que fase as pessoas param, quanto
/// demoram, quantas voltam. Vão para o Firebase Analytics no Android e no
/// iPhone, depois que o Firebase estiver configurado
/// (`firebase_config.dart`). Na web, sem configuração ou com a chave
/// desligada (Configurações → Estatísticas de uso), não vão a lugar nenhum.
/// Nunca levam nome, e-mail nem localização. A lista dos eventos está em
/// docs/estatisticas.md.
abstract final class Estatisticas {
  static DestinoEstatisticas? _destino;
  static bool _ligada = true;

  /// O que aconteceu antes de o Firebase abrir.
  static List<(String, Map<String, Object>)>? _espera = [];
  static const _maxEspera = 50;

  /// Há para onde mandar (as Configurações só então mostram a chave).
  static bool get existe => _destino != null;

  static Future<void> iniciar({
    required bool ligada,
    Future<DestinoEstatisticas?> Function() criar = impl.criarFirebase,
  }) async {
    _ligada = ligada;
    final d = await criar();
    // [ligar] pode ter mudado enquanto o Firebase abria, ou enquanto a
    // escolha chegava a ele: vale sempre a última.
    if (d != null) {
      bool aplicada;
      do {
        aplicada = _ligada;
        await d.ligar(aplicada);
      } while (aplicada != _ligada);
    }
    _destino = d;
    final fila = _espera ?? const [];
    _espera = null;
    for (final (nome, dados) in fila) {
      evento(nome, dados);
    }
  }

  static Future<void> ligar(bool sim) async {
    _ligada = sim;
    await _destino?.ligar(sim);
  }

  static void evento(String nome, [Map<String, Object> dados = const {}]) {
    if (!_ligada) return;
    final fila = _espera;
    if (fila != null) {
      if (fila.length < _maxEspera) fila.add((nome, dados));
      return;
    }
    _destino?.registrar(nome, paraFirebase(dados));
  }

  /// O Firebase só aceita texto e número, e o Analytics mostra "(not set)"
  /// numa dimensão que chegou como número: aqui só as medidas ficam números.
  static Map<String, Object> paraFirebase(Map<String, Object> dados) => {
    for (final MapEntry(:key, :value) in dados.entries)
      key: switch (value) {
        bool b => b ? '1' : '0',
        num n when _medidas.contains(key) => n,
        _ => '$value',
      },
  };

  static const _medidas = {'seconds', 'erros', 'dicas', 'ms', 'value'};

  /// De volta ao começo (testes).
  static void reiniciar() {
    _destino = null;
    _ligada = true;
    _espera = [];
  }
}

/// Guarda os eventos para os testes lerem.
class EstatisticasDeTeste implements DestinoEstatisticas {
  final eventos = <Map<String, Object>>[];
  bool ligada = false;

  @override
  void registrar(String nome, Map<String, Object> dados) =>
      eventos.add({'evento': nome, ...dados});
  @override
  Future<void> ligar(bool sim) async => ligada = sim;
}
