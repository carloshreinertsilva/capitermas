"""Desenha o ícone do CapiTermas e gera todos os tamanhos (lojas, iOS,
Android e web) e as imagens da tela de abertura.

Uso (na raiz do projeto):  python tool/gerar_icone.py
Precisa do Pillow (pip install pillow).

O desenho: uma piscina termal redonda vista de cima, com borda de pedras,
água turquesa e vapor subindo, e o filhote de capivara
(assets/capi/filhote_dormindo.webp) cochilando dentro dela com uma laranja
na cabeça, sobre o degradê pêssego → laranja do jogo (lib/ui/tema.dart).
Sem texto, para ficar legível em 29 px.

Gera:
- docs/loja/icone-1024.png e docs/loja/icone-512.png (lojas; sem
  transparência, a Apple recusa canal alfa no de 1024);
- ios/Runner/Assets.xcassets/AppIcon.appiconset/* (todos os tamanhos do
  Contents.json, sem alfa) e LaunchImage.imageset/* (abertura do iOS);
- android/app/src/main/res/mipmap-*/ic_launcher.png (Androids antigos),
  ic_launcher_frente.png (frente do ícone adaptativo, dentro da área
  segura) e drawable-*/splash_piscina.png (abertura);
- web/favicon.png e web/icons/*.png (o "maskable" com margem).
"""

import json
import math
import random
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

RAIZ = Path(__file__).resolve().parent.parent
CAPI = RAIZ / 'assets' / 'capi' / 'filhote_dormindo.webp'

# Cores do jogo (lib/ui/tema.dart).
PESSEGO = (255, 199, 161)
LARANJA = (238, 123, 48)
CREME = (255, 244, 226)
AGUA_CLARA = (120, 222, 214)
AGUA = (63, 163, 166)
AGUA_ESCURA = (34, 110, 120)

L = 1024  # lado do desenho-mestre
SS = 2  # superamostragem: desenha em 2048 e reduz (bordas suaves)


def degrade_vertical(lado, cima, baixo):
    img = Image.new('RGB', (1, 256))
    for y in range(256):
        t = y / 255
        img.putpixel((0, y), tuple(round(a + (b - a) * t) for a, b in zip(cima, baixo)))
    return img.resize((lado, lado), Image.BICUBIC)


def degrade_radial(lado, centro, borda, cx=0.5, cy=0.5, raio=0.5):
    """Disco com cor [centro] no meio e [borda] no raio."""
    img = Image.new('RGB', (lado, lado), borda)
    px = img.load()
    r = raio * lado
    for y in range(lado):
        for x in range(lado):
            d = min(1.0, math.hypot(x - cx * lado, y - cy * lado) / r)
            t = d ** 1.6
            px[x, y] = tuple(round(a + (b - a) * t) for a, b in zip(centro, borda))
    return img


