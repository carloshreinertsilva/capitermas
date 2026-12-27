import 'dart:math' show Random;

import 'package:flutter/foundation.dart';

import 'puzzle.dart';
import 'solver.dart';

/// Uma dica pronta para a tela: o que destacar, o que fazer e o texto.
class Dica {
  Dica({
    required this.texto,
    this.args = const {},
    this.destaque = const [],
    this.colocar = const [],
    this.eliminar = const [],
  });

  /// Dica que vem de um passo lógico do resolvedor.
  factory Dica.doPasso(Passo p) => Dica(
    texto: p.texto,
    args: p.args,
    destaque: p.destaque,
    colocar: p.colocar,
    eliminar: p.eliminar,
  );

  /// Texto em português com campos `{n}` (a chave da tradução); a tela
  /// mostra `tr(texto, args)`.
  final String texto;
  final Map<String, Object?> args;
  final List<int> destaque;
  final List<int> colocar;
  final List<int> eliminar;

  /// Verdadeiro se a dica tem algo para "Aplicar".
  bool get temAcao => colocar.isNotEmpty || eliminar.isNotEmpty;
}

/// Foto do tabuleiro para o desfazer.
class _Foto {
  _Foto(this.marcas, this.automaticas);
  final List<int> marcas;
  final Set<int> automaticas;
}

/// Gotas de água quente (vidas) com que cada partida começa.
const gotasIniciais = 3;

/// Dois toques na mesma casa dentro deste intervalo põem a capivara: o
/// primeiro marca a onda, o segundo troca a onda pela capivara.
const janelaDoToqueDuplo = Duration(milliseconds: 350);

/// Estado de uma partida. Não depende de nada da interface.
///
/// As marcas usam as constantes do solver: [desconhecida] (casa livre),
/// [capivara] e [vazia] (marca de "aqui não tem capivara").
///
/// Erro acusado na hora: pôr capivara fora da solução custa uma lupa, a
/// capivara não fica e a casa ganha a marca de vazia (fixa). Sem gotas, a
/// partida trava até [continuar] ou [recomecar]. Como capivara errada nunca
/// fica no tabuleiro, os conflitos pelas regras ficam sempre vazios na
/// prática; o cálculo continua aqui por segurança.
class Partida extends ChangeNotifier {
  Partida(
    this.p, {
    this._marcarAutomatico = false,
    this.guiada = false,
    DateTime Function()? relogio,
  }) : _relogio = relogio ?? DateTime.now,
       marcas = List<int>.filled(p.casas, desconhecida) {
    _logica = Logica(p);
    _alcance = [
      for (var c = 0; c < p.casas; c++)
        {
          for (var o = 0; o < p.casas; o++)
            if (o != c &&
                (p.linha(o) == p.linha(c) ||
                    p.coluna(o) == p.coluna(c) ||
                    p.regioes[o] == p.regioes[c] ||
                    ((p.linha(o) - p.linha(c)).abs() <= 1 &&
                        (p.coluna(o) - p.coluna(c)).abs() <= 1)))
              o,
        },
    ];
    _inicio = _relogio();
    _recalcular();
  }

  final Puzzle p;
  final DateTime Function() _relogio;
  late final Logica _logica;

  /// Casas que uma capivara em cada casa descarta.
  late final List<Set<int>> _alcance;

  /// Partida guiada (a primeira vitória): [guia] aponta a próxima casa certa
  /// até o fim, de graça e sem contar como dica.
  final bool guiada;

  Passo? _guia;

  /// O passo que mostra a próxima capivara numa partida [guiada], ou null.
  Passo? get guia => travada ? null : _guia;

  /// A casa que a [guia] aponta.
  int? get casaDaGuia => guia?.colocar.first;

  /// Marca do jogador em cada casa.
  final List<int> marcas;

  /// Casas marcadas como vazias pelo "marcar automático".
  final Set<int> automaticas = {};

  final List<_Foto> _historico = [];

  bool _marcarAutomatico;
  bool get marcarAutomatico => _marcarAutomatico;
  set marcarAutomatico(bool v) {
    if (v == _marcarAutomatico) return;
    _marcarAutomatico = v;
    notifyListeners();
  }

  int dicasUsadas = 0;

  // ---------- gotas e erros ----------

  int _gotas = gotasIniciais;

  /// Gotas que restam (0 a [gotasIniciais]).
  int get gotas => _gotas;

