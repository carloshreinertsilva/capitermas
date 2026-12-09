"""Desenha o ícone do CapiFind! e gera todos os tamanhos (lojas, iOS,
Android e web) e as imagens da tela de abertura.

Uso (na raiz do projeto):  python tool/gerar_icone.py
Precisa do Pillow (pip install pillow).

O desenho: blocos coloridos do tabuleiro ocupando o ícone todo (sem
moldura), com folhinhas de "aqui não tem capi", e uma lupa grande de
madeira; dentro da lente, aumentada, a capivara achada
(assets/capi/filhote.webp). Sem texto, para ficar legível em 29 px.

Gera:
- docs/loja/icone-1024.png e docs/loja/icone-512.png (lojas; sem
  transparência, a Apple recusa canal alfa no de 1024);
- ios/Runner/Assets.xcassets/AppIcon.appiconset/* (todos os tamanhos do
  Contents.json, sem alfa) e LaunchImage.imageset/* (abertura do iOS: só
  a lupa, sobre o pêssego do LaunchScreen.storyboard);
- android/app/src/main/res/mipmap-*/ic_launcher.png (Androids antigos),
  ic_launcher_fundo.png (fundo do ícone adaptativo: os blocos),
  ic_launcher_frente.png (frente: a lupa, inteira dentro da área segura) e
  drawable-*/splash_capi.png (abertura);
- web/favicon.png e web/icons/*.png (o "maskable" com a lupa dentro do
  círculo seguro).
"""

import json
import math
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

RAIZ = Path(__file__).resolve().parent.parent
CAPI = RAIZ / 'assets' / 'capi' / 'filhote.webp'

# Cores do jogo (lib/ui/tema.dart).
LARANJA = (238, 123, 48)
MADEIRA_ESCURA = (110, 64, 41)
FOLHA = (67, 110, 46)
# Tema.piscinas (as cores dos blocos), na mesma ordem.
BLOCOS = [
    (159, 211, 242),  # azul
    (255, 217, 142),  # amarela
    (244, 167, 190),  # rosa
    (180, 223, 154),  # verde
    (199, 179, 242),  # lilás
    (255, 180, 138),  # pêssego
]

L = 1024  # lado do desenho-mestre
SS = 2  # superamostragem: desenha em 2048 e reduz (bordas suaves)
N = L * SS

# A lupa no ícone: centro da lente e raio (frações do lado).
LENTE = (0.43, 0.43)
RAIO = 0.27

# O pedaço de tabuleiro do fundo: 4 × 4 casas em 6 cores e as folhinhas.
REGIOES = [[0, 0, 1, 1], [2, 0, 1, 3], [2, 2, 3, 3], [4, 2, 5, 3]]
FOLHAS = [(0, 3), (3, 0), (2, 0)]


def capi(largura):
    im = Image.open(CAPI).convert('RGBA')
    im = im.crop(im.getbbox())
    return im.resize((largura, round(im.height * largura / im.width)), Image.LANCZOS)


