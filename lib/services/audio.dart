import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'progresso.dart';

/// As duas trilhas de fundo (`assets/audio/musica/`, geradas por
/// `tool/gerar_musica.py`; veja o CREDITOS.md de lá).
enum Trilha {
  /// Fora da partida: início, fases, fase do dia, loja, configurações.
  menu('audio/musica/menu.mp3'),

  /// Dentro da partida (e na tela de vitória que vem logo depois).
  fases('audio/musica/fases.mp3');

  const Trilha(this.arquivo);

  /// Caminho dentro de `assets/`.
  final String arquivo;
}

/// Os efeitos sonoros (`assets/audio/`, gerados por `tool/gerar_sons.py`).
enum Som {
  /// Folhinha marcada (ou tirada).
  toque,

  /// Capivara colocada.
  capivara,

  /// Capivara na casa errada.
  erro,

  /// Dica pedida.
  dica,

  /// Fase concluída.
  vitoria,

  /// Botão grande tocado.
  botao;

  String get arquivo => 'audio/$name.wav';
}

/// Quem toca de verdade: o [MotorAudioplayers] no aparelho e no navegador,
/// o [MotorMudo] nos testes. Só sabe tocar; quando e o quê decide o
/// [Audio]. Nenhum método pode lançar erro: um som que falha fica mudo.
abstract class MotorDeAudio {
  /// Pré-carrega os arquivos (na tela de carregamento).
  Future<void> preparar();

  /// Faz [trilha] aparecer, do ponto onde parou (ou do começo), subindo até
  /// [volume] em [em].
  void surgir(Trilha trilha, double volume, Duration em);

  /// Faz [trilha] sumir em [em] e a deixa pausada (sem perder o ponto).
  void sumir(Trilha trilha, Duration em);

  /// Abaixa [trilha] para [volume] por [por] e depois volta a [volumeNormal]
  /// (para o jingle da vitória aparecer).
  void abaixar(Trilha trilha, double volume, double volumeNormal, Duration por);

  void efeito(Som som, double volume);

  void dispose();
}

/// A música e os sons do jogo: qual trilha toca (a do grupo da tela
/// atual), as trocas com fade, os interruptores das configurações, os
/// anúncios e o app em segundo plano.
class Audio {
  Audio({required this.progresso, required this.motor, bool? liberado})
    : _liberado = liberado ?? !kIsWeb {
    progresso.addListener(_aplicar);
  }

  final Progresso progresso;
  final MotorDeAudio motor;

  /// Volumes padrão: a música baixinha, os efeitos um pouco acima.
  static const volumeDaMusica = 0.35;
  static const volumeDosEfeitos = 0.7;

  /// Duração da troca de trilha.
  static const troca = Duration(milliseconds: 400);

  /// Partidas abertas (a próxima fase entra antes de a anterior sair).
  int _partidas = 0;
  bool _comecou = false;
  bool _fora = false;
  bool _emAnuncio = false;

  /// No navegador, só depois do primeiro toque (política de autoplay).
  bool _liberado;

  Trilha? _tocando;

  /// A trilha que está tocando agora (null = nenhuma).
  Trilha? get tocando => _tocando;

  /// A trilha do grupo da tela atual.
  Trilha get pedida => _partidas > 0 ? Trilha.fases : Trilha.menu;

  Trilha? get _alvo {
    if (!_comecou || !_liberado || _fora || _emAnuncio) return null;
    if (!progresso.musica) return null;
    return pedida;
  }

  /// A tela inicial apareceu: a música do menu pode começar.
  void comecar() {
    _comecou = true;
    _aplicar();
  }

  /// Pré-carrega os arquivos, sem nunca falhar nem demorar demais.
  Future<void> preparar() async {
    try {
      await motor.preparar().timeout(const Duration(seconds: 4));
    } catch (e) {
      debugPrint('Áudio: $e');
    }
  }

  /// Primeiro toque na tela (no navegador, libera o som).
  void liberar() {
    if (_liberado) return;
    _liberado = true;
    _aplicar();
  }

  void entrarNaPartida() {
    _partidas++;
    _aplicar();
  }

  void sairDaPartida() {
    if (_partidas > 0) _partidas--;
    _aplicar();
  }

