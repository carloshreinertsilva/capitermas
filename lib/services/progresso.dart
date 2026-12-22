import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/ajudas.dart';
import '../core/album.dart';
import '../core/calendario.dart';
import '../core/mais_jogos.dart';
import 'estatisticas.dart';

/// Resultado de uma fase concluída.
class Recorde {
  const Recorde({required this.tempoMs, required this.estrelas});
  final int tempoMs;
  final int estrelas;

  Map<String, dynamic> toJson() => {'t': tempoMs, 'e': estrelas};
  factory Recorde.fromJson(Map<String, dynamic> j) =>
      Recorde(tempoMs: j['t'] as int, estrelas: j['e'] as int);
}

/// O que a tela de vitória precisa saber depois de registrar.
class ResultadoDaVitoria {
  const ResultadoDaVitoria({
    required this.estrelas,
    required this.melhorTempo,
    required this.novoRecorde,
    this.erros = 0,
    this.dicas = 0,
    this.sequencia = 0,
    this.premio,
    this.novaCapi,
  });
  final int estrelas;

  /// Erros e dicas usadas na partida vencida.
  final int erros;
  final int dicas;
  final Duration melhorTempo;
  final bool novoRecorde;

  /// Dias seguidos (só na fase do dia).
  final int sequencia;

  /// Ajuda ganha por vencer um Desafio pela primeira vez.
  final Ajuda? premio;

  /// Capi do álbum revelada agora, na primeira vitória do Desafio.
  final CapiDoAlbum? novaCapi;
}

/// Estrelas por erros e dicas somados: 3 sem nenhum, 2 com um só, 1 com mais.
int estrelasPor({required int erros, required int dicas}) {
  final deslizes = erros + dicas;
  return deslizes == 0 ? 3 : (deslizes == 1 ? 2 : 1);
}

/// Progresso do jogador, guardado com shared_preferences.
class Progresso extends ChangeNotifier {
  Progresso._(
    this._prefs, {
    this.totalDeFases = 60,
    DateTime Function()? relogio,
  }) : relogio = relogio ?? DateTime.now {
    _ler();
  }

  static const _kFases = 'fases';
  static const _kDiarias = 'diarias';
  static const _kDicas = 'dicas';
  static const _kAjuda = 'ajuda_';
  static const _kAuto = 'marcar_automatico';
  static const _kSom = 'som';
  static const _kMusica = 'musica';
  static const _kEstatisticas = 'estatisticas';
  static const _kSemAnuncios = 'sem_anuncios';
  static const _kClube = 'clube';
  static const _kClubeAte = 'clube_ate';
  static const _kEntregues = 'compras_entregues';
  static const _kVersaoCompras = 'versao_compras';
  static const _kTutoriais = 'tutoriais';
  static const _kIdioma = 'idioma';
  static const _kPrimeiroDia = 'primeiro_dia';
  static const _kConviteMostrado = 'convite_mostrado';
  static const _kConviteRecusado = 'convite_recusado';
  static const _kJogosTocados = 'jogos_tocados';
  static const _kRodizio = 'convite_rodizio';

  /// Dicas com que o jogador começa.
  static const dicasIniciais = 1;