  /// Capivaras postas em casa errada nesta partida.
  int erros = 0;

  /// Sem gotas: toques ignorados até [continuar] ou [recomecar].
  bool get travada => _gotas <= 0;

  /// Casas marcadas como vazias por um erro. Ficam fixas: o toque não as
  /// muda, e nem o desfazer nem o "Reiniciar" as tiram.
  final Set<int> vaziasDeErro = {};

  /// Aumenta a cada erro; a tela compara para disparar a animação.
  int eventoDeErro = 0;

  /// Casa do último erro (para a animação).
  int? casaDoErro;

  Set<int> _conflitos = {};

  /// Casas em conflito pelas regras (capivaras que brigam).
  Set<int> get conflitos => _conflitos;

  bool _venceu = false;
  bool get venceu => _venceu;

  // ---------- tempo ----------
  late DateTime _inicio;
  Duration _acumulado = Duration.zero;
  bool _pausado = false;

  /// Tempo de jogo, sem contar pausas. Para de contar na vitória.
  Duration get tempo =>
      _pausado ? _acumulado : _acumulado + _relogio().difference(_inicio);

  void pausar() {
    if (_pausado) return;
    _acumulado = tempo;
    _pausado = true;
  }

  void retomar() {
    if (!_pausado || _venceu || travada) return;
    _inicio = _relogio();
    _pausado = false;
  }

  // ---------- consultas ----------
  int get capivaras => marcas.where((m) => m == capivara).length;
  bool get podeDesfazer => _historico.isNotEmpty && !travada;

  /// Nada para limpar: só casas livres e vazias de erro.
  bool get limpo {
    for (var c = 0; c < p.casas; c++) {
      if (marcas[c] != desconhecida && !vaziasDeErro.contains(c)) return false;
    }
    return true;
  }

  // ---------- ações do jogador ----------

  // Último toque numa casa livre ou com folhinha (para o toque duplo).
  int? _casaDoToque;
  DateTime? _toqueEm;

  /// Esquece o último toque: o próximo não conta como toque duplo.
  void _esquecerToque() {
    _casaDoToque = null;
    _toqueEm = null;
  }

  /// Toque numa casa: livre → vazia (onda); vazia → livre; capivara → livre.
  ///
  /// Toque duplo: se o toque chega até [janelaDoToqueDuplo] depois de outro
  /// nesta mesma casa, ela vira capivara, estivesse livre ou já com
  /// folhinha (posta com o dedo ou automática). O par custa um só passo de
  /// desfazer (a casa volta a ser o que era antes dos dois toques).
  /// Capivara fora da solução não fica: vira erro (ver [_errar]).
  ///
  /// Na casa da [guia] o segundo toque vale mesmo devagar: quem ainda não
  /// pegou o jeito do toque duplo veria só a folhinha aparecer e sumir. E,
  /// na partida [guiada], um toque a mais não tira a capivara já achada.
  void tocar(int c) {
    if (_venceu || travada || vaziasDeErro.contains(c)) {
      return;
    }
    if (guiada && marcas[c] == capivara) return;
    final agora = _relogio();
    final toqueEm = _toqueEm;
    final mesmaCasa = _casaDoToque == c;
    final naGuia = c == casaDaGuia && marcas[c] == vazia;
    final duplo =
        naGuia ||
        (mesmaCasa &&
            toqueEm != null &&
            agora.difference(toqueEm) <= janelaDoToqueDuplo);
    _esquecerToque();
    if (duplo) {
      if (!p.ehCapivaraDaSolucao(c)) {
        // A foto do primeiro toque voltaria a uma casa que agora é vazia
        // fixa: um passo de desfazer que não muda nada.
        if (_historico.isNotEmpty) _historico.removeLast();
        _errar(c);
        return;
      }
      // Reaproveita a foto do primeiro toque: desfazer volta ao que era.
      if (!mesmaCasa) _fotografar();
      _definir(c, capivara);
      _depoisDeMudar();
      return;
    }
    _fotografar();
    // Tirar uma capivara não abre um toque duplo.
    if (marcas[c] != capivara) {
      _casaDoToque = c;
      _toqueEm = agora;
    }
    _definir(c, marcas[c] == desconhecida ? vazia : desconhecida);
    _depoisDeMudar();
  }

