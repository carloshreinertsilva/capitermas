"""Gera as capturas de tela das lojas a partir do jogo de verdade.

Uso (na raiz do projeto):

    python tool/gerar_capturas.py --playwright <pasta com node_modules/playwright>

Passos:
1. `dart run tool/passos_da_fase.dart 39`: os passos lógicos da fase usada
   na partida e na dica (para montar um tabuleiro no meio do caminho);
2. `flutter build web --dart-define=TESTE=true` (liga a árvore de
   acessibilidade, que o script usa para achar as casas e os botões);
3. sobe um servidor local em build/web e roda tool/capturas_navegador.js
   (Playwright + Chromium), que tira as telas cruas em build/capturas/;
4. monta as imagens finais com o Pillow: fundo da paleta do jogo, uma frase
   curta no topo e a tela com cantos arredondados e sombra.

O Playwright não é dependência do projeto. Instale numa pasta fora do
repositório, uma vez:

    mkdir C:\\tmp\\pw && cd C:\\tmp\\pw && npm i playwright && npx playwright install chromium

Saída:
- docs/loja/capturas/play/<idioma>/NN-*.png       (1080 x 1920, Google Play)
- docs/loja/capturas/app-store/<idioma>/NN-*.png  (1290 x 2796, App Store 6,7"/6,9")

Opções: --sem-build (usa o build/web que já existe), --so-compor (só refaz a
montagem a partir das telas cruas de build/capturas/).
"""

import argparse
import functools
import http.server
import os
import subprocess
import sys
import threading
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

RAIZ = Path(__file__).resolve().parent.parent
BRUTAS = RAIZ / 'build' / 'capturas'
DESTINO = RAIZ / 'docs' / 'loja' / 'capturas'
FASE = 39
PORTA = 8765

FONTE_TITULO = RAIZ / 'assets' / 'fonts' / 'LilitaOne-Regular.ttf'

# Cores do jogo (lib/ui/tema.dart).
CREME = (255, 244, 226)
PESSEGO = (255, 199, 161)
ENTARDECER = (247, 176, 140)
TINTA = (74, 44, 29)
MADEIRA = (154, 98, 64)
MADEIRA_ESCURA = (110, 64, 41)

# Tamanho final de cada loja.
TAMANHOS = {
    'play': (1080, 1920),
    'app-store': (1290, 2796),
}

# Frase do topo de cada tela (curtas: até ~30 caracteres). Só descrevem o
# que o jogo já tem.
FRASES = {
    '01-partida': {
        'pt-BR': 'Só lógica, sem chute',
        'en-US': 'Pure logic, no guessing',
        'es-419': 'Solo lógica, sin azar',
    },
    '02-dica': {
        'pt-BR': 'Dicas que explicam o porquê',
        'en-US': 'Hints that explain why',
        'es-419': 'Pistas que explican el porqué',
    },
    '03-fases': {
        'pt-BR': '60 fases nas termas',
        'en-US': '60 levels at the hot springs',
        'es-419': '60 niveles en las termas',
    },
    '04-vitoria': {
        'pt-BR': 'Sem erros, três estrelas',
        'en-US': 'No mistakes, three stars',
        'es-419': 'Sin errores, tres estrellas',
    },
    '05-fase-do-dia': {
        'pt-BR': 'Uma fase nova todo dia',
        'en-US': 'A new puzzle every day',
        'es-419': 'Un nivel nuevo cada día',
    },
    '06-inicio': {
        'pt-BR': 'Capivaras, termas e lógica',
        'en-US': 'Capybaras, hot springs, logic',
        'es-419': 'Capibaras, termas y lógica',
    },
}


# ---------------------------------------------------------------- captura


def rodar(cmd, **kw):
    print('>', ' '.join(str(c) for c in cmd), flush=True)
    subprocess.run(cmd, check=True, cwd=RAIZ, shell=os.name == 'nt', **kw)


