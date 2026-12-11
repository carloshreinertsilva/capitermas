"""Gera as duas trilhas de fundo do CapiFind! (originais, sintetizadas aqui).

Rode da raiz do projeto:  python tool/gerar_musica.py

Escreve assets/audio/musica/menu.mp3 e assets/audio/musica/fases.mp3.
Precisa de numpy e do ffmpeg (com libmp3lame) no PATH. É determinístico:
a semente é fixa, então rodar de novo dá o mesmo som (o MP3 pode variar
alguns bytes entre versões do ffmpeg).

* menu: acolhedora, 92 bpm, Dó maior, ukulele (Karplus-Strong) com marimba
  cantando por cima, baixo suave e shaker bem discreto. 16 compassos em
  A A' B A (I-vi-IV-V; na B, IV-iii-ii-V7).
* fases: calma e espaçada, 72 bpm, Sol maior pentatônica: kalimba esparsa
  com eco, pad quente bem baixo, sem percussão. 24 compassos em três
  ciclos que se variam, para a repetição não ser percebida.

As duas terminam com a última nota soando e morrendo até o silêncio, e
começam suaves: o MP3 acrescenta um silêncio curto no ponto de repetição,
então a volta soa como uma respiração, não como um corte.

Ao final, o script mede cada arquivo com o ffmpeg (duração, pico,
loudness integrado) e confere que as notas e a energia do espectro estão
na escala pretendida. Os instrumentos também servem a tool/gerar_sons.py.
"""

from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
import wave

import numpy as np

SR = 44100
RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PASTA = os.path.join(RAIZ, "assets", "audio", "musica")

NOMES = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]


def hz(midi: float) -> float:
    return 440.0 * 2 ** ((midi - 69) / 12)


# ---------------------------------------------------------------- envelopes


def suave(n: int) -> np.ndarray:
    """Meia janela de cosseno, de 0 a 1 em n amostras (sem quina)."""
    if n <= 0:
        return np.ones(0)
    return 0.5 - 0.5 * np.cos(np.linspace(0, np.pi, n))