  /// Põe a capivara direto, sem depender do tempo entre toques. É o caminho
  /// de quem usa leitor de tela (ação de toque longo da casa).
  void porCapivara(int c) {
    if (_venceu ||
        travada ||
        vaziasDeErro.contains(c) ||
        marcas[c] == capivara) {
      return;
    }
    _esquecerToque();
    if (!p.ehCapivaraDaSolucao(c)) {
      _errar(c);
      return;
    }
    _fotografar();
    _definir(c, capivara);
    _depoisDeMudar();
  }

  /// Começo de um arrasto: guarda uma foto só para o arrasto inteiro.
  bool _arrastoComFoto = false;
  void comecarArrasto() {
    _arrastoComFoto = false;
    _esquecerToque();
  }

  /// Arrastar o dedo pinta marcas de vazia nas casas livres.
  void pintarVazia(int c) {
    if (_venceu || travada || marcas[c] != desconhecida) {
      return;
    }
    _esquecerToque();
    if (!_arrastoComFoto) {
      _fotografar();
      _arrastoComFoto = true;
    }
    _definir(c, vazia);
    _depoisDeMudar();
  }

  /// Volta um passo. Não devolve lupa nem tira as vazias de erro.
  void desfazer() {
    if (_historico.isEmpty || _venceu || travada) return;
    _esquecerToque();
    final f = _historico.removeLast();
    marcas.setAll(0, f.marcas);
    automaticas
      ..clear()
      ..addAll(f.automaticas);
    _reaplicarVaziasDeErro();
    _depoisDeMudar();
  }

  /// Limpa o tabuleiro (menos as vazias de erro). O tempo, os erros, as
  /// gotas e as dicas usadas continuam como estão.
  void reiniciar() {
    if (_venceu || travada || limpo) return;
    _esquecerToque();
    _fotografar();
    marcas.fillRange(0, marcas.length, desconhecida);
    automaticas.clear();
    _reaplicarVaziasDeErro();
    _depoisDeMudar();
  }

  /// Sem gotas: volta com 1 gota e o tabuleiro como estava.
  void continuar() {
    if (!travada || _venceu) return;
    _gotas = 1;
    retomar();
    notifyListeners();
  }

  /// Recomeça a fase do zero: tabuleiro limpo, gotas cheias, tempo, erros e
  /// dicas da partida zerados, sem histórico.
  void recomecar() {
    _esquecerToque();
    marcas.fillRange(0, marcas.length, desconhecida);
    automaticas.clear();
    vaziasDeErro.clear();
    _historico.clear();
    _gotas = gotasIniciais;
    erros = 0;
    dicasUsadas = 0;
    casaDoErro = null;
    _venceu = false;
    _acumulado = Duration.zero;
    _inicio = _relogio();
    _pausado = false;
    _depoisDeMudar();
  }

  // ---------- dicas ----------

  /// Pede uma dica (e conta como usada). Capivara errada nunca fica no
  /// tabuleiro, então a dica parte sempre de marcas certas.
  /// Devolve null se não há nada a dizer (partida resolvida ou travada).
  Dica? pedirDica() {
    if (_venceu || travada) return null;
    _esquecerToque();
    final doJogador = [for (var c = 0; c < p.casas; c++) marcas[c]];
    final passo = _logica.dica(doJogador);
    if (passo == null) return null;
    dicasUsadas++;
    return Dica.doPasso(passo);
  }

  /// Executa o que a dica sugere.
  void aplicarDica(Dica d) {
    if (_venceu || travada || !d.temAcao) return;
    _esquecerToque();
    _fotografar();
    for (final c in d.colocar) {
      _definir(c, capivara);
    }
    for (final c in d.eliminar) {
      if (marcas[c] == desconhecida) _definir(c, vazia);
    }
    _depoisDeMudar();
  }

  // ---------- ajudas (core/ajudas.dart) ----------

  /// Há erro para apagar agora?
  bool get podeVoltarErro => erros > 0 && !_venceu && !travada;

  /// Acha uma capivara que falta: a da cor com mais casas ainda em dúvida,
  /// onde ela mais ajuda. Conta como dica. false = nada a fazer.
  bool acharCapi() {
    if (_venceu || travada) return false;
    int? melhor;
    var duvidas = -1;
    for (var r = 0; r < p.n; r++) {
      final c = r * p.n + p.solucao[r];
      if (marcas[c] == capivara) continue;
      var livres = 0;
      for (var o = 0; o < p.casas; o++) {
        if (p.regioes[o] == p.regioes[c] && marcas[o] == desconhecida) livres++;
      }
      if (livres > duvidas) {
        duvidas = livres;
        melhor = c;
      }
    }
    if (melhor == null) return false;
    _esquecerToque();
    _fotografar();
    dicasUsadas++;
    _definir(melhor, capivara);
    _depoisDeMudar();
    return true;
  }

