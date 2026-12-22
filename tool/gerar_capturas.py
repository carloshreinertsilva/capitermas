"""Gera as capturas de tela das lojas a partir do jogo de verdade.

Uso (na raiz do projeto):

    python tool/gerar_capturas.py --playwright <pasta com node_modules/playwright>

Passos:
1. `dart run tool/passos_da_fase.dart 28` (e 3): os passos lógicos das
   fases usadas na partida e na legenda dos toques (para montar um
   tabuleiro no meio do caminho);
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

Telas (nos seis idiomas do jogo): 01-partida, 02-toques (legenda "1 toque /
2 toques"), 03-vitoria, 04-fases, 05-fase-do-dia e 06-inicio. A loja fica de
fora.

Opções: --idiomas pt-BR,de-DE (só esses; padrão: os seis), --sem-build (usa
o build/web que já existe), --so-compor (só refaz a montagem a partir das
telas cruas de build/capturas/).

--revisao: em vez das capturas das lojas, tira só a tela da Loja em inglês,
crua (sem moldura nem frase), em tamanho de iPhone 6,9" (1290 x 2796), para
o campo "Captura de tela para a revisão" das compras no App Store Connect.
Sai em docs/loja/capturas/revisao/loja-en-US.png; as outras capturas não
mudam. No build com TESTE=true a loja é a simulada (preços de exemplo).
"""

import argparse
import functools
import http.server
import math
import os
import random
import subprocess
import sys
import threading
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

RAIZ = Path(__file__).resolve().parent.parent
BRUTAS = RAIZ / 'build' / 'capturas'
DESTINO = RAIZ / 'docs' / 'loja' / 'capturas'
REVISAO = DESTINO / 'revisao' / 'loja-en-US.png'
# Fases cujos passos lógicos montam o tabuleiro no meio do caminho
# (tool/capturas_navegador.js): a 28 na partida e a 3 na legenda dos
# toques. A vitória (fase 39) é jogada pela solução.
FASES = (28, 3)
PORTA = 8765

FONTE_TITULO = RAIZ / 'assets' / 'fonts' / 'LilitaOne-Regular.ttf'

# Cores do jogo (lib/ui/tema.dart).
CREME = (255, 244, 226)
PESSEGO = (255, 199, 161)
ENTARDECER = (247, 176, 140)
TINTA = (74, 44, 29)
MADEIRA = (154, 98, 64)
MADEIRA_ESCURA = (110, 64, 41)
FOLHA = (94, 158, 60)
# Cores da arte (as do tabuleiro até a 0.3).
BLOCOS = [
    (159, 211, 242),
    (255, 217, 142),
    (244, 167, 190),
    (180, 223, 154),
    (199, 179, 242),
    (255, 180, 138),
    (134, 217, 201),
]

# Tamanho final de cada loja.
TAMANHOS = {
    'play': (1080, 1920),
    'app-store': (1290, 2796),
}

# Idiomas das capturas: o nome da pasta é o código que as lojas usam (o
# espanhol é um só, es-419, para a Play e para a App Store).
IDIOMAS = ['pt-BR', 'en-US', 'es-419', 'fr-FR', 'de-DE', 'it-IT']

