"""Gera os efeitos sonoros do CapiFind! (WAVs curtos, mono, sintetizados).

Rode da raiz do projeto:  python tool/gerar_sons.py

Usa os mesmos instrumentos da trilha (tool/gerar_musica.py: marimba,
kalimba e ukulele), para os sons combinarem com a música. Todos sobem e
descem do zero (sem estalo) e ficam bem abaixo do pico. Determinístico.

* toque: folhinha marcada (um "tic" de madeira bem curto e leve)
* capivara: capivara colocada (duas notas de marimba subindo)
* erro: capivara na casa errada (duas notas graves e abafadas descendo)
* dica: três notas de kalimba, brilhantes
* vitoria: fase concluída (jingle de ~1,5 s: ukulele e marimba)
* botao: toque num botão (um "toc" de marimba bem curto)
"""

import os
import wave

import numpy as np

from gerar_musica import SR, corda, envelope, kalimba, marimba, suave

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PASTA = os.path.join(RAIZ, "assets", "audio")


def juntar(partes, dur):
    """partes: (início em s, som). Devolve a soma, com [dur] segundos."""
    out = np.zeros(int(dur * SR))
    for ini, som in partes:
        i = int(ini * SR)
        fim = min(len(out), i + len(som))
        out[i:fim] += som[: fim - i]
    return out


def abafar(x, vezes=3):
    for _ in range(vezes):
        x = 0.5 * (x + np.concatenate([[0.0], x[:-1]]))
    return x


def salvar(nome, x, pico_db):
    # Começo e fim em zero, com rampas curtas de cosseno.
    x = x * envelope(len(x), 0.002, min(0.03, len(x) / SR / 4))
    x = x / np.max(np.abs(x)) * 10 ** (pico_db / 20)
    dados = (x * 32767).astype("<i2")
    with wave.open(os.path.join(PASTA, f"{nome}.wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(dados.tobytes())
    print(f"{nome}.wav: {len(x) / SR:.2f} s, pico {pico_db} dBFS, "
          f"{os.path.getsize(os.path.join(PASTA, nome + '.wav')) / 1024:.0f} KB")


def main():
    rng = np.random.default_rng(7)
    os.makedirs(PASTA, exist_ok=True)

    # Folhinha: tic de madeira agudo, curtíssimo, com um sopro de ar.
    tic = marimba(91, 0.09, 1.0) * np.exp(-np.arange(int(0.09 * SR)) / SR * 40)
    ar = abafar(rng.uniform(-1, 1, int(0.03 * SR)), 2) * suave(int(0.03 * SR))[::-1]
    salvar("toque", juntar([(0, tic), (0, ar * 0.15)], 0.1), -9)

    # Capivara: sol 5 e ré 6, marimba.
    salvar("capivara", juntar([(0, marimba(79, 0.3, 0.8)), (0.07, marimba(86, 0.32, 1.0))], 0.4), -6)

    # Erro: mi 4 e dó 4, abafados (sem nada estridente).
    erro = juntar([(0, marimba(64, 0.25, 1.0)), (0.11, marimba(60, 0.3, 0.9))], 0.42)
    salvar("erro", abafar(erro, 6), -8)

    # Dica: mi, sol, si na kalimba, subindo.
    salvar("dica", juntar([(0.06 * k, kalimba(m, 0.55, 0.8 + 0.1 * k)) for k, m in enumerate((76, 79, 83))], 0.7), -8)

    # Vitória: uma batida de ukulele em dó e a marimba subindo até o dó
    # agudo, que fica soando.
    tempo = 0.14
    partes = []
    for i, m in enumerate((60, 64, 67, 72)):
        partes.append((0.012 * i, corda(m, 1.5, 0.55, rng)))
        partes.append((0.42 + 0.012 * i, corda(m, 1.1, 0.45, rng)))
    for k, m in enumerate((72, 76, 79)):
        partes.append((k * tempo, marimba(m, 0.5, 0.9)))
    partes.append((3 * tempo, marimba(84, 1.1, 1.0)))
    partes.append((3 * tempo + 0.01, kalimba(91, 0.9, 0.25)))
    salvar("vitoria", juntar(partes, 1.55), -4)

    # Botão: toc curto de marimba.
    toc = marimba(84, 0.08, 1.0) * np.exp(-np.arange(int(0.08 * SR)) / SR * 30)
    salvar("botao", toc, -12)


if __name__ == "__main__":
    main()
