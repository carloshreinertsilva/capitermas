"""Desenha o recurso gráfico da Google Play (1024 x 500, sem transparência).

Uso (na raiz do projeto):  python tool/gerar_banner.py
Precisa do Pillow (pip install pillow).

O desenho: um tabuleiro de blocos coloridos ocupando o fundo todo (as cores
das regiões do jogo, bordas de madeira entre cores e folhinhas de "aqui não
tem capi"); à esquerda, num painel creme, o nome "CapiFind!" na fonte do
jogo (Lilita One), em laranja com o degrau marrom do título da tela
inicial; à direita, a lupa do ícone (tool/gerar_icone.py) com a capivara
achada na lente, e a capivara feliz ao lado.
Sem frase traduzível: um só banner serve para todos os idiomas. Tudo o que
importa fica longe das bordas (a Play pode cortar ou cobrir as beiradas).

Gera docs/loja/banner-1024x500.png.
"""

import importlib.util
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

RAIZ = Path(__file__).resolve().parent.parent
LARGURA, ALTURA = 1024, 500
SS = 2  # superamostragem

# Cores do jogo (lib/ui/tema.dart).
CREME = (255, 244, 226)
LARANJA = (238, 123, 48)
MADEIRA_ESCURA = (110, 64, 41)

FONTE_TITULO = RAIZ / 'assets' / 'fonts' / 'LilitaOne-Regular.ttf'

# O tabuleiro do fundo: 12 × 6 casas; cada número é uma região (cor).
REGIOES = [
    '001112223344',
    '051122233444',
    '555162733844',
    '566667778884',
    '966077778800',
    '996000778110',
]
# Índice da cor de cada região em PISCINAS.
CORES = [0, 1, 2, 3, 4, 5, 6, 7, 1, 8]
# Casas com folhinha (linha, coluna).
FOLHAS = [(0, 1), (1, 3), (2, 0), (3, 2), (4, 1), (5, 4), (0, 9), (1, 11), (3, 10), (5, 9), (2, 6), (4, 7)]

# Cores da arte (as do tabuleiro até a 0.3).
PISCINAS = [
    (159, 211, 242),  # azul céu
    (255, 217, 142),  # areia
    (244, 167, 190),  # rosa
    (180, 223, 154),  # verde
    (199, 179, 242),  # lilás
    (255, 180, 138),  # pêssego
    (134, 217, 201),  # menta
    (237, 235, 154),  # limão
    (212, 181, 154),  # argila
]


def _modulo_do_icone():
    """Carrega tool/gerar_icone.py para reaproveitar a lupa e a folhinha."""
    spec = importlib.util.spec_from_file_location('gerar_icone', RAIZ / 'tool' / 'gerar_icone.py')
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def tabuleiro(icone, w, h):
    """Blocos coloridos na imagem toda: degradê suave em cada casa, linhas
    finas dentro da mesma cor e bordas grossas de madeira entre cores."""
    linhas, colunas = len(REGIOES), len(REGIOES[0])
    cw, ch = w / colunas, h / linhas
    tela = Image.new('RGBA', (w, h), (0, 0, 0, 255))
    d = ImageDraw.Draw(tela)

    def regiao(l, c):
        return int(REGIOES[l][c])

    def casa(l, c):
        return (c * cw, l * ch, (c + 1) * cw, (l + 1) * ch)

    for l in range(linhas):
        for c in range(colunas):
            cor = PISCINAS[CORES[regiao(l, c)]]
            x0, y0, x1, y1 = casa(l, c)
            d.rectangle((x0, y0, x1 + 1, y1 + 1), fill=cor + (255,))
            claro = tuple(round(v + (255 - v) * 0.18) for v in cor)
            d.polygon([(x0, y0), (x1, y0), (x0, y1)], fill=claro + (255,))
    bordas = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(bordas)
    fina = max(2, round(cw * 0.02))
    grossa = max(6, round(cw * 0.08))
    for l in range(linhas):
        for c in range(colunas):
            x0, y0, x1, y1 = casa(l, c)
            if c < colunas - 1:
                mesma = regiao(l, c) == regiao(l, c + 1)
                d.line((x1, y0, x1, y1), fill=(255, 255, 255, 140) if mesma else MADEIRA_ESCURA + (255,),
                       width=fina if mesma else grossa)
            if l < linhas - 1:
                mesma = regiao(l, c) == regiao(l + 1, c)
                d.line((x0, y1, x1, y1), fill=(255, 255, 255, 140) if mesma else MADEIRA_ESCURA + (255,),
                       width=fina if mesma else grossa)
    tela.alpha_composite(bordas)
    for l, c in FOLHAS:
        icone.folhinha(tela, casa(l, c))
    return tela