def folhinha(tela, caixa, cor=FOLHA, alfa=190):
    """A marca de "aqui não tem capi" do jogo (FolhinhaPintor), com o
    contorno claro que a deixa legível sobre o verde."""
    x0, y0, x1, y1 = caixa
    w = x1 - x0
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    c, l = w * 0.17, w * 0.08
    a = -math.pi / 5

    def rot(x, y):
        return (cx + x * math.cos(a) - y * math.sin(a), cy + x * math.sin(a) + y * math.cos(a))

    pts = []
    for i in range(41):
        t = i / 40
        pts.append((-c + 2 * c * t, -l * 2.1 * 2 * t * (1 - t) * 0.95))
    for i in range(41):
        t = i / 40
        pts.append((c - 2 * c * t, l * 2.1 * 2 * t * (1 - t) * 0.95))
    folha = [rot(x, y) for x, y in pts]
    camada = Image.new('RGBA', tela.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(camada)
    contorno = max(3, round(w * 0.04))
    d.line(folha + [folha[0]], fill=(255, 251, 239, 220), width=contorno, joint='curve')
    d.line([rot(-c, 0), rot(-c * 1.4, l * 0.6)], fill=(255, 251, 239, 220), width=contorno + max(3, round(w * 0.035)))
    d.polygon(folha, fill=cor + (alfa,))
    d.line([rot(-c * 0.75, 0), rot(c * 0.7, 0)], fill=(255, 255, 255, 120), width=max(2, round(w * 0.02)))
    d.line([rot(-c, 0), rot(-c * 1.4, l * 0.6)], fill=cor + (alfa,), width=max(3, round(w * 0.035)))
    tela.alpha_composite(camada)


def blocos(n=N):
    """Os blocos coloridos ocupando a imagem toda, sem moldura: degradê
    suave em cada casa, linhas finas dentro da mesma cor e bordas grossas
    de madeira entre cores (como no tabuleiro do jogo)."""
    tela = Image.new('RGBA', (n, n), (0, 0, 0, 255))
    d = ImageDraw.Draw(tela)
    linhas, colunas = len(REGIOES), len(REGIOES[0])
    cw, ch = n / colunas, n / linhas

    def casa(l, c):
        return (c * cw, l * ch, (c + 1) * cw, (l + 1) * ch)

    for l in range(linhas):
        for c in range(colunas):
            cor = BLOCOS[REGIOES[l][c]]
            x0, y0, x1, y1 = casa(l, c)
            d.rectangle((x0, y0, x1 + 1, y1 + 1), fill=cor + (255,))
            claro = tuple(round(v + (255 - v) * 0.18) for v in cor)
            d.polygon([(x0, y0), (x1, y0), (x0, y1)], fill=claro + (255,))
    fina = max(2, round(cw * 0.012))
    grossa = max(6, round(cw * 0.075))
    # As linhas numa camada à parte, para a transparência das finas valer.
    bordas = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(bordas)
    for l in range(linhas):
        for c in range(colunas):
            x0, y0, x1, y1 = casa(l, c)
            if c < colunas - 1:
                mesma = REGIOES[l][c] == REGIOES[l][c + 1]
                d.line((x1, y0, x1, y1), fill=(255, 255, 255, 140) if mesma else MADEIRA_ESCURA + (255,),
                       width=fina if mesma else grossa)
            if l < linhas - 1:
                mesma = REGIOES[l][c] == REGIOES[l + 1][c]
                d.line((x0, y1, x1, y1), fill=(255, 255, 255, 140) if mesma else MADEIRA_ESCURA + (255,),
                       width=fina if mesma else grossa)
    tela.alpha_composite(bordas)
    for l, c in FOLHAS:
        folhinha(tela, casa(l, c))
    return tela


def conteudo_da_lente(n, centro, r):
    """O que se vê na lente: o bloco verde aumentado, com a capivara."""
    dentro = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    dd = ImageDraw.Draw(dentro)
    cx, cy = centro
    dd.rectangle((cx - r, cy - r, cx + r, cy + r), fill=BLOCOS[3] + (255,))
    dd.line((cx - r, cy + r * 0.62, cx + r, cy + r * 0.62), fill=MADEIRA_ESCURA + (255,), width=round(r * 0.07))
    dd.rectangle((cx - r, cy + r * 0.65, cx + r, cy + r), fill=BLOCOS[1] + (255,))
    c = capi(round(r * 1.25))
    dentro.alpha_composite(c, (round(cx - c.width / 2), round(cy + r * 0.66 - c.height)))
    return dentro


def lupa(tela, centro, r, angulo=math.pi / 4, sombra=True):
    """Lupa de madeira e vidro (LupaPintor do jogo), com a capivara na
    lente."""
    cx, cy = centro
    aro = r * 0.2
    dx, dy = math.cos(angulo), math.sin(angulo)
    if sombra:
        s = Image.new('L', tela.size, 0)
        sd = ImageDraw.Draw(s)
        k = r / 550  # a sombra acompanha o tamanho da lupa
        sd.ellipse((cx - r - aro + 20 * k, cy - r - aro + 40 * k, cx + r + aro + 20 * k, cy + r + aro + 40 * k),
                   fill=110)
        sd.line([(cx + dx * r + 20 * k, cy + dy * r + 40 * k), (cx + dx * r * 2.25 + 20 * k, cy + dy * r * 2.25 + 40 * k)],
                fill=110, width=round(r * 0.5))
        sombra_img = Image.new('RGBA', tela.size, (110, 50, 15, 0))
        sombra_img.putalpha(s.filter(ImageFilter.GaussianBlur(30 * k)))
        tela.alpha_composite(sombra_img)
    d = ImageDraw.Draw(tela)
    # Cabo.
    p0 = (cx + dx * (r + aro * 0.3), cy + dy * (r + aro * 0.3))
    p1 = (cx + dx * r * 2.2, cy + dy * r * 2.2)
    d.line([p0, p1], fill=MADEIRA_ESCURA + (255,), width=round(r * 0.46))
    d.ellipse((p1[0] - r * 0.23, p1[1] - r * 0.23, p1[0] + r * 0.23, p1[1] + r * 0.23), fill=MADEIRA_ESCURA + (255,))
    q0 = (p0[0] + dx * r * 0.08, p0[1] + dy * r * 0.08)
    d.line([q0, p1], fill=LARANJA + (255,), width=round(r * 0.28))
    d.ellipse((p1[0] - r * 0.14, p1[1] - r * 0.14, p1[0] + r * 0.14, p1[1] + r * 0.14), fill=LARANJA + (255,))
    # Vidro, com a capivara dentro.
    vidro = Image.new('RGBA', tela.size, (0, 0, 0, 0))
    vd = ImageDraw.Draw(vidro)
    passos = 40
    for i in range(passos, 0, -1):
        t = i / passos
        cor = tuple(round(255 + (b - 255) * t) for b in (207, 234, 244))
        rr = r * t
        ox, oy = -r * 0.25 * (1 - t), -r * 0.3 * (1 - t)
        vd.ellipse((cx + ox - rr, cy + oy - rr, cx + ox + rr, cy + oy + rr), fill=cor + (255,))
    vidro.alpha_composite(conteudo_da_lente(tela.width, centro, r))
    m = Image.new('L', tela.size, 0)
    ImageDraw.Draw(m).ellipse((cx - r, cy - r, cx + r, cy + r), fill=255)
    vidro.putalpha(ImageChops.multiply(vidro.split()[3], m))
    tela.alpha_composite(vidro)
    # Reflexo e aro (numa camada à parte, pela transparência do reflexo).
    brilho = Image.new('RGBA', tela.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(brilho)
    d.arc((cx - r * 0.7, cy - r * 0.7, cx + r * 0.7, cy + r * 0.7), 190, 260, fill=(255, 255, 255, 230),
          width=round(r * 0.09))
    d.ellipse((cx - r, cy - r, cx + r, cy + r), outline=MADEIRA_ESCURA + (255,), width=round(aro))
    tela.alpha_composite(brilho)


def icone():
    """O ícone completo, 1024 × 1024, sem transparência."""
    tela = blocos()
    lupa(tela, (round(N * LENTE[0]), round(N * LENTE[1])), round(N * RAIO))
    return tela.convert('RGB').resize((L, L), Image.LANCZOS)


def so_lupa(lado_final, raio_util):
    """Só a lupa (fundo transparente), centrada e do tamanho certo para que
    nenhum pedaço passe do círculo de raio [raio_util] (fração do lado) em
    volta do centro: é a área segura do ícone adaptativo e do "maskable"."""
    n = N
    # Desenha numa tela folgada e mede o quanto a lupa ocupa.
    tela = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    r = round(n * 0.2)
    centro = (round(n * 0.38), round(n * 0.38))
    lupa(tela, centro, r, sombra=False)
    alfa = tela.split()[3].point(lambda v: 255 if v > 24 else 0)
    x0, y0, x1, y1 = alfa.getbbox()
    mx, my = (x0 + x1) / 2, (y0 + y1) / 2
    # Raio do ponto opaco mais longe do meio da caixa.
    pequeno = alfa.resize((256, 256), Image.NEAREST)
    px = pequeno.load()
    esc = n / 256
    maior = 0.0
    for y in range(256):
        for x in range(256):
            if px[x, y]:
                maior = max(maior, math.hypot((x + 0.5) * esc - mx, (y + 0.5) * esc - my))
    maior += esc  # folga da amostragem
    fator = raio_util * n / maior
    # Redesenha com sombra suave, já centrada e na escala certa.
    final = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    cx = n / 2 + (centro[0] - mx) * fator
    cy = n / 2 + (centro[1] - my) * fator
    lupa(final, (round(cx), round(cy)), round(r * fator))
    return final.resize((lado_final, lado_final), Image.LANCZOS)


def salvar(img, caminho):
    caminho = RAIZ / caminho
    caminho.parent.mkdir(parents=True, exist_ok=True)
    img.save(caminho, optimize=True)
    print('  ', caminho.relative_to(RAIZ).as_posix(), f'{img.size[0]}x{img.size[1]}', img.mode)


def main():
    print('Desenhando o ícone...')
    mestre = icone()
    fundo = blocos().convert('RGB').resize((L, L), Image.LANCZOS)

    def lado(n):
        return mestre.resize((n, n), Image.LANCZOS)

    # Lojas (sem alfa).
    salvar(mestre, 'docs/loja/icone-1024.png')
    salvar(lado(512), 'docs/loja/icone-512.png')

    # iOS: cada tamanho do Contents.json, sem alfa.
    pasta = 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
    for img in json.loads((RAIZ / pasta / 'Contents.json').read_text())['images']:
        pts = float(img['size'].split('x')[0])
        escala = int(img['scale'][0])
        salvar(lado(round(pts * escala)), f"{pasta}/{img['filename']}")

    # iOS: abertura (a lupa sobre a cor do LaunchScreen.storyboard).
    abertura = so_lupa(1024, 0.48)
    for sufixo, k in (('', 1), ('@2x', 2), ('@3x', 3)):
        salvar(abertura.resize((200 * k, 200 * k), Image.LANCZOS),
               f'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage{sufixo}.png')

    # Android. Ícone adaptativo de 108 dp: o fundo são os blocos (podem ser
    # recortados à vontade) e a frente é a lupa, inteira dentro do círculo
    # seguro de 66 dp do meio (raio 33/108 do lado).
    res = 'android/app/src/main/res'
    frente = so_lupa(1024, 32 / 108)
    splash = so_lupa(1024, 94 / 288)
    for nome, d in (('mdpi', 1), ('hdpi', 1.5), ('xhdpi', 2), ('xxhdpi', 3), ('xxxhdpi', 4)):
        salvar(lado(round(48 * d)), f'{res}/mipmap-{nome}/ic_launcher.png')
        salvar(fundo.resize((round(108 * d),) * 2, Image.LANCZOS), f'{res}/mipmap-{nome}/ic_launcher_fundo.png')
        salvar(frente.resize((round(108 * d),) * 2, Image.LANCZOS), f'{res}/mipmap-{nome}/ic_launcher_frente.png')
        # Abertura do Android 12+: ícone de 288 dp, círculo visível de 192 dp.
        salvar(splash.resize((round(288 * d),) * 2, Image.LANCZOS), f'{res}/drawable-{nome}/splash_capi.png')

    # Web. O "maskable" pode ser recortado num círculo de 80% do lado: os
    # blocos no fundo e a lupa inteira dentro desse círculo.
    maskable = fundo.convert('RGBA')
    maskable.alpha_composite(so_lupa(L, 0.38))
    maskable = maskable.convert('RGB')
    salvar(lado(32), 'web/favicon.png')
    for n in (192, 512):
        salvar(lado(n), f'web/icons/Icon-{n}.png')
        salvar(maskable.resize((n, n), Image.LANCZOS), f'web/icons/Icon-maskable-{n}.png')


if __name__ == '__main__':
    main()
