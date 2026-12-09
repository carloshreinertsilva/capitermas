"""Desenha o recurso gráfico da Google Play (1024 x 500, sem transparência).

Uso (na raiz do projeto):  python tool/gerar_banner.py
Precisa do Pillow (pip install pillow).

O desenho: o nome "CapiTermas" grande, na fonte do jogo (Lilita One), em
laranja com a sombra marrom do título da tela inicial, sobre o degradê
creme → pêssego das termas, com vapor; à direita, a piscina termal do ícone
(com o filhote cochilando e a laranja na cabeça) e a capivara feliz na
frente.
Sem frase traduzível: um só banner serve para todos os idiomas. Tudo o que
importa fica longe das bordas (a Play pode cortar ou cobrir as beiradas).

Gera docs/loja/banner-1024x500.png.
"""

import importlib.util
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

RAIZ = Path(__file__).resolve().parent.parent
LARGURA, ALTURA = 1024, 500
SS = 2  # superamostragem

# Cores do jogo (lib/ui/tema.dart).
CREME = (255, 244, 226)
PESSEGO = (255, 199, 161)
ENTARDECER = (247, 176, 140)
LARANJA = (238, 123, 48)
MADEIRA_ESCURA = (110, 64, 41)
TINTA = (74, 44, 29)

FONTE_TITULO = RAIZ / 'assets' / 'fonts' / 'LilitaOne-Regular.ttf'


def _modulo_do_icone():
    """Carrega tool/gerar_icone.py para reaproveitar a piscina do ícone."""
    spec = importlib.util.spec_from_file_location('gerar_icone', RAIZ / 'tool' / 'gerar_icone.py')
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def fundo(largura, altura):
    """Degradê das termas (creme no alto, pêssego embaixo) com vapor."""
    img = Image.new('RGB', (largura, altura))
    px = img.load()
    for y in range(altura):
        t = y / (altura - 1)
        if t < 0.6:
            a, b, u = CREME, PESSEGO, t / 0.6
        else:
            a, b, u = PESSEGO, ENTARDECER, (t - 0.6) / 0.4
        cor = tuple(round(x + (z - x) * u) for x, z in zip(a, b))
        for x in range(largura):
            px[x, y] = cor
    img = img.convert('RGBA')
    vapor = Image.new('RGBA', (largura, altura), (0, 0, 0, 0))
    d = ImageDraw.Draw(vapor)
    rnd = random.Random(11)
    for _ in range(14):
        cx = rnd.uniform(0, largura)
        cy = rnd.uniform(0.1, 1.0) * altura
        rx = rnd.uniform(0.08, 0.16) * largura
        ry = rx * 0.55
        d.ellipse((cx - rx, cy - ry, cx + rx, cy + ry), fill=(255, 255, 255, rnd.randint(40, 90)))
    img.alpha_composite(vapor.filter(ImageFilter.GaussianBlur(28 * SS)))
    return img


def titulo(texto, altura_letra):
    """O nome no estilo do título do jogo: laranja com "degrau" marrom."""
    fonte = ImageFont.truetype(str(FONTE_TITULO), altura_letra)
    caixa = fonte.getbbox(texto)
    larg = caixa[2] - caixa[0]
    alt = caixa[3] - caixa[1]
    degrau = round(altura_letra * 0.055)
    margem = round(altura_letra * 0.25)
    img = Image.new('RGBA', (larg + 2 * margem, alt + 2 * margem + degrau), (0, 0, 0, 0))
    origem = (margem - caixa[0], margem - caixa[1])
    # Sombra suave no chão.
    sombra = Image.new('RGBA', img.size, (0, 0, 0, 0))
    ImageDraw.Draw(sombra).text(
        (origem[0], origem[1] + degrau * 2), texto, font=fonte, fill=(120, 50, 10, 90)
    )
    img.alpha_composite(sombra.filter(ImageFilter.GaussianBlur(degrau * 1.5)))
    d = ImageDraw.Draw(img)
    # Degrau marrom embaixo, como o título da tela inicial.
    d.text((origem[0], origem[1] + degrau), texto, font=fonte, fill=MADEIRA_ESCURA)
    d.text(origem, texto, font=fonte, fill=LARANJA)
    return img


def capivara(nome, altura):
    img = Image.open(RAIZ / 'assets' / 'capi' / f'{nome}.webp').convert('RGBA')
    img = img.crop(img.getbbox())
    return img.resize((round(img.width * altura / img.height), altura), Image.LANCZOS)


def sombra_de_chao(tela, cx, cy, rx, ry, alfa=70):
    camada = Image.new('RGBA', tela.size, (0, 0, 0, 0))
    ImageDraw.Draw(camada).ellipse((cx - rx, cy - ry, cx + rx, cy + ry), fill=(120, 50, 10, alfa))
    tela.alpha_composite(camada.filter(ImageFilter.GaussianBlur(ry * 0.6)))


def banner():
    w, h = LARGURA * SS, ALTURA * SS
    tela = fundo(w, h)

    # Halo creme atrás de tudo, para o título respirar.
    halo = Image.new('L', (w, h), 0)
    ImageDraw.Draw(halo).ellipse((int(0.02 * w), int(0.08 * h), int(0.7 * w), int(0.95 * h)), fill=120)
    tela.paste(CREME + (255,), (0, 0), halo.filter(ImageFilter.GaussianBlur(60 * SS)))

    # Piscina do ícone, à direita.
    icone = _modulo_do_icone()
    lado = int(0.86 * h)
    piscina = icone.piscina(lado)
    px0 = int(0.745 * w) - lado // 2
    py0 = int(0.50 * h) - lado // 2
    tela.alpha_composite(piscina, (px0, py0))

    # Capivara feliz em pé, à esquerda da piscina (na frente).
    feliz = capivara('feliz_caramelo', int(0.46 * h))
    fx = int(0.585 * w) - feliz.width // 2
    fy = int(0.88 * h) - feliz.height
    sombra_de_chao(tela, fx + feliz.width // 2, fy + feliz.height - 6 * SS, feliz.width * 0.38, 14 * SS)
    tela.alpha_composite(feliz, (fx, fy))

    # Nome, à esquerda, centrado na metade esquerda.
    nome = titulo('CapiTermas', int(0.40 * h))
    # Cabe entre 4% e 50% da largura.
    maximo = int(0.46 * w)
    if nome.width > maximo:
        nome = nome.resize((maximo, round(nome.height * maximo / nome.width)), Image.LANCZOS)
    nx = int(0.27 * w) - nome.width // 2
    ny = int(0.49 * h) - nome.height // 2
    tela.alpha_composite(nome, (nx, ny))

    return tela.resize((LARGURA, ALTURA), Image.LANCZOS).convert('RGB')


def main():
    img = banner()
    destino = RAIZ / 'docs' / 'loja' / 'banner-1024x500.png'
    img.save(destino, optimize=True)
    print('  ', destino.relative_to(RAIZ).as_posix(), f'{img.size[0]}x{img.size[1]}', img.mode)
    # Conferência: tamanho exato e sem canal alfa.
    assert img.size == (LARGURA, ALTURA) and img.mode == 'RGB'


if __name__ == '__main__':
    main()