  /// Deixa folhinhas em até [Puzzle.n] casas livres sem capivara, sorteadas.
  /// Conta como dica. Devolve quantas pôs.
  int espalharFolhinhas([Random? sorteio]) {
    if (_venceu || travada) return 0;
    final livres = [
      for (var c = 0; c < p.casas; c++)
        if (marcas[c] == desconhecida && !p.ehCapivaraDaSolucao(c)) c,
    ]..shuffle(sorteio);
    if (livres.isEmpty) return 0;
    _esquecerToque();
    _fotografar();
    dicasUsadas++;
    final escolhidas = livres.take(p.n);
    for (final c in escolhidas) {
      _definir(c, vazia);
    }
    _depoisDeMudar();
    return escolhidas.length;
  }

  /// Apaga um erro: a lupa volta e ele deixa de contar. A folhinha fixa da
  /// casa fica, porque ali não tem capivara mesmo.
  bool voltarErro() {
    if (!podeVoltarErro) return false;
    _esquecerToque();
    erros--;
    if (_gotas < gotasIniciais) _gotas++;
    notifyListeners();
    return true;
  }

  // ---------- interno ----------

  /// Capivara em casa errada: não fica, a casa vira vazia fixa, perde-se
  /// uma lupa. Não entra no histórico do desfazer.
  void _errar(int c) {
    erros++;
    _gotas--;
    eventoDeErro++;
    casaDoErro = c;
    vaziasDeErro.add(c);
    automaticas.remove(c);
    marcas[c] = vazia;
    if (travada) pausar();
    _depoisDeMudar();
  }

  void _reaplicarVaziasDeErro() {
    for (final c in vaziasDeErro) {
      marcas[c] = vazia;
      automaticas.remove(c);
    }
  }

  void _fotografar() {
    _historico.add(_Foto(List.of(marcas), Set.of(automaticas)));
    if (_historico.length > 300) _historico.removeAt(0);
  }

  /// Troca a marca de [c] cuidando das marcas automáticas.
  void _definir(int c, int nova) {
    final antiga = marcas[c];
    if (antiga == nova) return;
    marcas[c] = nova;
    // Uma marca mexida pelo jogador deixa de ser automática.
    automaticas.remove(c);
    if (nova == capivara && _marcarAutomatico) {
      for (final o in _alcance[c]) {
        if (marcas[o] == desconhecida) {
          marcas[o] = vazia;
          automaticas.add(o);
        }
      }
    }
    if (antiga == capivara) {
      // Marcas automáticas sem nenhuma capivara que as justifique somem.
      final capis = [
        for (var k = 0; k < p.casas; k++)
          if (marcas[k] == capivara) k,
      ];
      for (final o in automaticas.toList()) {
        if (!capis.any((k) => _alcance[k].contains(o))) {
          automaticas.remove(o);
          if (marcas[o] == vazia) marcas[o] = desconhecida;
        }
      }
    }
  }

  void _depoisDeMudar() {
    _recalcular();
    if (_venceu) pausar();
    notifyListeners();
  }

  void _recalcular() {
    final n = p.n;
    final capis = [
      for (var c = 0; c < p.casas; c++)
        if (marcas[c] == capivara) c,
    ];
    final conf = <int>{};
    for (var i = 0; i < capis.length; i++) {
      for (var j = i + 1; j < capis.length; j++) {
        final a = capis[i], b = capis[j];
        final ra = a ~/ n, ca = a % n, rb = b ~/ n, cb = b % n;
        final briga =
            ra == rb ||
            ca == cb ||
            p.regioes[a] == p.regioes[b] ||
            ((ra - rb).abs() <= 1 && (ca - cb).abs() <= 1);
        if (briga) conf.addAll([a, b]);
      }
    }
    _conflitos = conf;
    _venceu = capis.length == n && conf.isEmpty;
    _guia = guiada && !_venceu ? _logica.proximaCapivara(capis) : null;
  }
}