def capturar(playwright, sem_build):
    BRUTAS.mkdir(parents=True, exist_ok=True)
    passos = BRUTAS / f'passos-{FASE}.json'
    with open(passos, 'w', encoding='utf-8') as f:
        rodar(['dart', 'run', 'tool/passos_da_fase.dart', str(FASE)], stdout=f)
    if not sem_build:
        rodar(['flutter', 'build', 'web', '--dart-define=TESTE=true'])

    # Servidor local só enquanto o navegador trabalha.
    manipulador = functools.partial(
        _Silencioso, directory=str(RAIZ / 'build' / 'web')
    )
    servidor = http.server.ThreadingHTTPServer(('127.0.0.1', PORTA), manipulador)
    fio = threading.Thread(target=servidor.serve_forever, daemon=True)
    fio.start()
    try:
        env = dict(os.environ, NODE_PATH=str(Path(playwright) / 'node_modules'))
        subprocess.run(
            [
                'node',
                str(RAIZ / 'tool' / 'capturas_navegador.js'),
                f'http://127.0.0.1:{PORTA}/',
                str(BRUTAS),
                str(RAIZ / 'assets' / 'fases.json'),
                str(passos),
            ],
            check=True,
            cwd=RAIZ,
            env=env,
        )
    finally:
        servidor.shutdown()
        servidor.server_close()