  static Future<Progresso> carregar({
    int totalDeFases = 60,
    DateTime Function()? relogio,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    return Progresso._(prefs, totalDeFases: totalDeFases, relogio: relogio);
  }

  final SharedPreferences _prefs;
  final int totalDeFases;

  /// Hora atual (trocável nos testes): a validade do clube depende dela.
  final DateTime Function() relogio;

  /// Fases concluídas (1 a 60) com o melhor resultado.
  final Map<int, Recorde> fases = {};

  /// Dias da fase do dia já concluídos ("2026-12-08") e o resultado.
  final Map<String, Recorde> diarias = {};

  int dicas = dicasIniciais;

  /// Estoque de cada ajuda (core/ajudas.dart).
  final Map<Ajuda, int> ajudas = {for (final a in Ajuda.values) a: a.inicial};
  bool marcarAutomatico = false;

  /// Efeitos sonoros (Configurações → Som).
  bool som = true;

  /// Música de fundo (Configurações → Música).
  bool musica = true;

  /// Estatísticas anônimas de uso (Configurações → Estatísticas de uso).
  bool estatisticas = true;
  bool semAnuncios = false;

  /// Até quando o Clube CapiFind vale sem conferir de novo com a loja
  /// (null = não é do clube). A loja renova este prazo sempre que confirma
  /// a assinatura ativa (veja docs/compras.md).
  DateTime? clubeAte;

  /// Compras de consumíveis já entregues (identificador da transação), para
  /// a mesma compra nunca dar dicas duas vezes.
  final List<String> comprasEntregues = [];

  /// Membro do Clube CapiFind agora.
  bool get clube {
    final ate = clubeAte;
    return ate != null && relogio().isBefore(ate);
  }

  /// Idioma escolhido nas configurações: 'auto' (o do aparelho), 'pt',
  /// 'en' ou 'es'.
  String idioma = 'auto';

  /// Cartões de explicação já vistos ('regras', 'ajuda_capi').
  final Set<String> tutoriais = {};

  // ---------- mais jogos (core/mais_jogos.dart) ----------

  /// Dia do primeiro uso. Quem já jogava antes de este dado existir ganha
  /// o dia da primeira leitura (o convite espera um dia a partir dele).
  late DateTime primeiroDia;

  /// Último dia em que o cartão de convite apareceu.
  DateTime? conviteMostradoEm;

  /// Último dia em que a pessoa tocou em "Agora não" no convite.
  DateTime? conviteRecusadoEm;

  /// Jogos em que a pessoa já tocou ("Conhecer" ou "Baixar"), pelo id.
  final Set<String> jogosTocados = {};

  /// Posição do rodízio de jogos do convite.
  int rodizioDoConvite = 0;

  /// Fases jogadas até o fim: campanha e fases do dia.
  int get fasesJogadas => fases.length + diarias.length;

  void _ler() {
    final f = _prefs.getString(_kFases);
    if (f != null) {
      (jsonDecode(f) as Map<String, dynamic>).forEach((k, v) {
        fases[int.parse(k)] = Recorde.fromJson(v as Map<String, dynamic>);
      });
    }
    final d = _prefs.getString(_kDiarias);
    if (d != null) {
      (jsonDecode(d) as Map<String, dynamic>).forEach((k, v) {
        diarias[k] = Recorde.fromJson(v as Map<String, dynamic>);
      });
    }
    dicas = _prefs.getInt(_kDicas) ?? dicasIniciais;
    for (final a in Ajuda.values) {
      ajudas[a] = _prefs.getInt('$_kAjuda${a.name}') ?? a.inicial;
    }
    marcarAutomatico = _prefs.getBool(_kAuto) ?? false;
    som = _prefs.getBool(_kSom) ?? true;
    musica = _prefs.getBool(_kMusica) ?? true;
    estatisticas = _prefs.getBool(_kEstatisticas) ?? true;
    semAnuncios = _prefs.getBool(_kSemAnuncios) ?? false;
    final ate = _prefs.getInt(_kClubeAte);
    clubeAte = ate == null ? null : DateTime.fromMillisecondsSinceEpoch(ate);
    comprasEntregues.addAll(_prefs.getStringList(_kEntregues) ?? const []);
    if ((_prefs.getInt(_kVersaoCompras) ?? 1) < 2) {
      // Até a 0.1.x a loja era simulada: o que ela "vendeu" não vale. As
      // compras de verdade voltam pela loja (Restaurar compras).
      semAnuncios = false;
      clubeAte = null;
      _prefs.remove(_kClube);
      _prefs.setInt(_kVersaoCompras, 2);
      _prefs.setBool(_kSemAnuncios, false);
      _prefs.remove(_kClubeAte);
    }
    tutoriais.addAll(_prefs.getStringList(_kTutoriais) ?? const []);
    idioma = _prefs.getString(_kIdioma) ?? 'auto';
    final primeiro = _lerDia(_prefs.getString(_kPrimeiroDia));
    if (primeiro == null) {
      primeiroDia = soData(relogio());
      _prefs.setString(_kPrimeiroDia, chaveDoDia(primeiroDia));
    } else {
      primeiroDia = primeiro;
    }
    conviteMostradoEm = _lerDia(_prefs.getString(_kConviteMostrado));
    conviteRecusadoEm = _lerDia(_prefs.getString(_kConviteRecusado));
    jogosTocados.addAll(_prefs.getStringList(_kJogosTocados) ?? const []);
    rodizioDoConvite = _prefs.getInt(_kRodizio) ?? 0;
  }

  /// Lê um dia guardado como "2026-12-08" (null se faltar ou não der).
  static DateTime? _lerDia(String? chave) {
    if (chave == null) return null;
    final p = chave.split('-').map(int.tryParse).toList();
    if (p.length != 3 || p.contains(null)) return null;
    return DateTime.utc(p[0]!, p[1]!, p[2]!);
  }

  Future<void> _salvar() async {
    await Future.wait([
      _prefs.setString(
        _kFases,
        jsonEncode({for (final e in fases.entries) '${e.key}': e.value}),
      ),
      _prefs.setString(_kDiarias, jsonEncode(diarias)),
      _prefs.setInt(_kDicas, dicas),
      for (final e in ajudas.entries)
        _prefs.setInt('$_kAjuda${e.key.name}', e.value),
      _prefs.setBool(_kAuto, marcarAutomatico),
      _prefs.setBool(_kSom, som),
      _prefs.setBool(_kMusica, musica),
      _prefs.setBool(_kEstatisticas, estatisticas),
      _prefs.setBool(_kSemAnuncios, semAnuncios),
      if (clubeAte case final ate?)
        _prefs.setInt(_kClubeAte, ate.millisecondsSinceEpoch)
      else
        _prefs.remove(_kClubeAte),
      _prefs.setStringList(_kEntregues, comprasEntregues),
      _prefs.setStringList(_kTutoriais, tutoriais.toList()),
      _prefs.setString(_kIdioma, idioma),
      _prefs.setString(_kPrimeiroDia, chaveDoDia(primeiroDia)),
      if (conviteMostradoEm case final d?)
        _prefs.setString(_kConviteMostrado, chaveDoDia(d)),
      if (conviteRecusadoEm case final d?)
        _prefs.setString(_kConviteRecusado, chaveDoDia(d)),
      _prefs.setStringList(_kJogosTocados, jogosTocados.toList()),
      _prefs.setInt(_kRodizio, rodizioDoConvite),
    ]);
  }

  void _mudou() {
    notifyListeners();
    _salvar();
  }

  // ---------- campanha ----------

  /// Próxima fase a jogar: a primeira ainda não concluída (as fases
  /// liberam uma por vez). Depois da última, fica na última.
  int get faseAtual {
    for (var i = 1; i <= totalDeFases; i++) {
      if (!fases.containsKey(i)) return i;
    }
    return totalDeFases;
  }

  bool get campanhaCompleta => fases.length >= totalDeFases;

  bool liberada(int fase) => fase <= faseAtual;

  /// Álbum: a capi é achada ao vencer o Desafio dela.
  bool achouCapi(CapiDoAlbum capi) => fases.containsKey(capi.fase);

  int get capisAchadas => album.where(achouCapi).length;

  /// Maior número de fase concluída (0 se nenhuma).
  int get maiorFaseConcluida => fases.keys.fold(0, (a, b) => a > b ? a : b);

  ResultadoDaVitoria registrarFase(
    int fase,
    Duration tempo,
    int dicasUsadas, {
    int erros = 0,
    bool desafio = false,
  }) {
    final estrelas = estrelasPor(erros: erros, dicas: dicasUsadas);
    final antes = fases[fase];
    // O prêmio do Desafio sai uma vez só, na primeira vitória.
    final premio = desafio && antes == null ? premioDoDesafio(fase) : null;
    final novoRecorde = antes == null || tempo.inMilliseconds < antes.tempoMs;
    final novo = Recorde(
      tempoMs: novoRecorde ? tempo.inMilliseconds : antes.tempoMs,
      estrelas: estrelas > (antes?.estrelas ?? 0) ? estrelas : antes!.estrelas,
    );
    fases[fase] = novo;
    if (premio != null) ajudas[premio] = ajudas[premio]! + 1;
    _mudou();
    return ResultadoDaVitoria(
      estrelas: estrelas,
      premio: premio,
      novaCapi: desafio && antes == null ? capiDaFase(fase) : null,
      melhorTempo: Duration(milliseconds: novo.tempoMs),
      novoRecorde: novoRecorde && antes != null,
      erros: erros,
      dicas: dicasUsadas,
    );
  }

  // ---------- fase do dia ----------

  int sequencia(DateTime hoje) => sequenciaDeDias(diarias.keys.toSet(), hoje);

  bool diariaFeita(DateTime dia) => diarias.containsKey(chaveDoDia(dia));

  ResultadoDaVitoria registrarDiaria(
    DateTime dia,
    Duration tempo,
    int dicasUsadas, {
    int erros = 0,
    DateTime? hoje,
  }) {
    final chave = chaveDoDia(dia);
    final estrelas = estrelasPor(erros: erros, dicas: dicasUsadas);
    final antes = diarias[chave];
    final novoRecorde = antes == null || tempo.inMilliseconds < antes.tempoMs;
    final novo = Recorde(
      tempoMs: novoRecorde ? tempo.inMilliseconds : antes.tempoMs,
      estrelas: estrelas > (antes?.estrelas ?? 0) ? estrelas : antes!.estrelas,
    );
    diarias[chave] = novo;
    _mudou();
    return ResultadoDaVitoria(
      estrelas: estrelas,
      melhorTempo: Duration(milliseconds: novo.tempoMs),
      novoRecorde: novoRecorde && antes != null,
      erros: erros,
      dicas: dicasUsadas,
      sequencia: sequencia(hoje ?? DateTime.now()),
    );
  }

  // ---------- dicas e ajudas ----------

  /// Membro do clube tem dica ilimitada.
  bool get temDica => clube || dicas > 0;

  /// Gasta uma dica do estoque (o clube não gasta).
  void gastarDica() {
    if (clube) return;
    if (dicas > 0) dicas--;
    _mudou();
  }

  void ganharDicas(int qtd) {
    dicas += qtd;
    _mudou();
  }

  /// Gasta uma ajuda do estoque (o clube usa sem gastar).
  void gastarAjuda(Ajuda a) {
    if (clube || ajudas[a]! <= 0) return;
    ajudas[a] = ajudas[a]! - 1;
    _mudou();
  }

  void ganharAjuda(Ajuda a) {
    ajudas[a] = ajudas[a]! + 1;
    _mudou();
  }

  // ---------- configurações e compras ----------

  void definirMarcarAutomatico(bool v) {
    marcarAutomatico = v;
    _mudou();
  }

  void definirSom(bool v) {
    som = v;
    _mudou();
  }

  void definirMusica(bool v) {
    musica = v;
    _mudou();
  }

  /// A escolha fica guardada e vale na hora (services/estatisticas.dart).
  void definirEstatisticas(bool v) {
    estatisticas = v;
    Estatisticas.ligar(v);
    _mudou();
  }

  void definirSemAnuncios(bool v) {
    semAnuncios = v;
    _mudou();
  }

  void definirIdioma(String v) {
    idioma = v;
    _mudou();
  }

  /// Liga o clube sem prazo de loja (só a loja simulada e os testes) ou
  /// desliga.
  void definirClube(bool v) {
    clubeAte = v ? relogio().add(const Duration(days: 3650)) : null;
    _mudou();
  }

  /// A loja confirmou a assinatura: o clube vale até [ate] (nunca encurta).
  void renovarClube(DateTime ate) {
    final atual = clubeAte;
    if (atual != null && !ate.isAfter(atual)) return;
    clubeAte = ate;
    _mudou();
  }

  /// A loja respondeu e não há assinatura ativa.
  void encerrarClube() {
    if (clubeAte == null) return;
    clubeAte = null;
    _mudou();
  }

  bool compraEntregue(String id) => comprasEntregues.contains(id);

  /// Entrega um pacote comprado uma vez só (pelo [id] da transação): as
  /// [dicas] e [deCadaAjuda] unidades de cada ajuda.
  void entregarPacote(String id, {int dicas = 0, int deCadaAjuda = 0}) {
    if (compraEntregue(id)) return;
    comprasEntregues.add(id);
    if (comprasEntregues.length > 100) comprasEntregues.removeAt(0);
    for (final a in Ajuda.values) {
      ajudas[a] = ajudas[a]! + deCadaAjuda;
    }
    ganharDicas(dicas);
  }

  /// Sem anúncios por compra ou por ser do clube.
  bool get livreDeAnuncios => semAnuncios || clube;

  bool viuTutorial(String t) => tutoriais.contains(t);

  void marcarTutorial(String t) {
    if (tutoriais.add(t)) _mudou();
  }

  /// O cartão de convite de [jogo] apareceu [hoje]: conta para o "um por
  /// dia" e anda o rodízio.
  void registrarConviteMostrado(OutroJogo jogo, DateTime hoje) {
    conviteMostradoEm = soData(hoje);
    rodizioDoConvite = PoliticaDeConvite.proximoRodizio(jogo);
    _mudou();
  }

  /// "Agora não" no convite: ele só volta daqui a uma semana.
  void registrarConviteRecusado(DateTime hoje) {
    conviteRecusadoEm = soData(hoje);
    _mudou();
  }

  /// A pessoa tocou em "Conhecer" ou "Baixar": o jogo sai do convite.
  void marcarJogoTocado(String id) {
    if (jogosTocados.add(id)) _mudou();
  }
}