# Frase do topo de cada tela (curtas; as longas quebram em duas linhas).
# Só descrevem o que o jogo já tem. Francês: espaço comum antes de "!" (a
# Lilita One não tem o espaço inseparável).
FRASES = {
    '01-partida': {
        'pt-BR': 'Uma capivara por linha, coluna e cor',
        'en-US': 'One capybara per row, column and color',
        'es-419': 'Una capibara por fila, columna y color',
        'fr-FR': 'Un capybara par ligne, colonne et couleur',
        'de-DE': 'Ein Capybara pro Zeile, Spalte und Farbe',
        'it-IT': 'Un capibara per riga, colonna e colore',
    },
    '02-toques': {
        'pt-BR': 'Toque, deduza, ache o capi!',
        'en-US': 'Tap, deduce, find the capy!',
        'es-419': 'Toca, deduce, ¡encuentra al capi!',
        'fr-FR': 'Touche, déduis, trouve le capi !',
        'de-DE': 'Tippen, folgern, das Capi finden!',
        'it-IT': 'Tocca, deduci, trova il capi!',
    },
    '03-vitoria': {
        'pt-BR': 'Sem erros, três estrelas',
        'en-US': 'No mistakes, three stars',
        'es-419': 'Sin errores, tres estrellas',
        'fr-FR': 'Sans erreur, trois étoiles',
        'de-DE': 'Ohne Fehler zu drei Sternen',
        'it-IT': 'Senza errori, tre stelle',
    },
    '04-fases': {
        'pt-BR': '60 fases, do Quintal ao Labirinto',
        'en-US': '60 levels, from Backyard to Maze',
        'es-419': '60 niveles, del Patio al Laberinto',
        'fr-FR': '60 niveaux, de la Cour au Labyrinthe',
        'de-DE': '60 Level, vom Hinterhof ins Labyrinth',
        'it-IT': '60 livelli, dal Cortile al Labirinto',
    },
    '05-fase-do-dia': {
        'pt-BR': 'Uma fase nova todo dia',
        'en-US': 'A new puzzle every day',
        'es-419': 'Un nivel nuevo cada día',
        'fr-FR': 'Un nouveau défi chaque jour',
        'de-DE': 'Jeden Tag ein neues Rätsel',
        'it-IT': 'Una nuova sfida ogni giorno',
    },
    '06-inicio': {
        'pt-BR': 'Puzzle de lógica no tabuleiro',
        'en-US': 'Logic puzzle on the board',
        'es-419': 'Puzzle de lógica en el tablero',
        'fr-FR': 'Puzzle de logique en grille',
        'de-DE': 'Logikrätsel auf dem Spielfeld',
        'it-IT': 'Puzzle di logica su griglia',
    },
}


# ---------------------------------------------------------------- captura


def rodar(cmd, **kw):
    print('>', ' '.join(str(c) for c in cmd), flush=True)
    subprocess.run(cmd, check=True, cwd=RAIZ, shell=os.name == 'nt', **kw)