def envelope(n: int, ataque: float, soltura: float) -> np.ndarray:
    """1 no meio, subida e descida em cosseno: nunca começa nem acaba seco."""
    e = np.ones(n)
    a = min(int(ataque * SR), n // 2)
    r = min(int(soltura * SR), n - a)
    if a:
        e[:a] = suave(a)
    if r:
        e[n - r :] *= suave(r)[::-1]
    return e


# -------------------------------------------------------------- instrumentos


def corda(midi: float, dur: float, vel: float, rng, brilho: float = 0.5) -> np.ndarray:
    """Corda dedilhada (Karplus-Strong), afinada exatamente.

    O laço de atraso tem comprimento inteiro; a afinação fina vem de
    reamostrar a nota pronta. Cada bloco de um período é calculado de uma
    vez (só depende de blocos anteriores), então é rápido em numpy.
    """
    f = hz(midi)
    periodo = SR / f
    n_laco = int(periodo - 0.5)
    efetivo = n_laco + 0.5  # o filtro de média atrasa meia amostra
    razao = efetivo / periodo
    total = int(dur * SR * razao) + 2
    # Excitação: ruído suavizado (o dedo, não a palheta) com um pouco de
    # brilho conforme a força do toque.
    ruido = rng.uniform(-1, 1, n_laco)
    for _ in range(int(3 - 2 * brilho * vel)):
        ruido = 0.5 * (ruido + np.roll(ruido, 1))
    ruido -= ruido.mean()
    y = np.zeros(total + n_laco + 1)
    y[: n_laco] = ruido
    perda = 0.996 - 0.004 * (midi - 60) / 24  # agudos morrem mais rápido
    k = n_laco
    while k < len(y):
        fim = min(k + n_laco, len(y))
        idx = np.arange(k, fim)
        y[k:fim] = perda * 0.5 * (y[idx - n_laco] + y[idx - n_laco - 1])
        k = fim
    # Reamostra para a afinação exata.
    t = np.arange(int(dur * SR)) * razao
    t = t[t < len(y) - 1]
    nota = np.interp(t, np.arange(len(y)), y)
    nota *= envelope(len(nota), 0.002, 0.04)
    return nota * vel


def macete(
    midi: float,
    dur: float,
    vel: float,
    parciais=((1.0, 1.0, 1.0), (4.0, 0.30, 0.18), (9.9, 0.07, 0.05)),
    decai: float = 1.1,
) -> np.ndarray:
    """Marimba/kalimba por síntese aditiva: (razão, amplitude, decaimento
    relativo) por parcial. Parciais agudas morrem bem antes da fundamental."""
    f = hz(midi)
    n = int(dur * SR)
    t = np.arange(n) / SR
    s = np.zeros(n)
    for razao, amp, rel in parciais:
        fp = f * razao
        if fp > SR * 0.45:
            continue
        s += amp * np.sin(2 * np.pi * fp * t) * np.exp(-t * decai / max(rel, 1e-3))
    # Ataque macio do macete (sem clique) e fim em zero.
    s *= envelope(n, 0.003, min(0.08, dur / 3))
    return s * vel / sum(p[1] for p in parciais)


def marimba(midi, dur, vel):
    return macete(midi, dur, vel, decai=2.2)


def kalimba(midi, dur, vel):
    # Lingueta: a parcial inarmônica perto de 6x dá o "plim" característico.
    return macete(
        midi,
        dur,
        vel,
        parciais=((1.0, 1.0, 1.0), (2.0, 0.08, 0.5), (6.08, 0.22, 0.12)),
        decai=1.3,
    )


def baixo(midi, dur, vel):
    f = hz(midi)
    n = int(dur * SR)
    t = np.arange(n) / SR
    # Fundamental com 2ª e 3ª harmônicas: ouve-se também no alto-falante do
    # celular, que quase não toca graves.
    s = (
        np.sin(2 * np.pi * f * t)
        + 0.35 * np.sin(2 * np.pi * 2 * f * t)
        + 0.12 * np.sin(2 * np.pi * 3 * f * t)
    )
    s *= np.exp(-t * 1.6) * envelope(n, 0.015, 0.12)
    return s * vel / 1.47


def pad(midis, dur, vel, rng):
    """Acorde sustentado e quente: harmônicas suaves, leve coro, entrada e
    saída lentas."""
    n = int(dur * SR)
    t = np.arange(n) / SR
    s = np.zeros(n)
    for m in midis:
        for desafina in (-0.06, 0.06):
            f = hz(m + desafina)
            fase = rng.uniform(0, 2 * np.pi)
            for h in range(1, 6):
                s += np.sin(2 * np.pi * f * h * t + fase * h) / (h * h)
    s *= envelope(n, min(1.2, dur / 3), min(1.6, dur / 2.5))
    return s * vel / (len(midis) * 2 * 1.46)


def shaker(dur, vel, rng):
    n = int(dur * SR)
    r = rng.uniform(-1, 1, n)
    r = np.diff(r, prepend=0.0)  # passa-altas: só o chiado
    t = np.arange(n) / SR
    env = suave(int(0.012 * SR))
    e = np.exp(-t * 38)
    e[: len(env)] *= env
    return r * e * vel


# --------------------------------------------------------------- mixagem


class Mix:
    """Pista estéreo: cada nota entra com volume e posição no panorama."""

    def __init__(self, segundos: float):
        self.l = np.zeros(int(segundos * SR))
        self.r = np.zeros(int(segundos * SR))

    def por(self, som: np.ndarray, inicio: float, pan: float = 0.0, ganho=1.0):
        i = max(0, int(inicio * SR))
        fim = min(len(self.l), i + len(som))
        som = som[: fim - i] * ganho
        ang = (pan + 1) * np.pi / 4
        self.l[i:fim] += som * np.cos(ang)
        self.r[i:fim] += som * np.sin(ang)

    def estereo(self):
        return np.stack([self.l, self.r])


def eco(st: np.ndarray, atraso: float, retorno: float, vezes: int, abafa=0.5):
    """Eco com repetições cada vez mais baixas e mais abafadas, alternando
    os lados (pingue-pongue suave)."""
    out = st.copy()
    d = int(atraso * SR)
    cur = st.copy()
    # Passa-baixas curto (média exponencial): abafa a cada repetição.
    nucleo = (1 - abafa) * abafa ** np.arange(12)
    for k in range(1, vezes + 1):
        cur = np.stack([np.convolve(cur[c], nucleo)[: cur.shape[1]] for c in range(2)])
        cur = cur[::-1] * retorno  # troca os lados
        out[:, k * d :] += cur[:, : out.shape[1] - k * d]
    return out


def reverb(st: np.ndarray, segundos: float, mistura: float, rng) -> np.ndarray:
    """Sala pequena e macia: convolução com ruído que decai, diferente em
    cada lado, com os agudos morrendo antes."""
    n = int(segundos * SR)
    t = np.arange(n) / SR
    out = np.zeros_like(st)
    tam = 1 << int(np.ceil(np.log2(st.shape[1] + n)))
    for c in range(2):
        ir = rng.normal(0, 1, n) * np.exp(-t * 6.9 / segundos)
        # abafa a cauda: suaviza mais conforme o tempo passa
        ir = np.convolve(ir, np.ones(6) / 6, mode="same")
        ir[: int(0.012 * SR)] = 0  # pré-atraso
        ir /= np.sqrt(np.sum(ir**2))
        Y = np.fft.irfft(np.fft.rfft(st[c], tam) * np.fft.rfft(ir, tam), tam)
        out[c] = Y[: st.shape[1]]
    return st * (1 - mistura * 0.4) + out * mistura


# ----------------------------------------------------------- utilidades


def humano(rng, tempo=0.008, vel=0.1):
    """Pequenas variações de tempo (s) e de força."""
    return rng.uniform(-tempo, tempo), 1 + rng.uniform(-vel, vel)


def acabar(st: np.ndarray, fim: float, desce: float) -> np.ndarray:
    """Corta em [fim] segundos com a cauda descendo até zero em [desce] s e
    começo de 20 ms subindo do zero."""
    n = int(fim * SR)
    st = st[:, :n].copy()
    st[:, : int(0.02 * SR)] *= suave(int(0.02 * SR))
    d = int(desce * SR)
    st[:, n - d :] *= suave(d)[::-1] ** 2
    return st


def salvar_wav(caminho: str, st: np.ndarray):
    pico = np.max(np.abs(st))
    st = st / pico * 0.5  # folga; o loudnorm ajusta o nível final
    dados = (np.clip(st.T, -1, 1) * 32767).astype("<i2")
    with wave.open(caminho, "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(dados.tobytes())


def ffmpeg(*args) -> str:
    r = subprocess.run(
        ["ffmpeg", "-hide_banner", "-nostats", *args],
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
    )
    if r.returncode != 0:
        sys.exit(r.stderr)
    return r.stderr


def para_mp3(wav: str, mp3: str):
    """Normaliza em duas passagens (loudnorm, -16 LUFS, pico -1,5 dBTP) e
    exporta MP3 estéreo 44,1 kHz a 128 kbps."""
    alvo = "I=-16:TP=-1.5:LRA=11"
    log = ffmpeg("-i", wav, "-af", f"loudnorm={alvo}:print_format=json", "-f", "null", "-")
    m = json.loads(log[log.rindex("{") : log.rindex("}") + 1])
    filtro = (
        f"loudnorm={alvo}:measured_I={m['input_i']}:measured_TP={m['input_tp']}"
        f":measured_LRA={m['input_lra']}:measured_thresh={m['input_thresh']}"
        f":offset={m['target_offset']}:linear=true"
    )
    ffmpeg(
        "-y", "-i", wav, "-af", filtro, "-ar", str(SR), "-ac", "2",
        "-c:a", "libmp3lame", "-b:a", "128k", "-map_metadata", "-1",
        "-fflags", "+bitexact", "-flags:a", "+bitexact", mp3,
    )


def medir(mp3: str) -> dict:
    log = ffmpeg("-i", mp3, "-af", "ebur128=peak=true,astats=metadata=0", "-f", "null", "-")
    integ = float(re.findall(r"I:\s+(-?[\d.]+) LUFS", log)[-1])
    tp = float(re.findall(r"Peak:\s+(-?[\d.inf]+) dBFS", log)[-1])
    picos = [float(x) for x in re.findall(r"Peak level dB:\s+(-?[\d.]+)", log)]
    dur = re.search(r"Duration: (\d+):(\d+):([\d.]+)", log)
    seg = int(dur[1]) * 3600 + int(dur[2]) * 60 + float(dur[3])
    return {
        "duracao_s": round(seg, 2),
        "loudness_lufs": integ,
        "true_peak_dbtp": tp,
        "pico_amostra_dbfs": max(picos) if picos else None,
        "tamanho_kb": round(os.path.getsize(mp3) / 1024, 1),
    }


def energia_na_escala(mp3: str, escala: set[int]) -> float:
    """Fração da energia tonal (80 Hz a 2 kHz) que cai em notas da escala,
    lendo o MP3 de volta (cromagrama simples por FFT)."""
    with tempfile.TemporaryDirectory() as tmp:
        w = os.path.join(tmp, "x.wav")
        ffmpeg("-y", "-i", mp3, "-ac", "1", "-ar", str(SR), w)
        with wave.open(w) as f:
            x = np.frombuffer(f.readframes(f.getnframes()), "<i2") / 32768
    janela = 8192
    croma = np.zeros(12)
    freqs = np.fft.rfftfreq(janela, 1 / SR)
    faixa = (freqs > 80) & (freqs < 2000)
    pc = (np.round(12 * np.log2(freqs[faixa] / 440) + 69).astype(int)) % 12
    for i in range(0, len(x) - janela, janela // 2):
        esp = np.abs(np.fft.rfft(x[i : i + janela] * np.hanning(janela))) ** 2
        np.add.at(croma, pc, esp[faixa])
    return float(sum(croma[p] for p in escala) / croma.sum())


# --------------------------------------------------------------- menu

MENU_BPM = 92
DO_MAIOR = {0, 2, 4, 5, 7, 9, 11}

# Ukulele (afinação GCEA, sol agudo): notas das cordas 4-3-2-1.
UKE = {
    "C": (67, 60, 64, 72),
    "Am": (69, 60, 64, 69),
    "F": (69, 60, 65, 69),
    "G": (67, 62, 67, 71),
    "Em": (67, 64, 67, 71),
    "Dm": (69, 62, 65, 69),
    "G7": (67, 62, 65, 71),
}
RAIZ_BAIXO = {"C": 48, "Am": 45, "F": 41, "G": 43, "Em": 40, "Dm": 50, "G7": 43}

# Um acorde por compasso (no 15, dois). A A' B A.
MENU_ACORDES = [
    ["C"], ["Am"], ["F"], ["G"],
    ["C"], ["Am"], ["F"], ["G"],
    ["F"], ["Em"], ["Dm"], ["G7"],
    ["C"], ["Am"], ["F", "G"], ["C"],
]

# Melodia da marimba: (tempo no compasso, duração em tempos, nota MIDI).
_A1 = [(0, 1, 76), (1, 1, 79), (2, 0.5, 81), (2.5, 0.5, 79), (3, 1, 76)]
_A2 = [(0, 1.5, 72), (1.5, 0.5, 74), (2, 1, 76), (3, 1, 72)]
_A3 = [(0, 1.5, 81), (1.5, 0.5, 79), (2, 1, 77), (3, 1, 72)]
_A4 = [(0, 1, 74), (1, 1, 71), (2, 2, 74)]
MENU_MELODIA = [
    _A1, _A2, _A3, _A4,
    # A': a mesma ideia, subindo até o dó agudo e pousando no sol.
    [(0, 1, 76), (1, 1, 79), (2, 0.5, 84), (2.5, 0.5, 81), (3, 1, 79)],
    [(0, 1, 76), (1, 1, 72), (2, 1.5, 69), (3.5, 0.5, 72)],
    [(0, 1, 77), (1, 0.5, 76), (1.5, 0.5, 74), (2, 1, 72), (3, 1, 69)],
    [(0, 1, 71), (1, 1, 74), (2, 2, 79)],
    # B: desce por graus, mais cantada.
    [(0, 1.5, 81), (1.5, 0.5, 79), (2, 1, 77), (3, 1, 81)],
    [(0, 1.5, 79), (1.5, 0.5, 76), (2, 1, 71), (3, 1, 76)],
    [(0, 1.5, 77), (1.5, 0.5, 76), (2, 1, 74), (3, 1, 77)],
    [(0, 1, 79), (1, 1, 77), (2, 1, 74), (3, 1, 71)],
    # A final, fechando no dó.
    _A1, _A2,
    [(0, 1, 77), (1, 1, 76), (2, 1, 74), (3, 1, 71)],
    [(0, 3, 72)],
]

# Batida do ukulele: (tempo, para baixo?, força). B - B C - C B C.
BATIDA = [(0, True, 1.0), (1, True, 0.75), (1.5, False, 0.5), (2.5, False, 0.55),
          (3, True, 0.8), (3.5, False, 0.5)]


def gerar_menu(rng) -> tuple[np.ndarray, list[int], float]:
    tempo = 60 / MENU_BPM
    compassos = len(MENU_ACORDES)
    fim_musica = compassos * 4 * tempo
    # Começa 150 ms depois do zero: a primeira batida entra inteira, sem
    # ataque cortado no ponto de repetição.
    atraso = 0.15
    total = atraso + fim_musica + 1.4
    uke, mar, bx, shk = Mix(total + 3), Mix(total + 3), Mix(total + 3), Mix(total + 3)
    notas = []
    for b, acordes in enumerate(MENU_ACORDES):
        ini = atraso + b * 4 * tempo
        ultimo = b == compassos - 1
        for k, nome in enumerate(acordes):
            meio = 4 / len(acordes)
            golpes = [(0, True, 0.9)] if ultimo else [
                g for g in BATIDA if k * meio <= g[0] < (k + 1) * meio
            ]
            if len(acordes) == 2:
                golpes = [(k * 2, True, 0.9), (k * 2 + 1, True, 0.6), (k * 2 + 1.5, False, 0.45)]
            for beat, desce, forca in golpes:
                cordas = UKE[nome] if desce else UKE[nome][::-1]
                dj, dv = humano(rng)
                dur = 4.5 if ultimo else 1.6
                for i, m in enumerate(cordas):
                    # O dedo passa pelas cordas em ~45 ms.
                    t = ini + beat * tempo + dj + i * 0.014
                    uke.por(corda(m, dur, forca * dv * (0.85 + 0.05 * i), rng),
                            t, pan=-0.35 + 0.1 * i)
                    notas.append(m)
            # Baixo: fundamental no 1 e quinta no 3 (só a fundamental no fim).
            r = RAIZ_BAIXO[nome]
            pos = [(k * meio, r)]
            if len(acordes) == 1 and not ultimo:
                pos.append((2, r + 7 if r + 7 <= 52 else r - 5))
            for beat, m in pos:
                dj, dv = humano(rng, 0.005, 0.06)
                d = 3.5 if ultimo else 1.8
                bx.por(baixo(m, d, 0.9 * dv), ini + beat * tempo + dj)
                notas.append(m)
        for beat, dur, m in MENU_MELODIA[b]:
            dj, dv = humano(rng)
            d = max(dur * tempo + 0.6, 1.2)
            if ultimo:
                d = 4.0
            acento = 1.0 if beat in (0, 2) else 0.85
            mar.por(marimba(m, d, acento * dv), ini + beat * tempo + dj, pan=0.15)
            notas.append(m)
        # Shaker em colcheias, mais forte no contratempo; para no último.
        if not ultimo:
            for i in range(8):
                dj, dv = humano(rng, 0.006, 0.25)
                forca = 0.55 if i % 2 else 0.3
                shk.por(shaker(0.12, forca * dv, rng), ini + i * tempo / 2 + dj, pan=0.45)
    st = (
        uke.estereo() * 0.42
        + mar.estereo() * 0.55
        + bx.estereo() * 0.34
        + shk.estereo() * 0.05
    )
    st = reverb(st, 1.8, 0.22, rng)
    return acabar(st, total, 2.0), notas, total


# --------------------------------------------------------------- fases

FASES_BPM = 72
SOL_PENTA = {7, 9, 11, 2, 4}  # sol lá si ré mi
ESCALA_SOL = [55, 57, 59, 62, 64]  # uma oitava a partir do sol 3


def grau(g: int) -> int:
    """Grau da pentatônica de sol (0 = sol 3), em qualquer oitava."""
    return ESCALA_SOL[g % 5] + 12 * (g // 5)


# Pads de dois compassos, só com notas da pentatônica (sem o dó nem o fá#).
PADS = {
    "G": (43, 55, 62, 69, 71),  # sol com 9ª
    "Em": (40, 52, 59, 62, 67),  # mi menor com 7ª
    "Asus": (45, 52, 59, 62, 64),  # lá suspenso
    "Dsus": (38, 50, 57, 64, 71),  # ré com 9ª e 6ª
}
CICLOS = [
    ["G", "Em", "Asus", "Dsus"],
    ["G", "Asus", "Em", "Dsus"],
    ["Em", "G", "Asus", "G"],
]

# Motivos (tempo, duração em tempos, passo em graus a partir de uma âncora).
MOTIVOS = [
    [(0, 1, 0), (1, 1, 1), (2, 2, 2)],
    [(0, 1.5, 2), (1.5, 0.5, 1), (2, 2, 0)],
    [(0, 1, 0), (1.5, 1, 2), (3, 1, 3), (4, 3, 1)],
    [(0, 2, 4), (2, 1, 2), (3, 3, 1)],
    [(0, 0.5, 0), (0.5, 0.5, 1), (1, 2, 2), (3, 1, -1)],
]


def gerar_fases(rng) -> tuple[np.ndarray, list[int], float]:
    tempo = 60 / FASES_BPM
    compassos = 24
    fim_musica = compassos * 4 * tempo
    total = fim_musica + 3.0
    kal, pd, bx = Mix(total + 6), Mix(total + 6), Mix(total + 6)
    notas = []
    # Pads e baixo bem baixos, mudando a cada dois compassos.
    sequencia = [c for ciclo in CICLOS for c in ciclo]
    for i, nome in enumerate(sequencia):
        ini = i * 8 * tempo
        ultimo = i == len(sequencia) - 1
        nome = "G" if ultimo else nome
        dur = 8 * tempo + (3.0 if ultimo else 1.4)
        acorde = PADS[nome]
        pd.por(pad(acorde[1:], dur, 0.9, rng), ini - 0.2)
        bx.por(baixo(acorde[0] + 12, dur * 0.8, 0.5), ini + 0.05)
        notas.extend(acorde)
    # Kalimba: frases curtas separadas por silêncio. A âncora passeia pela
    # escala, e cada frase escolhe um motivo e às vezes o varia.
    ancora = 5  # sol 4
    beat = 2.0
    fim_frases = (compassos - 2) * 4
    while beat < fim_frases:
        motivo = MOTIVOS[rng.integers(len(MOTIVOS))]
        alvo = ancora + int(rng.integers(-2, 3))
        ancora = int(np.clip(alvo, 3, 9))
        variar = rng.random() < 0.4
        for b, d, passo in motivo:
            if variar and rng.random() < 0.3:
                passo += int(rng.choice([-1, 1]))
            m = grau(ancora + passo)
            dj, dv = humano(rng, 0.012, 0.15)
            t = (beat + b) * tempo + dj
            kal.por(kalimba(m, max(d * tempo + 1.5, 2.2), 0.8 * dv), t,
                    pan=float(rng.uniform(-0.4, 0.4)))
            notas.append(m)
            # De vez em quando, uma nota uma oitava abaixo, bem leve.
            if rng.random() < 0.15:
                kal.por(kalimba(m - 12, 2.5, 0.35 * dv), t + 0.01, pan=0.0)
                notas.append(m - 12)
        comprimento = max(b + d for b, d, _ in motivo)
        beat += comprimento + float(rng.choice([2, 3, 4, 5]))
    # Fecho: ré-si-sol descendo, soando até o fim.
    fecho_ini = (compassos - 2) * 4 + 0.5
    for k, m in enumerate((74, 71, 67)):
        t = (fecho_ini + k * 1.5) * tempo
        kal.por(kalimba(m, 5.0, 0.75), t, pan=0.1 * (k - 1))
        notas.append(m)
    k_st = eco(kal.estereo(), atraso=tempo * 0.75, retorno=0.32, vezes=4)
    st = k_st * 0.55 + pd.estereo() * 0.16 + bx.estereo() * 0.14
    st = reverb(st, 2.6, 0.35, rng)
    return acabar(st, total, 3.0), notas, total


# --------------------------------------------------------------- principal


def conferir_escala(nome: str, notas: list[int], escala: set[int]):
    fora = sorted({NOMES[n % 12] for n in notas if n % 12 not in escala})
    if fora:
        sys.exit(f"{nome}: notas fora da escala: {fora}")
    usadas = sorted({n % 12 for n in notas})
    print(f"  notas usadas ({len(notas)}): {' '.join(NOMES[p] for p in usadas)}"
          " (todas na escala)")


def main():
    os.makedirs(PASTA, exist_ok=True)
    trilhas = [
        ("menu", gerar_menu, DO_MAIOR, 20251210),
        ("fases", gerar_fases, SOL_PENTA, 20251211),
    ]
    with tempfile.TemporaryDirectory() as tmp:
        for nome, gerar, escala, semente in trilhas:
            rng = np.random.default_rng(semente)
            st, notas, _ = gerar(rng)
            print(f"{nome}:")
            conferir_escala(nome, notas, escala)
            wav = os.path.join(tmp, f"{nome}.wav")
            salvar_wav(wav, st)
            mp3 = os.path.join(PASTA, f"{nome}.mp3")
            para_mp3(wav, mp3)
            m = medir(mp3)
            m["energia_na_escala"] = round(energia_na_escala(mp3, escala), 3)
            for k, v in m.items():
                print(f"  {k}: {v}")
            if m["true_peak_dbtp"] > -1.0:
                sys.exit(f"{nome}: pico alto demais")


if __name__ == "__main__":
    main()
