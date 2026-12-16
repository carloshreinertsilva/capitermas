"""Monta as capis do álbum (assets/album/) vestindo a capivara com os
acessórios do CapiBlocks, que são do mesmo dono e do mesmo estilo.

Uso:
  python tool/gerar_boia.py <pasta da boia>
  python tool/gerar_album.py <pasta assets/capi do CapiBlocks> <pasta da boia>

A boia é a única peça própria: em duas camadas, para a capi ficar dentro
dela (tool/gerar_boia.py).

Precisa de numpy e Pillow. Só lê a pasta do CapiBlocks. Para mudar um disfarce,
edite CAPIS e rode de novo; a ordem e os nomes ficam em lib/core/album.dart.
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image

DESTINO = Path(__file__).resolve().parent.parent / "assets" / "album"
LADO = 480

# Pose "feliz": meio dos olhos e distância entre eles, em frações da
# largura e da altura da imagem (medidas do CapiBlocks).
OLHO_X, OLHO_Y, OLHOS = 699.5 / 1400, 379.5 / 1640, 609 / 1400

# Acessório: largura, dx, dy (em distâncias entre os olhos), ponto de apoio
# (fx, fy), atrás do corpo, e se dá a volta no pescoço (some sob o queixo).
ITENS = {
    "helmet": (1.78, 0, -0.17, 0.5, 1, False, False),
    "straw": (2.15, 0, -0.14, 0.5, 1, False, False),
    "pirate": (1.95, 0, -0.2, 0.5, 1, False, False),
    "touca": (1.62, 0, -0.1, 0.5, 1, False, False),
    "chef": (1.42, 0, -0.3, 0.5, 1, False, False),
    "wizard": (1.95, 0, -0.2, 0.5, 1, False, False),
    "vip": (1.35, 0, -0.36, 0.5, 1, False, False),
    "crown": (1.15, 0, -0.44, 0.5, 1, False, False),
    "oculos_sol": (1.72, 0, 0, 0.5, 0.5, False, False),
    "oculos_coracao": (1.78, 0, 0, 0.5, 0.5, False, False),
    "mascara_heroi": (1.74, 0, -0.02, 0.5, 0.5, False, False),
    "monoculo": (0.62, 0.5, 0, 0.45, 0.43, False, False),
    "bigode": (1.02, 0, 0.5, 0.5, 0.42, False, False),
    "gravata": (0.72, 0, 1.05, 0.5, 0.5, False, False),
    "cachecol": (1.55, 0, 0.86, 0.5, 0.40, False, True),
    "lenco": (1.25, 0, 0.86, 0.5, 0.30, False, True),
    "colar_flores": (1.6, 0, 0.82, 0.5, 0.5, False, True),
    "asinhas": (3.2, 0, 1.15, 0.5, 0.5, True, False),
    "capa_real": (2.6, 0, 2.05, 0.5, 1, True, False),
}

# id da capi (lib/core/album.dart): pelagem e acessórios.
CAPIS = {
    "roca": ("caramelo", ["lenco", "straw"]),
    "chef": ("caramelo", ["gravata", "chef"]),
    "ferias": ("caramelo", ["boia", "oculos_sol"]),
    "obra": ("chocolate", ["helmet"]),
    "pirata": ("caramelo", ["lenco", "pirate"]),
    "inverno": ("neve", ["cachecol", "touca"]),
    "florida": ("caramelo", ["colar_flores", "oculos_coracao"]),
    "detetive": ("chocolate", ["gravata", "bigode", "monoculo", "vip"]),
    "mago": ("galaxia", ["wizard"]),
    "heroi": ("caramelo", ["capa_real", "mascara_heroi"]),
    "nuvem": ("neve", ["asinhas"]),
    "rei": ("dourado", ["capa_real", "crown"]),
}


# Cor do pelo, do mais escuro ao mais claro. As outras (caramelo e
# chocolate) usam a imagem do CapiBlocks como está.
PELAGENS = {
    "neve": [(70, 62, 72), (176, 168, 178), (240, 237, 238), (255, 255, 255)],
    "dourado": [(84, 50, 14), (196, 138, 40), (250, 205, 92), (255, 238, 170)],
    "galaxia": [(34, 20, 84), (72, 48, 160), (122, 92, 224), (190, 168, 255)],
}

# Olhos, bochechas e dente (centro e raios, na imagem de 615 × 720): ficam
# com a cor original.
DETALHES = [
    (175, 158, 30, 40),
    (439, 158, 30, 40),
    (133, 231, 32, 26),
    (480, 231, 32, 26),
    (307, 352, 34, 20),
]
BOCHECHAS = {(133, 231), (480, 231)}


def vestir_pelo(origem: Path, pelagem: str) -> Image.Image:
    if pelagem not in PELAGENS:
        return Image.open(origem / "poses" / f"feliz_{pelagem}.webp").convert("RGBA")
    img = Image.open(origem / "poses" / "feliz_caramelo.webp").convert("RGBA")
    a = np.asarray(img).astype(float)
    # O vermelho dá a luz e a sombra sem o corado das bochechas.
    tons = np.array(PELAGENS[pelagem], float)
    cor = np.stack(
        [np.interp(a[..., 0], [40, 120, 222, 255], tons[:, i]) for i in range(3)], -1
    )
    maior = a[..., :3].max(-1)
    # O preto dos olhos não tem cor, por mais que a conta diga que tem.
    saturacao = np.where(maior > 70, 1 - a[..., :3].min(-1) / maior.clip(1), 0)
    y, x = np.mgrid[0 : a.shape[0], 0 : a.shape[1]]
    for cx, cy, rx, ry in DETALHES:
        k = np.hypot((x - cx) / rx, (y - cy) / ry)
        m = np.clip((1.0 - k) / 0.12, 0, 1)
        if (cx, cy) not in BOCHECHAS:
            # Só o preto e o branco: o pelo em volta muda de cor.
            m *= np.clip((0.5 - saturacao) / 0.15, 0, 1)
        m = m[..., None]
        cor = cor * (1 - m) + a[..., :3] * m
    a[..., :3] = cor
    return Image.fromarray(a.clip(0, 255).astype("uint8"))


def tirar_da_cabeca(img: Image.Image, x: float, y: float) -> None:
    """Apaga de [img] (com o canto em x, y do corpo) o que cai na cabeça."""
    a = np.asarray(img).copy()
    py, px = np.mgrid[0 : a.shape[0], 0 : a.shape[1]]
    k = (np.abs(px + x - 307) / 236) ** 3 + (np.abs(py + y - 250) / 166) ** 3
    a[..., 3] = a[..., 3] * np.clip((k - 1) / 0.03, 0, 1)
    img.paste(Image.fromarray(a))


# Boia: altura do centro dela (em distâncias entre os olhos) e, na imagem,
# a fração da altura em que o centro está (tool/gerar_boia.py).
BOIA_LARGURA, BOIA_DY, BOIA_FY = 3.0, 1.3, 1.0 / 1.85


def montar(origem: Path, boia: Path, pelagem: str, itens: list[str]) -> Image.Image:
    corpo = vestir_pelo(origem, pelagem)
    w, h = corpo.size
    # Folga para chapéus e asas.
    folga = 500
    tela = Image.new("RGBA", (w + folga * 2, h + folga * 2))
    d = OLHOS * w

    def por(item: str, atras: bool) -> None:
        if item == "boia":
            larg, dx, dy, fx, fy = BOIA_LARGURA, 0, BOIA_DY, 0.5, BOIA_FY
            volta = False
            nome = "boia_inteira" if atras else "boia_frente"
            img = Image.open(boia / f"{nome}.png")
        else:
            larg, dx, dy, fx, fy, so_atras, volta = ITENS[item]
            if atras and not (so_atras or volta) or not atras and so_atras:
                return
            img = Image.open(origem / "itens" / f"{item}.webp").convert("RGBA")
        iw = round(larg * d)
        ih = round(iw * img.height / img.width)
        img = img.resize((iw, ih), Image.LANCZOS)
        x = folga + OLHO_X * w + dx * d - fx * iw
        y = folga + OLHO_Y * h + dy * d - fy * ih
        if volta and not atras:
            tirar_da_cabeca(img, round(x) - folga, round(y) - folga)
        tela.alpha_composite(img, (round(x), round(y)))

    for i in itens:
        por(i, True)
    tela.alpha_composite(corpo, (folga, folga))
    for i in itens:
        por(i, False)
    return tela


def main() -> None:
    origem, boia = Path(sys.argv[1]), Path(sys.argv[2])
    DESTINO.mkdir(parents=True, exist_ok=True)
    for nome, (pelagem, itens) in CAPIS.items():
        tela = montar(origem, boia, pelagem, itens)
        tela = tela.crop(tela.getbbox())
        tela.thumbnail((LADO, LADO), Image.LANCZOS)
        # Quadrado, com os pés no chão.
        fim = Image.new("RGBA", (LADO, LADO))
        fim.alpha_composite(tela, ((LADO - tela.width) // 2, LADO - tela.height))
        fim.save(DESTINO / f"{nome}.webp", quality=86, method=6)
        print(nome, (DESTINO / f"{nome}.webp").stat().st_size // 1024, "KB")


if __name__ == "__main__":
    main()