def titulo(texto, altura_letra):
    """O nome no estilo do título do jogo: laranja com "degrau" marrom."""
    fonte = ImageFont.truetype(str(FONTE_TITULO), altura_letra)
    caixa = fonte.getbbox(texto)
    larg = caixa[2] - caixa[0]
    alt = caixa[3] - caixa[1]
    degrau = round(altura_letra * 0.06)
    margem = round(altura_letra * 0.25)
    img = Image.new('RGBA', (larg + 2 * margem, alt + 2 * margem + degrau), (0, 0, 0, 0))
    origem = (margem - caixa[0], margem - caixa[1])
    sombra = Image.new('RGBA', img.size, (0, 0, 0, 0))
    ImageDraw.Draw(sombra).text(
        (origem[0], origem[1] + degrau * 2), texto, font=fonte, fill=(120, 50, 10, 90)
    )
    img.alpha_composite(sombra.filter(ImageFilter.GaussianBlur(degrau * 1.5)))
    d = ImageDraw.Draw(img)
    d.text((origem[0], origem[1] + degrau), texto, font=fonte, fill=MADEIRA_ESCURA)
    d.text(origem, texto, font=fonte, fill=LARANJA)
    return img


def capivara(nome, altura):
    img = Image.open(RAIZ / 'assets' / 'capi' / f'{nome}.webp').convert('RGBA')
    img = img.crop(img.getbbox())
    return img.resize((round(img.width * altura / img.height), altura), Image.LANCZOS)


def banner():
    w, h = LARGURA * SS, ALTURA * SS
    icone = _modulo_do_icone()
    tela = tabuleiro(icone, w, h)

    # Painel creme à esquerda (como os painéis do jogo), para o nome.
    px0, py0, px1, py1 = int(0.06 * w), int(0.22 * h), int(0.56 * w), int(0.78 * h)
    raio = 34 * SS
    sombra = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(sombra).rounded_rectangle((px0, py0 + 14 * SS, px1, py1 + 14 * SS), raio,
                                             fill=(80, 40, 15, 110))
    tela.alpha_composite(sombra.filter(ImageFilter.GaussianBlur(14 * SS)))
    d = ImageDraw.Draw(tela)
    d.rounded_rectangle((px0, py0 + 7 * SS, px1, py1 + 7 * SS), raio, fill=MADEIRA_ESCURA + (255,))
    d.rounded_rectangle((px0, py0, px1, py1), raio, fill=CREME + (255,), outline=MADEIRA_ESCURA + (255,),
                        width=4 * SS)

    nome = titulo('CapiFind!', int(0.36 * h))
    # A imagem do nome tem margem transparente: o texto em si fica com ~85%.
    maximo = int((px1 - px0) * 0.98)
    if nome.width > maximo:
        nome = nome.resize((maximo, round(nome.height * maximo / nome.width)), Image.LANCZOS)
    nx = px0 + int((px1 - px0) * 0.47) - nome.width // 2
    ny = (py0 + py1) // 2 - nome.height // 2
    tela.alpha_composite(nome, (nx, ny))

    # Capivara feliz em pé, à direita do painel.
    feliz = capivara('feliz_caramelo', int(0.56 * h))
    fx = int(0.62 * w) - feliz.width // 2
    fy = int(0.90 * h) - feliz.height
    chao = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    cx, cy = fx + feliz.width // 2, fy + feliz.height - 6 * SS
    ImageDraw.Draw(chao).ellipse((cx - feliz.width * 0.38, cy - 14 * SS, cx + feliz.width * 0.38, cy + 14 * SS),
                                 fill=(80, 40, 15, 90))
    tela.alpha_composite(chao.filter(ImageFilter.GaussianBlur(9 * SS)))
    tela.alpha_composite(feliz, (fx, fy))

    # A lupa do ícone, com a capivara achada na lente.
    icone.lupa(tela, (int(0.80 * w), int(0.36 * h)), int(0.18 * h))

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