  /// O app foi para segundo plano (true) ou voltou (false).
  void emSegundoPlano(bool fora) {
    if (_fora == fora) return;
    _fora = fora;
    _aplicar(rapido: fora);
  }

  /// Um anúncio de tela cheia abriu (true) ou fechou (false).
  void emAnuncio(bool aberto) {
    if (_emAnuncio == aberto) return;
    _emAnuncio = aberto;
    _aplicar(rapido: aberto);
  }

  void tocar(Som som) {
    if (!progresso.som || !_liberado) return;
    motor.efeito(som, volumeDosEfeitos);
    final t = _tocando;
    if (som == Som.vitoria && t != null) {
      motor.abaixar(
        t,
        volumeDaMusica * 0.3,
        volumeDaMusica,
        const Duration(milliseconds: 1800),
      );
    }
  }

  void _aplicar({bool rapido = false}) {
    final alvo = _alvo;
    if (alvo == _tocando) return;
    final antes = _tocando;
    if (antes != null) motor.sumir(antes, rapido ? Duration.zero : troca);
    if (alvo != null) motor.surgir(alvo, volumeDaMusica, troca);
    _tocando = alvo;
  }

  void dispose() {
    progresso.removeListener(_aplicar);
    motor.dispose();
  }
}

/// Sem som: os testes de widget e quem não tem áudio. Guarda o que teria
/// tocado, para os testes conferirem.
class MotorMudo implements MotorDeAudio {
  /// "surgir:menu", "sumir:fases", "efeito:capivara"...
  final List<String> chamadas = [];

  @override
  Future<void> preparar() async {}

  @override
  void surgir(Trilha trilha, double volume, Duration em) =>
      chamadas.add('surgir:${trilha.name}');

  @override
  void sumir(Trilha trilha, Duration em) =>
      chamadas.add('sumir:${trilha.name}');

  @override
  void abaixar(
    Trilha trilha,
    double volume,
    double volumeNormal,
    Duration por,
  ) => chamadas.add('abaixar:${trilha.name}');

  @override
  void efeito(Som som, double volume) => chamadas.add('efeito:${som.name}');

  @override
  void dispose() {}
}