class _Silencioso(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass


# ---------------------------------------------------------------- montagem


def fundo(largura, altura):
    """Degradê das termas (lib/ui/tema.dart, FundoTermas) com vapor leve."""
    faixa = Image.new('RGB', (1, altura))
    for y in range(altura):
        t = y / (altura - 1)
        if t < 0.65:
            a, b, u = CREME, PESSEGO, t / 0.65
        else:
            a, b, u = PESSEGO, ENTARDECER, (t - 0.65) / 0.35
        faixa.putpixel((0, y), tuple(round(x + (z - x) * u) for x, z in zip(a, b)))
    img = faixa.resize((largura, altura)).convert('RGBA')
    vapor = Image.new('RGBA', (largura, altura), (0, 0, 0, 0))
    d = ImageDraw.Draw(vapor)
    for fx, fy, fr in ((0.12, 0.10, 0.20), (0.85, 0.06, 0.16), (0.55, 0.16, 0.14), (0.1, 0.9, 0.22), (0.9, 0.8, 0.2)):
        cx, cy, r = fx * largura, fy * altura, fr * largura
        d.ellipse((cx - r, cy - r * 0.6, cx + r, cy + r * 0.6), fill=(255, 255, 255, 70))
    img.alpha_composite(vapor.filter(ImageFilter.GaussianBlur(largura * 0.04)))
    return img


def frase(texto, largura_max, tamanho):
    """A frase do topo na fonte do jogo, com o degrau marrom do título.
    Encolhe até caber em uma linha; se ficar pequena demais, quebra em duas."""
    minimo = round(tamanho * 0.8)
    linhas = [texto]
    while True:
        fonte = ImageFont.truetype(str(FONTE_TITULO), tamanho)
        if max(fonte.getlength(l) for l in linhas) <= largura_max:
            break
        if len(linhas) == 1 and tamanho <= minimo:
            palavras = texto.split()
            i = min(
                range(1, len(palavras)),
                key=lambda i: abs(
                    fonte.getlength(' '.join(palavras[:i])) - fonte.getlength(' '.join(palavras[i:]))
                ),
            )
            linhas = [' '.join(palavras[:i]), ' '.join(palavras[i:])]
        else:
            tamanho -= 2
    entre = round(tamanho * 1.12)
    degrau = max(2, round(tamanho * 0.06))
    alto = entre * len(linhas) + degrau + round(tamanho * 0.35)
    img = Image.new('RGBA', (largura_max, alto), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for i, l in enumerate(linhas):
        x = (largura_max - fonte.getlength(l)) / 2
        y = i * entre
        d.text((x, y + degrau), l, font=fonte, fill=MADEIRA_ESCURA)
        d.text((x, y), l, font=fonte, fill=TINTA)
    return img.crop(img.getbbox())


def cantos(img, raio):
    mascara = Image.new('L', img.size, 0)
    ImageDraw.Draw(mascara).rounded_rectangle((0, 0, img.width - 1, img.height - 1), raio, fill=255)
    img = img.convert('RGBA')
    img.putalpha(ImageChops.multiply(img.split()[3], mascara))
    return img


def montar(crua, texto, tamanho):
    largura, altura = tamanho
    u = largura / 1080  # escala em relação à Play
    tela = fundo(largura, altura)

    # Frase no topo.
    topo = round(altura * 0.045)
    titulo = frase(texto, round(largura * 0.88), round(92 * u))
    tela.alpha_composite(titulo, ((largura - titulo.width) // 2, topo))
    area_texto = topo + max(titulo.height, round(92 * u * 1.1))

    # Tela do jogo, com cantos arredondados, moldura fina e sombra.
    jogo = Image.open(crua).convert('RGB')
    margem_baixo = round(altura * 0.035)
    alto_max = altura - area_texto - round(altura * 0.04) - margem_baixo
    escala = min(alto_max / jogo.height, 0.86 * largura / jogo.width)
    jogo = jogo.resize((round(jogo.width * escala), round(jogo.height * escala)), Image.LANCZOS)
    raio = round(44 * u)
    borda = round(7 * u)
    moldura = Image.new('RGBA', (jogo.width + 2 * borda, jogo.height + 2 * borda), (0, 0, 0, 0))
    ImageDraw.Draw(moldura).rounded_rectangle(
        (0, 0, moldura.width - 1, moldura.height - 1), raio + borda, fill=MADEIRA + (255,)
    )
    moldura.alpha_composite(cantos(jogo, raio), (borda, borda))
    x = (largura - moldura.width) // 2
    y = altura - margem_baixo - moldura.height

    sombra = Image.new('RGBA', tela.size, (0, 0, 0, 0))
    ImageDraw.Draw(sombra).rounded_rectangle(
        (x, y + round(16 * u), x + moldura.width, y + moldura.height + round(16 * u)),
        raio + borda,
        fill=(110, 50, 15, 90),
    )
    tela.alpha_composite(sombra.filter(ImageFilter.GaussianBlur(round(24 * u))))
    tela.alpha_composite(moldura, (x, y))
    return tela.convert('RGB')


def compor():
    feitas = []
    for loja, tamanho in TAMANHOS.items():
        for idioma_dir in sorted((BRUTAS / loja).iterdir()):
            idioma = idioma_dir.name
            saida = DESTINO / loja / idioma
            saida.mkdir(parents=True, exist_ok=True)
            for crua in sorted(idioma_dir.glob('*.png')):
                texto = FRASES[crua.stem][idioma]
                final = montar(crua, texto, tamanho)
                assert final.size == tamanho and final.mode == 'RGB'
                arquivo = saida / crua.name
                final.save(arquivo, optimize=True)
                feitas.append(arquivo)
                print('  ', arquivo.relative_to(RAIZ).as_posix(), f'{final.size[0]}x{final.size[1]}')
    return feitas


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--playwright', default=os.environ.get('PLAYWRIGHT_DIR'),
                    help='pasta onde o Playwright foi instalado (tem node_modules/)')
    ap.add_argument('--sem-build', action='store_true', help='não recompila o build/web')
    ap.add_argument('--so-compor', action='store_true', help='só monta as imagens finais')
    args = ap.parse_args()
    if not args.so_compor:
        if not args.playwright:
            sys.exit('Informe --playwright <pasta> (ou PLAYWRIGHT_DIR). Veja o topo deste arquivo.')
        capturar(args.playwright, args.sem_build)
    compor()


if __name__ == '__main__':
    main()