def piscina(lado_final):
    """A piscina com a capivara, em RGBA transparente fora da borda de pedra.

    Desenhada em superamostragem e reduzida para [lado_final].
    """
    n = L * SS
    c = n // 2
    tela = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    rnd = random.Random(7)

    r_pedras = int(0.405 * n)  # raio do anel de pedras (centro das pedras)
    r_agua = int(0.35 * n)

    # Sombra da piscina no chão.
    sombra = Image.new('L', (n, n), 0)
    ImageDraw.Draw(sombra).ellipse(
        (c - r_pedras - 70, c - r_pedras - 30, c + r_pedras + 70, c + r_pedras + 110), fill=120
    )
    sombra = sombra.filter(ImageFilter.GaussianBlur(40))
    tela.paste((120, 50, 10, 255), (0, 0), sombra)

    # Anel de pedras: base contínua escura + pedras arredondadas por cima.
    d = ImageDraw.Draw(tela)
    d.ellipse((c - r_pedras - 80, c - r_pedras - 80, c + r_pedras + 80, c + r_pedras + 80), fill=(128, 104, 88, 255))
    pedras = 24
    tons = [(178, 158, 138), (156, 136, 118), (196, 178, 156), (146, 128, 112), (184, 164, 142), (168, 150, 134)]
    for i in range(pedras):
        a = 2 * math.pi * i / pedras + rnd.uniform(-0.04, 0.04)
        px = c + r_pedras * math.cos(a)
        py = c + r_pedras * math.sin(a)
        rx = rnd.uniform(92, 128)
        ry = rnd.uniform(78, 104)
        tom = tons[i % len(tons)]
        pedra = Image.new('RGBA', (n, n), (0, 0, 0, 0))
        pd = ImageDraw.Draw(pedra)
        # sombra embaixo de cada pedra
        pd.ellipse((px - rx, py - ry + 14, px + rx, py + ry + 14), fill=(80, 62, 52, 255))
        pd.ellipse((px - rx, py - ry, px + rx, py + ry), fill=tom + (255,))
        # brilho no alto da pedra
        pd.ellipse(
            (px - rx * 0.55, py - ry * 0.75, px + rx * 0.25, py - ry * 0.1),
            fill=tuple(min(255, v + 20) for v in tom) + (255,),
        )
        tela.alpha_composite(pedra)

    # Água: degradê radial turquesa, mais clara no centro-alto.
    agua_lado = 2 * r_agua
    agua = degrade_radial(agua_lado // 4, AGUA_CLARA, AGUA_ESCURA, cx=0.45, cy=0.4, raio=0.62)
    agua = agua.resize((agua_lado, agua_lado), Image.BICUBIC).convert('RGBA')
    mascara = Image.new('L', (agua_lado, agua_lado), 0)
    ImageDraw.Draw(mascara).ellipse((0, 0, agua_lado - 1, agua_lado - 1), fill=255)
    # Sombra interna (a borda de pedra faz sombra na água).
    interna = Image.new('L', (agua_lado, agua_lado), 0)
    ImageDraw.Draw(interna).ellipse((-30, -60, agua_lado + 30, agua_lado - 10), fill=0, outline=200, width=70)
    interna = interna.filter(ImageFilter.GaussianBlur(30))
    agua.paste((20, 70, 80, 255), (0, 0), interna.point(lambda v: v // 2))
    camada_agua = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    camada_agua.paste(agua, (c - r_agua, c - r_agua), mascara)
    tela.alpha_composite(camada_agua)
    mascara_tela = Image.new('L', (n, n), 0)
    mascara_tela.paste(mascara, (c - r_agua, c - r_agua))

    # Capivara: sentada na água, com a metade de baixo submersa.
    capi = Image.open(CAPI).convert('RGBA')
    capi = capi.crop(capi.getbbox())
    largura = int(0.54 * n)
    altura = int(capi.height * largura / capi.width)
    capi = capi.resize((largura, altura), Image.LANCZOS)
    cx0 = c - largura // 2
    cy0 = c - int(altura * 0.54)
    linha_dagua = cy0 + int(altura * 0.74)

    # Laranja na cabeça (as laranjas do jogo).
    lar = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    ld = ImageDraw.Draw(lar)
    rl = int(0.065 * n)
    lx, ly = c + int(0.02 * n), cy0 + int(0.02 * n)
    ld.ellipse((lx - rl, ly - rl + 10, lx + rl, ly + rl + 10), fill=(150, 70, 20, 160))
    ld.ellipse((lx - rl, ly - rl, lx + rl, ly + rl), fill=LARANJA + (255,))
    ld.ellipse((lx - rl * 0.62, ly - rl * 0.7, lx - rl * 0.05, ly - rl * 0.15), fill=(255, 178, 102, 255))
    ld.ellipse((lx - rl * 0.12, ly - rl * 1.12, lx + rl * 0.12, ly - rl * 0.86), fill=(110, 70, 30, 255))
    ld.polygon(
        [(lx + rl * 0.05, ly - rl * 1.0), (lx + rl * 0.95, ly - rl * 1.45), (lx + rl * 0.55, ly - rl * 0.85)],
        fill=(94, 158, 60, 255),
    )

    # Vapor: fiapos brancos em S que sobem da água por trás da capivara.
    vapor = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    vd = ImageDraw.Draw(vapor)
    for bx, base, topo, fase, deriva in (
        (-0.20, 0.36, 0.02, 0.0, -0.06),
        (0.21, 0.36, 0.03, 2.6, 0.06),
        (-0.02, 0.20, 0.0, 1.2, 0.0),
    ):
        for i in range(90):
            t = i / 89
            y = (base + (topo - base) * t) * n
            x = c + (bx + deriva * t) * n + math.sin(t * 2.2 * math.pi + fase) * 0.04 * n
            r = 0.026 * n * (1 - 0.35 * t)
            alfa = round(240 * math.sin(math.pi * min(1.0, t * 1.15)) ** 0.6)
            vd.ellipse((x - r, y - r, x + r, y + r), fill=(255, 255, 255, alfa))
    vapor = vapor.filter(ImageFilter.GaussianBlur(16))
    tela.alpha_composite(vapor)

    corpo = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    corpo.alpha_composite(capi, (cx0, cy0))
    # Debaixo d'água o corpo some: fica só uma sombra escura e borrada.
    fora = Image.new('L', (n, n), 255)
    ImageDraw.Draw(fora).rectangle((0, linha_dagua, n, n), fill=0)
    submerso = ImageChops.multiply(corpo.split()[3], ImageChops.invert(fora))
    submerso = ImageChops.multiply(submerso.filter(ImageFilter.GaussianBlur(30)), mascara_tela)
    tela.paste((24, 84, 92, 255), (0, 0), submerso.point(lambda v: v * 40 // 100))
    corpo.putalpha(ImageChops.multiply(corpo.split()[3], fora))
    # Reflexo/sombra da capivara na água.
    refl = corpo.split()[3].filter(ImageFilter.GaussianBlur(26))
    refl = ImageChops.multiply(refl, mascara_tela)
    tela.paste((22, 80, 88, 255), (0, 0), refl.point(lambda v: v * 45 // 100))
    tela.alpha_composite(corpo)
    tela.alpha_composite(lar)

    # Ondinhas na linha d'água ao redor da capivara.
    ondas = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    od = ImageDraw.Draw(ondas)
    for k, (dx, dy, alfa) in enumerate(((0.36, 0.045, 230), (0.47, 0.075, 150), (0.58, 0.105, 90))):
        w = largura * dx * 2
        h = n * dy
        od.ellipse(
            (c - w / 2, linha_dagua - h / 2, c + w / 2, linha_dagua + h / 2),
            outline=(235, 255, 250, alfa),
            width=10 - 2 * k,
        )
    ondas.putalpha(ImageChops.multiply(ondas.split()[3], mascara_tela))
    tela.alpha_composite(ondas)

    # Brilho suave na água, no alto à esquerda.
    brilho = Image.new('L', (n, n), 0)
    ImageDraw.Draw(brilho).arc(
        (c - r_agua + 70, c - r_agua + 70, c + r_agua - 70, c + r_agua - 70),
        start=150, end=215, fill=150, width=26,
    )
    brilho = ImageChops.multiply(brilho.filter(ImageFilter.GaussianBlur(6)), mascara_tela)
    tela.paste((235, 255, 250, 255), (0, 0), brilho)

    return tela.resize((lado_final, lado_final), Image.LANCZOS)


def icone(fracao=1.02):
    """O ícone completo, 1024 x 1024, sem transparência. [fracao] é o lado
    da piscina em relação ao ícone."""
    fundo = degrade_vertical(L, PESSEGO, LARANJA).convert('RGBA')
    # Halo creme atrás da piscina.
    halo = Image.new('L', (L, L), 0)
    ImageDraw.Draw(halo).ellipse((80, 60, L - 80, L - 100), fill=110)
    fundo.paste(CREME + (255,), (0, 0), halo.filter(ImageFilter.GaussianBlur(90)))
    arte = piscina(int(L * fracao))
    off = (L - arte.width) // 2
    fundo.alpha_composite(arte, (off, off + round(18 * fracao)))
    return fundo.convert('RGB')


def salvar(img, caminho):
    caminho = RAIZ / caminho
    caminho.parent.mkdir(parents=True, exist_ok=True)
    img.save(caminho, optimize=True)
    print('  ', caminho.relative_to(RAIZ).as_posix(), f'{img.size[0]}x{img.size[1]}', img.mode)


def com_margem(base, n, fracao, fundo):
    """[base] reduzida a [fracao] do lado n, centrada sobre [fundo]."""
    modo = 'RGBA' if len(fundo) == 4 else 'RGB'
    tela = Image.new(modo, (n, n), fundo)
    m = round(n * fracao)
    p = (n - m) // 2
    peca = base.resize((m, m), Image.LANCZOS).convert('RGBA')
    if modo == 'RGBA':
        tela.alpha_composite(peca, (p, p))
    else:
        tela.paste(peca, (p, p), peca)
    return tela


def main():
    print('Desenhando o ícone...')
    mestre = icone()
    so_piscina = piscina(1024)

    def lado(n):
        return mestre.resize((n, n), Image.LANCZOS)

    # Lojas.
    salvar(mestre, 'docs/loja/icone-1024.png')
    salvar(lado(512), 'docs/loja/icone-512.png')

    # iOS: cada tamanho do Contents.json, sem alfa.
    pasta = 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
    for img in json.loads((RAIZ / pasta / 'Contents.json').read_text())['images']:
        pts = float(img['size'].split('x')[0])
        escala = int(img['scale'][0])
        salvar(lado(round(pts * escala)), f"{pasta}/{img['filename']}")

    # iOS: abertura (a piscina sobre a cor do LaunchScreen.storyboard).
    for sufixo, k in (('', 1), ('@2x', 2), ('@3x', 3)):
        salvar(so_piscina.resize((200 * k, 200 * k), Image.LANCZOS),
               f'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage{sufixo}.png')

    # Android. Ícone adaptativo: 108 dp, o celular mostra o círculo de
    # 66 dp do meio no pior caso; a piscina ocupa 70 dp (as pedras da
    # borda podem encostar no recorte, a capivara fica sempre inteira).
    res = 'android/app/src/main/res'
    for nome, d in (('mdpi', 1), ('hdpi', 1.5), ('xhdpi', 2), ('xxhdpi', 3), ('xxxhdpi', 4)):
        salvar(lado(round(48 * d)), f'{res}/mipmap-{nome}/ic_launcher.png')
        salvar(com_margem(so_piscina, round(108 * d), 70 / 108, (0, 0, 0, 0)),
               f'{res}/mipmap-{nome}/ic_launcher_frente.png')
        # Abertura do Android 12+: ícone de 288 dp, círculo visível de 192 dp.
        salvar(com_margem(so_piscina, round(288 * d), 180 / 288, (0, 0, 0, 0)),
               f'{res}/drawable-{nome}/splash_piscina.png')

    # Web. O "maskable" pode ser recortado num círculo de 80% do lado.
    maskable = icone(0.80)
    salvar(lado(32), 'web/favicon.png')
    for n in (192, 512):
        salvar(lado(n), f'web/icons/Icon-{n}.png')
        salvar(maskable.resize((n, n), Image.LANCZOS), f'web/icons/Icon-maskable-{n}.png')


if __name__ == '__main__':
    main()