/// Áudio de verdade com o pacote audioplayers (Android, iPhone e web).
class MotorAudioplayers implements MotorDeAudio {
  /// Respeita o som do aparelho: no iPhone, categoria "ambient" (obedece à
  /// chave de silêncio e toca junto com a música do jogador); no Android,
  /// sem pedir o foco de áudio (não interrompe música nem podcast).
  static final _contexto = AudioContext(
    iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.music,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    ),
  );

  /// Dois tocadores por efeito: o mesmo som pode se sobrepor (folhinhas
  /// arrastadas).
  static const _porSom = 2;

  static const _passo = Duration(milliseconds: 40);

  final _musicas = <Trilha, AudioPlayer>{};
  final _volumes = <Trilha, double>{};
  final _rampas = <Trilha, Timer>{};
  final _voltas = <Trilha, Timer>{};

  /// Trilhas que este motor mandou pausar. O estado do tocador só muda
  /// quando o aparelho responde: quem pausa e retoma em seguida ainda o vê
  /// "tocando", e sem isto a trilha ficava parada com o volume alto.
  final _pausadas = <Trilha>{};
  final _efeitos = <Som, List<AudioPlayer>>{};
  final _proximo = <Som, int>{};
  Future<void>? _preparando;

  Future<void> _configurar(AudioPlayer p) async {
    if (!kIsWeb) await p.setAudioContext(_contexto);
  }

  @override
  Future<void> preparar() => _preparando ??= _preparar();

  Future<void> _preparar() async {
    try {
      if (!kIsWeb) await AudioPlayer.global.setAudioContext(_contexto);
    } catch (e) {
      debugPrint('Áudio (contexto): $e');
    }
    for (final som in Som.values) {
      final lista = <AudioPlayer>[];
      for (var i = 0; i < _porSom; i++) {
        try {
          final p = AudioPlayer()
            // Efeito curto não precisa da posição (no modo de baixa latência
            // ela seria consultada a cada quadro).
            ..positionUpdater = null;
          await _configurar(p);
          if (!kIsWeb) await p.setPlayerMode(PlayerMode.lowLatency);
          await p.setReleaseMode(ReleaseMode.stop);
          await p.setSource(AssetSource(som.arquivo));
          lista.add(p);
        } catch (e) {
          debugPrint('Áudio (${som.name}): $e');
        }
      }
      _efeitos[som] = lista;
    }
    for (final t in Trilha.values) {
      await _musica(t);
    }
  }

  Future<AudioPlayer?> _musica(Trilha t) async {
    final atual = _musicas[t];
    if (atual != null) return atual;
    try {
      final p = AudioPlayer();
      _musicas[t] = p;
      await _configurar(p);
      await p.setReleaseMode(ReleaseMode.loop);
      await p.setVolume(0);
      await p.setSource(AssetSource(t.arquivo));
      return p;
    } catch (e) {
      debugPrint('Áudio (${t.name}): $e');
      return null;
    }
  }

  @override
  void surgir(Trilha trilha, double volume, Duration em) {
    _voltas.remove(trilha)?.cancel();
    unawaited(() async {
      try {
        final p = await _musica(trilha);
        if (p == null) return;
        if (_pausadas.remove(trilha) || p.state != PlayerState.playing) {
          await p.setVolume(_volumes[trilha] ?? 0);
          await p.resume();
        }
        _rampa(trilha, volume, em);
      } catch (e) {
        debugPrint('Áudio: $e');
      }
    }());
  }

  @override
  void sumir(Trilha trilha, Duration em) {
    _voltas.remove(trilha)?.cancel();
    _rampa(
      trilha,
      0,
      em,
      depois: () {
        final p = _musicas[trilha];
        if (p == null) return;
        _pausadas.add(trilha);
        _seguro(p.pause());
      },
    );
  }

  @override
  void abaixar(
    Trilha trilha,
    double volume,
    double volumeNormal,
    Duration por,
  ) {
    _rampa(trilha, volume, const Duration(milliseconds: 150));
    _voltas.remove(trilha)?.cancel();
    _voltas[trilha] = Timer(por, () {
      _voltas.remove(trilha);
      _rampa(trilha, volumeNormal, const Duration(milliseconds: 900));
    });
  }

  /// Leva o volume de [trilha] até [alvo] em [em], em passos de 40 ms.
  void _rampa(Trilha trilha, double alvo, Duration em, {VoidCallback? depois}) {
    _rampas.remove(trilha)?.cancel();
    final p = _musicas[trilha];
    if (p == null) return;
    final inicio = _volumes[trilha] ?? 0;
    final passos = em.inMilliseconds ~/ _passo.inMilliseconds;
    if (passos <= 0) {
      _volumes[trilha] = alvo;
      _seguro(p.setVolume(alvo));
      depois?.call();
      return;
    }
    var i = 0;
    _rampas[trilha] = Timer.periodic(_passo, (t) {
      i++;
      // Curva em S: a troca soa mais natural que uma reta.
      final x = i / passos;
      final v = inicio + (alvo - inicio) * (x * x * (3 - 2 * x));
      _volumes[trilha] = v;
      _seguro(p.setVolume(v));
      if (i >= passos) {
        t.cancel();
        _rampas.remove(trilha);
        depois?.call();
      }
    });
  }

  @override
  void efeito(Som som, double volume) {
    final lista = _efeitos[som];
    if (lista == null || lista.isEmpty) return;
    final i = _proximo[som] ?? 0;
    _proximo[som] = (i + 1) % lista.length;
    final p = lista[i];
    unawaited(() async {
      try {
        await p.stop();
        await p.setVolume(volume);
        await p.resume();
      } catch (e) {
        debugPrint('Áudio (${som.name}): $e');
      }
    }());
  }

  static void _seguro(Future<void>? f) =>
      unawaited(f?.catchError((Object e) => debugPrint('Áudio: $e')));

  @override
  void dispose() {
    for (final t in [..._rampas.values, ..._voltas.values]) {
      t.cancel();
    }
    for (final p in [
      ..._musicas.values,
      for (final l in _efeitos.values) ...l,
    ]) {
      _seguro(p.dispose());
    }
  }
}