def capturar(playwright, sem_build, idiomas, revisao=None):
    """Tira as telas cruas; com [revisao] (arquivo .png), só a da Loja."""
    BRUTAS.mkdir(parents=True, exist_ok=True)
    for fase in FASES:
        with open(BRUTAS / f'passos-{fase}.json', 'w', encoding='utf-8') as f:
            rodar(['dart', 'run', 'tool/passos_da_fase.dart', str(fase)], stdout=f)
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
        if revisao:
            env['REVISAO'] = str(revisao)
        subprocess.run(
            [
                'node',
                str(RAIZ / 'tool' / 'capturas_navegador.js'),
                f'http://127.0.0.1:{PORTA}/',
                str(BRUTAS),
                str(RAIZ / 'assets' / 'fases.json'),
                str(BRUTAS),
                ','.join(idiomas),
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


def fundo(largura, altura, livre=None):
    """O fundo do jogo (lib/ui/tema.dart, FundoDoJogo): degradê creme →
    pêssego, com folhinhas e confetes nas cores dos blocos, bem leves.
    [livre] (x0, y0, x1, y1): área sem enfeites (atrás da frase)."""
    faixa = Image.new('RGB', (1, altura))
    for y in range(altura):
        t = y / (altura - 1)
        if t < 0.65:
            a, b, u = CREME, PESSEGO, t / 0.65
        else:
            a, b, u = PESSEGO, ENTARDECER, (t - 0.65) / 0.35
        faixa.putpixel((0, y), tuple(round(x + (z - x) * u) for x, z in zip(a, b)))
    img = faixa.resize((largura, altura)).convert('RGBA')
    enfeites = Image.new('RGBA', (largura, altura), (0, 0, 0, 0))
    d = ImageDraw.Draw(enfeites)
    rnd = random.Random(7)
    u = largura / 1080
    for i in range(16):
        cx, cy = rnd.uniform(0.03, 0.97) * largura, rnd.uniform(0.02, 0.98) * altura
        ang = rnd.uniform(0, math.pi)
        if livre and livre[0] - 40 * u < cx < livre[2] + 40 * u and livre[1] - 40 * u < cy < livre[3] + 40 * u:
            continue
        if i % 2 == 0:
            # Folhinha: duas curvas que se encontram nas pontas.
            c, l = 26 * u, 12 * u
            pts = [(-c + 2 * c * t / 20, -l * 4 * (t / 20) * (1 - t / 20)) for t in range(21)]
            pts += [(c - 2 * c * t / 20, l * 4 * (t / 20) * (1 - t / 20)) for t in range(21)]
            pts = [(cx + x * math.cos(ang) - y * math.sin(ang), cy + x * math.sin(ang) + y * math.cos(ang)) for x, y in pts]
            d.polygon(pts, fill=FOLHA + (70,))
        else:
            cor = BLOCOS[i % len(BLOCOS)]
            r = 14 * u
            quad = [(-r, -r), (r, -r), (r, r), (-r, r)]
            quad = [(cx + x * math.cos(ang) - y * math.sin(ang), cy + x * math.sin(ang) + y * math.cos(ang)) for x, y in quad]
            d.polygon(quad, fill=cor + (150,))
    img.alpha_composite(enfeites.filter(ImageFilter.GaussianBlur(1.2 * u)))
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
    # Frase no topo.
    topo = round(altura * 0.045)
    titulo = frase(texto, round(largura * 0.86), round(92 * u))
    tx = (largura - titulo.width) // 2
    tela = fundo(largura, altura, (tx, topo, tx + titulo.width, topo + titulo.height))
    tela.alpha_composite(titulo, (tx, topo))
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


def compor(idiomas):
    feitas = []
    for loja, tamanho in TAMANHOS.items():
        for idioma in idiomas:
            idioma_dir = BRUTAS / loja / idioma
            if not idioma_dir.is_dir():
                sys.exit(f'Faltam as telas cruas de {idioma_dir}; rode sem --so-compor.')
            saida = DESTINO / loja / idioma
            # Tira as capturas antigas (nomes que não existem mais).
            if saida.is_dir():
                for velha in saida.glob('*.png'):
                    velha.unlink()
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
    ap.add_argument('--idiomas', default=','.join(IDIOMAS),
                    help='pastas de idioma separadas por vírgula (padrão: as seis)')
    ap.add_argument('--revisao', action='store_true',
                    help='só a tela da Loja em inglês, crua, para a revisão das compras')
    args = ap.parse_args()
    if args.revisao:
        if not args.playwright:
            sys.exit('Informe --playwright <pasta> (ou PLAYWRIGHT_DIR). Veja o topo deste arquivo.')
        capturar(args.playwright, args.sem_build, ['en-US'], revisao=REVISAO)
        with Image.open(REVISAO) as img:
            if img.size != TAMANHOS['app-store']:
                sys.exit(f'{REVISAO}: {img.size[0]}x{img.size[1]}, esperado 1290x2796')
        print('  ', REVISAO.relative_to(RAIZ).as_posix(), '1290x2796')
        return
    idiomas = [i.strip() for i in args.idiomas.split(',') if i.strip()]
    for i in idiomas:
        if i not in IDIOMAS:
            sys.exit(f'Idioma desconhecido: {i} (conhecidos: {", ".join(IDIOMAS)})')
    if not args.so_compor:
        if not args.playwright:
            sys.exit('Informe --playwright <pasta> (ou PLAYWRIGHT_DIR). Veja o topo deste arquivo.')
        capturar(args.playwright, args.sem_build, idiomas)
    compor(idiomas)


if __name__ == '__main__':
    main()
