"""Gera a arte em pixel do Zing Shop (moedas e notas recoloridas, clientes, maquininha, scanner, lata de cerveja, o céu do menu e as fotos do jornal).

Tudo é desenhado em baixa resolução, pixel a pixel, e salvo em zing-shop-game/assets/. O jogo
escala as imagens com filtro "nearest", então os pixels ficam nítidos. Rode de novo depois de
mudar qualquer desenho:

    python3 tools/gerar_arte.py

Os produtos (maçã, ovos, peixe, carne, sacola) vêm do pack Pixel Mart e só são copiados para
assets/items/; aqui só se recolore a lata de cerveja a partir da lata amarela do pack
(em extras/originais/pixel-mart/).
As moedas vêm do Coins Asset (GreenBear8) e as notas do Dollar (Havran), lidos de
extras/originais/money/; as notas são recoloridas para parecerem com o real.
"""
import colorsys
import random
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent / "zing-shop-game" / "assets"
OUTLINE = (28, 16, 48, 255)


# --- Pequenas ferramentas de desenho (pixel a pixel) -------------------------------------------

def canvas(w, h):
    return np.zeros((h, w, 4), dtype=np.uint8)


def put(img, x, y, color):
    if 0 <= x < img.shape[1] and 0 <= y < img.shape[0]:
        img[y, x] = color


def rect(img, x0, y0, x1, y1, color):
    """Retângulo preenchido, com x1 e y1 incluídos."""
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            put(img, x, y, color)


def gray(v):
    return (v, v, v, 255)


def save(img, path):
    path.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(img, "RGBA").save(path)


def shade(color, factor):
    r, g, b = color[:3]
    return (max(0, min(255, int(r * factor))), max(0, min(255, int(g * factor))), max(0, min(255, int(b * factor))), 255)


def hex_to_rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))


def outline_pass(img, color=OUTLINE):
    """Contorna de escuro todo pixel transparente encostado em pixel pintado."""
    h, w = img.shape[:2]
    out = img.copy()
    for y in range(h):
        for x in range(w):
            if img[y, x, 3] != 0:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and img[ny, nx, 3] != 0:
                    out[y, x] = color
                    break
    return out


# --- Moedas e notas (Coins Asset e Dollar, recoloridos) -----------------------------------------

ORIGINAIS = Path(__file__).resolve().parent.parent / "extras" / "originais" / "money"
COIN_FRAMES = 8
# Cor de cada nota de real (a mesma da mesa de troco, em Money.color_of).
BILL_COLORS = {200: "#7fa8c9", 500: "#b48ad1", 1000: "#e0846f", 2000: "#f2c14e", 5000: "#d9955a", 10000: "#5aa3d9"}


def load_coin_frames(name):
    """As 8 imagens (16x16) de uma moeda girando, do GIF do pack Coins Asset."""
    from PIL import ImageSequence
    gif = Image.open(ORIGINAIS / f"{name}-animated.gif")
    return [np.array(frame.convert("RGBA")) for frame in ImageSequence.Iterator(gif)][:COIN_FRAMES]


def tinted(frames, factor):
    out = []
    for fr in frames:
        f = fr.copy()
        mask = f[:, :, 3] > 0
        f[:, :, :3][mask] = np.clip(f[:, :, :3][mask].astype(float) * factor, 0, 255).astype(np.uint8)
        out.append(f)
    return out


def bimetal(silver, gold):
    """Moeda de R$ 1: anel prateado com miolo dourado, em cada quadro do giro."""
    out = []
    for s_fr, g_fr in zip(silver, gold):
        cols = np.where(s_fr[:, :, 3].max(axis=0) > 0)[0]
        half = max((cols.max() - cols.min() + 1) / 2.0, 0.5)
        cx = (cols.max() + cols.min()) / 2.0
        f = s_fr.copy()
        for y in range(16):
            for x in range(16):
                if f[y, x, 3] == 0:
                    continue
                radius = (((x - cx) / half) * 8.0) ** 2 + (y - 7.5) ** 2
                if radius < 4.6 ** 2:
                    f[y, x] = g_fr[y, x]
        out.append(f)
    return out


def coin_frames_for(value):
    bronze, silver, gold = (load_coin_frames(n) for n in ("bronze", "silver", "gold"))
    return {1: bronze, 10: tinted(gold, 0.88), 25: gold, 50: silver, 100: bimetal(silver, gold)}[value]


def save_coin(value, frames):
    save(frames[0], ROOT / "money" / f"coin_{value}.png")
    sheet = np.concatenate(frames, axis=1)  # os 8 quadros lado a lado, para girar ao passar o mouse
    save(sheet, ROOT / "money" / f"coin_{value}_spin.png")


DIGITS = {  # fonte minúscula 3x5 para o valor da nota
    "0": ("111", "101", "101", "101", "111"),
    "1": ("010", "110", "010", "010", "111"),
    "2": ("111", "001", "111", "100", "111"),
    "5": ("111", "100", "111", "001", "111"),
}


def make_bill(value, color_hex):
    """Nota do pack Dollar (23x10 pixels de arte) recolorida: o verde vira a cor da nota de real
    e o "$" do meio vira o valor (2, 5, 10, 20, 50 ou 100)."""
    src = np.array(Image.open(ORIGINAIS / "single_dollar.png").convert("RGBA").resize((23, 10), Image.NEAREST))
    base = hex_to_rgb(color_hex)
    dark, light = shade(base + (255,), 0.84), shade(base + (255,), 1.1)
    out = src.copy()
    for y in range(10):
        for x in range(23):
            r, g, b, a = src[y, x]
            if a == 0:
                continue
            if r > 240 and g > 240 and b > 240:
                out[y, x] = dark if 7 <= x <= 15 else (255, 255, 255, 255)  # cantos ficam brancos; o "$" some
            else:
                out[y, x] = dark if g < 200 else light
    text = str(value // 100)
    width = len(text) * 4 - 1
    x0, y0 = (23 - width) // 2, 3
    for i, ch in enumerate(text):
        for row, bits in enumerate(DIGITS[ch]):
            for col, bit in enumerate(bits):
                if bit == "1":
                    put(out, x0 + i * 4 + col, y0 + row, (255, 255, 255, 255))
    return out


# --- Maquininha de cartão ----------------------------------------------------------------------

def make_card_machine():
    w, h = 60, 78
    img = canvas(w, h)
    body = (244, 196, 48, 255)   # amarela, como as maquininhas de verdade
    rect(img, 2, 2, w - 3, h - 3, body)
    rect(img, 2, 2, w - 3, 3, shade(body, 1.2))          # luz em cima
    rect(img, w - 5, 4, w - 3, h - 3, shade(body, 0.8))  # sombra no lado
    rect(img, 2, h - 5, w - 3, h - 3, shade(body, 0.8))  # sombra embaixo
    # Entrada do cartão.
    rect(img, 8, 5, w - 9, 6, (60, 44, 18, 255))
    # Tela.
    rect(img, 6, 9, w - 7, 42, (16, 26, 20, 255))
    rect(img, 7, 10, w - 8, 41, (21, 36, 28, 255))
    # Teclado 3x3.
    for row in range(3):
        for col in range(3):
            x = 9 + col * 15
            y = 46 + row * 5
            rect(img, x, y, x + 11, y + 3, (250, 246, 232, 255))
            rect(img, x, y + 3, x + 11, y + 3, (176, 150, 80, 255))
    # Botões de confirmar (verde) e cancelar (vermelho), grandes e com brilho.
    for x0, base, light in ((8, (46, 204, 96, 255), (140, 250, 170, 255)), (36, (232, 56, 60, 255), (255, 140, 140, 255))):
        rect(img, x0, 63, x0 + 15, 71, shade(base, 0.7))      # sombra
        rect(img, x0, 63, x0 + 15, 69, base)
        rect(img, x0 + 1, 64, x0 + 14, 64, light)              # brilho
    return outline_pass(img)


# --- Moldura do scanner (a janela de vidro fica transparente; o jogo pinta o vidro e o laser) -------

def make_scanner_frame():
    size = 50
    img = canvas(size, size)
    metal = (112, 114, 130, 255)
    rect(img, 0, 0, size - 1, size - 1, metal)
    rect(img, 0, 0, size - 1, 1, shade(metal, 1.35))           # luz em cima
    rect(img, 0, size - 2, size - 1, size - 1, shade(metal, 0.6))  # sombra embaixo
    rect(img, 0, 0, 1, size - 1, shade(metal, 1.2))
    rect(img, size - 2, 0, size - 1, size - 1, shade(metal, 0.75))
    for cx, cy in ((3, 3), (size - 4, 3), (3, size - 4), (size - 4, size - 4)):  # parafusos
        rect(img, cx - 1, cy - 1, cx, cy, (60, 60, 74, 255))
    rect(img, 18, size - 5, 31, size - 4, (50, 50, 64, 255))   # fenda do led
    rect(img, 22, size - 5, 27, size - 4, (70, 196, 110, 255))
    # Janela: de 5 a 44 em cada eixo, transparente.
    for y in range(5, 45):
        for x in range(5, 45):
            img[y, x] = (0, 0, 0, 0)
    # Contorno escuro ao redor da moldura e da janela.
    out = img.copy()
    for y in range(size):
        for x in range(size):
            if img[y, x, 3] != 0:
                continue
            if 5 <= x <= 44 and 5 <= y <= 44:
                if x in (5, 44) or y in (5, 44):
                    out[y, x] = OUTLINE
    return out


# --- Clientes (camadas que o jogo pinta com as cores de cada cliente) ----------------------------

W, H = 36, 72


def ellipse_mask(cx, cy, rx, ry):
    return lambda x, y: ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.0


def make_head():
    img = canvas(W, H)
    rect(img, 14, 24, 21, 33, gray(214))                  # pescoço
    rect(img, 14, 31, 21, 33, gray(190))                  # sombra do queixo
    inside = ellipse_mask(17.5, 15.5, 9.6, 10.6)
    for y in range(H):
        for x in range(W):
            if inside(x, y):
                v = 255
                if x >= 23:
                    v = 232
                if y >= 23:
                    v = 240
                img[y, x] = gray(v)
    for ear_x in (6, 28):                                   # orelhas
        rect(img, ear_x, 14, ear_x + 1, 19, gray(238))
    return outline_pass(img)


def make_body():
    img = canvas(W, H)
    # Ombros arredondados e tronco até o fim da tela.
    for y in range(34, H):
        inset = 0 if y > 38 else (38 - y) // 1
        x0, x1 = 3 + min(inset, 4), W - 4 - min(inset, 4)
        for x in range(x0, x1 + 1):
            v = 244 if x < 18 else 214
            img[y, x] = gray(v)
    # Mangas: uma linha escura separando o braço do tronco.
    for y in range(42, H):
        put(img, 10, y, gray(170))
        put(img, 25, y, gray(150))
    # Gola em V.
    for i in range(5):
        rect(img, 14 + i // 2, 33 + i, 21 - i // 2, 33 + i, gray(255))
    for i in range(5):
        put(img, 14 + i // 2, 33 + i, gray(120))
        put(img, 21 - i // 2, 33 + i, gray(120))
    # Botões.
    for y in (46, 53, 60, 67):
        put(img, 17, y, gray(150))
    return outline_pass(img)


def hair_cap(img, y_top=3):
    inside = ellipse_mask(17.5, 14.5, 10.8, 11.6)
    for y in range(H):
        for x in range(W):
            if inside(x, y) and y <= 11:
                img[y, x] = gray(255 if (x + y) % 7 else 230)
    # Costeletas.
    for side in (6, 28):
        rect(img, side, 10, side + 1, 15, gray(235))


def make_hair(style):
    img = canvas(W, H)
    if style == "short":
        hair_cap(img)
    elif style == "long":
        hair_cap(img)
        for side_x in (4, 5, 6, 28, 29, 30):
            rect(img, side_x, 11, side_x, 38, gray(240 if side_x in (5, 29) else 225))
    elif style == "antenna":
        # Careca com duas antenas: uma haste de 1 px com uma bolinha na ponta.
        for ax in (12, 23):
            rect(img, ax, 2, ax, 5, gray(235))
            rect(img, ax - 1, 0, ax + 1, 1, gray(255))
    elif style == "bun":
        hair_cap(img)
        for y in range(0, 8):
            for x in range(W):
                if ((x - 17.5) / 5.0) ** 2 + ((y - 3.5) / 4.0) ** 2 <= 1.0:
                    img[y, x] = gray(250 if x < 18 else 225)
    return outline_pass(img)


def make_face(mood, smile="gentle"):
    img = canvas(W, H)
    dark = OUTLINE
    # Olhos.
    for ex in (12, 22):
        rect(img, ex, 15, ex + 1, 17, dark)
        put(img, ex, 15, (255, 255, 255, 255))
    if mood == "happy":
        for ex in (12, 22):
            put(img, ex, 14, dark)
            put(img, ex + 1, 14, dark)
        blush = (255, 150, 150, 255)
        if smile == "smirk":
            # De canto: assimétrico de propósito (o canto direito sobe mais).
            for x, y in ((13, 22), (14, 23), (15, 23), (16, 23), (17, 23), (18, 23), (19, 23), (20, 22), (21, 21)):
                put(img, x, y, dark)
            for x, y in ((14, 22), (19, 22), (20, 21)):
                put(img, x, y, blush)
        elif smile == "grin":
            # Sorrisão com dentes, simétrico em torno do eixo do rosto (entre x=17 e x=18).
            rect(img, 13, 21, 22, 21, dark)
            put(img, 14, 22, dark)
            put(img, 21, 22, dark)
            rect(img, 15, 22, 20, 22, (255, 255, 255, 255))
            rect(img, 15, 23, 20, 23, dark)
            for x, y in ((11, 20), (12, 20), (23, 20), (24, 20)):
                put(img, x, y, blush)
        else:
            # Sorriso delicado, simétrico, com as bochechas coradas dos dois lados.
            for x, y in ((13, 21), (14, 22), (15, 22), (16, 23), (17, 23), (18, 23), (19, 23), (20, 22), (21, 22), (22, 21)):
                put(img, x, y, dark)
            for x, y in ((11, 20), (12, 20), (23, 20), (24, 20)):
                put(img, x, y, blush)
    elif mood == "nervous":
        # Olhos arregalados espiando para o lado, sobrancelhas preocupadas e boca tremida.
        for ex in (12, 22):
            put(img, ex, 15, (255, 255, 255, 255))
            put(img, ex + 1, 15, (255, 255, 255, 255))
            put(img, ex + 1, 16, (255, 255, 255, 255))
            put(img, ex, 16, dark)
        for x, y in ((10, 13), (11, 12), (12, 12), (23, 12), (24, 12), (25, 13)):
            put(img, x, y, dark)
        for x, y in ((14, 22), (15, 23), (16, 22), (17, 23), (18, 22), (19, 23), (20, 22)):
            put(img, x, y, dark)
    elif mood == "angry":
        for i in range(4):
            put(img, 11 + i, 12 + i // 2 + 0, dark)
            put(img, 24 - i, 12 + i // 2 + 0, dark)
        for x, y in ((13, 23), (14, 22), (15, 22), (16, 22), (17, 22), (18, 22), (19, 22), (20, 22), (21, 23)):
            put(img, x, y, dark)
    else:
        for x in range(14, 21):
            put(img, x, 22, dark)
    return img


# --- Gota de suor (aparece na testa de quem está nervoso) ---------------------------------------

def make_sweat():
    img = canvas(W, H)
    # Gota grande na testa, à direita, e uma menor do outro lado.
    big = [(28, 7), (27, 8), (28, 8), (29, 8), (27, 9), (28, 9), (29, 9), (26, 10), (27, 10), (28, 10), (29, 10), (30, 10),
           (26, 11), (27, 11), (28, 11), (29, 11), (30, 11), (27, 12), (28, 12), (29, 12)]
    small = [(6, 13), (5, 14), (6, 14), (7, 14), (5, 15), (6, 15), (7, 15), (6, 16)]
    for x, y in big + small:
        put(img, x, y, (96, 190, 255, 255))
    for x, y in ((27, 10), (27, 11), (5, 15)):
        put(img, x, y, (235, 250, 255, 255))
    return outline_pass(img)


# --- Lata de cerveja (recolorida da lata amarela do Pixel Mart) -------------------------------

def make_beer_can():
    src = ORIGINAIS.parent / "pixel-mart" / "soft_drink_yellow.png"
    if not src.exists():
        return None
    img = np.array(Image.open(src).convert("RGBA"))
    out = img.copy()
    for y in range(img.shape[0]):
        for x in range(img.shape[1]):
            r, g, b, a = img[y, x]
            if a == 0:
                continue
            h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            if s > 0.25 and 0.1 < h < 0.2:           # amarelo da lata -> âmbar de cerveja
                h = 0.085
                s = min(1.0, s * 1.15)
                v = v * 0.92
            r2, g2, b2 = colorsys.hsv_to_rgb(h, s, v)
            out[y, x] = (int(r2 * 255), int(g2 * 255), int(b2 * 255), a)
    return out


# --- Céu do menu --------------------------------------------------------------------------------

def make_menu_sky():
    w, h = 320, 180
    img = canvas(w, h)
    top, bottom = (26, 14, 60), (92, 52, 140)
    bands = 9
    for y in range(h):
        t = y / (h - 1)
        band = int(t * bands)
        # Degradê em faixas, com serrilhado (dithering) na emenda entre elas.
        t_q = band / bands
        nxt = (band + 1) / bands
        edge = (t * bands) - band
        use_next = edge > 0.75 and (y % 2 == 0)
        tt = nxt if use_next else t_q
        color = tuple(int(top[i] + (bottom[i] - top[i]) * tt) for i in range(3)) + (255,)
        rect(img, 0, y, w - 1, y, color)
    rng = random.Random(4)
    for _ in range(60):                               # estrelas
        x, y = rng.randrange(w), rng.randrange(int(h * 0.65))
        c = (255, 238, 170, 255) if rng.random() < 0.5 else (255, 255, 255, 255)
        put(img, x, y, c)
        if rng.random() < 0.2:
            put(img, x + 1, y, c); put(img, x - 1, y, c); put(img, x, y + 1, c); put(img, x, y - 1, c)
    # Lua.
    mcx, mcy, mr = 255, 36, 17
    for y in range(h):
        for x in range(w):
            d = ((x - mcx) ** 2 + (y - mcy) ** 2) ** 0.5
            if d <= mr:
                img[y, x] = (255, 232, 130, 255) if d < mr - 2 else (240, 205, 100, 255)
    for cx, cy, r in ((248, 30, 3), (260, 44, 4), (264, 28, 2)):  # crateras
        for y in range(h):
            for x in range(w):
                if ((x - cx) ** 2 + (y - cy) ** 2) ** 0.5 <= r:
                    img[y, x] = (232, 196, 100, 255)

    def cloud(cx, cy, scale):
        puffs = [(0, 0, 9), (10, -3, 11), (22, 0, 9), (11, 4, 12)]
        for y in range(h):
            for x in range(w):
                if y > cy + 9 * scale:  # fundo reto
                    continue
                for px, py, pr in puffs:
                    if ((x - (cx + px * scale)) ** 2 + (y - (cy + py * scale)) ** 2) ** 0.5 <= pr * scale:
                        shade_row = (y - cy) / (12.0 * scale)
                        img[y, x] = (255, 152, 190, 255) if shade_row < 0.15 else (190, 110, 200, 255)
                        break
    cloud(40, 40, 1.1)
    cloud(150, 62, 0.9)
    cloud(236, 90, 1.2)
    # Silhueta: prateleiras do mercado, de noite.
    for x in range(0, w, 1):
        top_y = 150 + int(4 * ((x // 20) % 2))
        rect(img, x, top_y, x, h - 1, (20, 10, 44, 255))
    for x0 in range(8, w, 40):
        rect(img, x0, 138, x0 + 26, 149, (36, 20, 70, 255))
        for k in range(4):
            rect(img, x0 + 2 + k * 6, 140, x0 + 5 + k * 6, 147, (120, 70, 170, 255) if (k + x0) % 2 else (210, 120, 150, 255))
    return img



# --- Fotos do jornal (Folha do Bairro) -----------------------------------------------------------
# Desenhadas em tons de cinza e passadas por um pontilhado ordenado, como foto impressa em jornal.

NEWS_W, NEWS_H = 64, 44
BAYER4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0
NEWS_LEVELS = (24, 78, 136, 192, 240)
PRINT_TINT = (1.0, 0.97, 0.9)   # papel levemente amarelado

TINY_FONT = {
    "Z": ("111", "001", "010", "100", "111"), "I": ("111", "010", "010", "010", "111"),
    "N": ("101", "111", "111", "111", "101"), "G": ("111", "100", "101", "101", "111"),
    "S": ("111", "100", "111", "001", "111"), "H": ("101", "101", "111", "101", "101"),
    "O": ("111", "101", "101", "101", "111"), "P": ("111", "101", "111", "100", "100"),
    " ": ("000", "000", "000", "000", "000"),
    "0": ("111", "101", "101", "101", "111"), "3": ("111", "001", "111", "001", "111"),
    "X": ("101", "101", "010", "101", "101"),
}


def gray_canvas(w, h, v):
    return np.full((h, w), float(v))


def gfill(img, inside, v):
    for y in range(img.shape[0]):
        for x in range(img.shape[1]):
            if inside(x, y):
                img[y, x] = v


def grect(img, x0, y0, x1, y1, v):
    img[max(0, y0):y1 + 1, max(0, x0):x1 + 1] = v


def tiny_text(img, text, x, y, v):
    for ch in text:
        for row, bits in enumerate(TINY_FONT[ch]):
            for col, bit in enumerate(bits):
                if bit == "1" and 0 <= y + row < img.shape[0] and 0 <= x + col < img.shape[1]:
                    img[y + row, x + col] = v
        x += 4


def print_photo(img):
    """Pontilhado ordenado (Bayer 4x4) em poucos tons de cinza, com o papel amarelado."""
    h, w = img.shape
    out = canvas(w, h)
    for y in range(h):
        for x in range(w):
            v = img[y, x]
            lo = max([l for l in NEWS_LEVELS if l <= v], default=NEWS_LEVELS[0])
            hi = min([l for l in NEWS_LEVELS if l >= v], default=NEWS_LEVELS[-1])
            if hi != lo and (v - lo) / (hi - lo) > BAYER4[y % 4, x % 4]:
                lo = hi
            out[y, x] = (int(lo * PRINT_TINT[0]), int(lo * PRINT_TINT[1]), int(lo * PRINT_TINT[2]), 255)
    return out


def make_news_football():
    """Gramado do Gre-Nal: arquibancada, placar 3 X 0, gol com rede e a bola entrando."""
    img = gray_canvas(NEWS_W, NEWS_H, 205)
    rng = random.Random(11)
    grect(img, 0, 0, 63, 13, 52)                                        # arquibancada
    for _ in range(90):                                                 # torcida: pontinhos claros e escuros
        x, y = rng.randrange(NEWS_W), rng.randrange(1, 13)
        img[y, x] = rng.choice((30, 150, 200, 235))
    grect(img, 20, 2, 44, 8, 22)                                        # placar
    grect(img, 20, 2, 44, 2, 150)
    tiny_text(img, "3 X 0", 25, 3, 240)
    for x in range(64):                                                 # gramado em faixas
        grect(img, x, 14, x, 43, 112 if (x // 6) % 2 == 0 else 128)
    grect(img, 0, 14, 63, 14, 230)                                      # linha de fundo
    grect(img, 38, 14, 38, 43, 230)                                     # linha da grande área
    grect(img, 38, 43, 63, 43, 230)
    gfill(img, lambda x, y: abs(((x - 20) ** 2 + (y - 36) ** 2) ** 0.5 - 8) < 0.7 and y <= 42, 230)   # círculo central
    grect(img, 44, 17, 62, 34, 150)                                     # rede do gol
    for x in range(44, 63, 3):
        grect(img, x, 17, x, 34, 215)
    for y in range(17, 35, 3):
        grect(img, 44, y, 62, y, 215)
    grect(img, 43, 16, 63, 17, 250)                                     # travessão e traves
    grect(img, 43, 16, 44, 35, 250)
    grect(img, 62, 16, 63, 35, 250)
    bx, by = 34, 30                                                     # bola indo pro gol
    for k in range(1, 5):                                               # rastro
        img[by + k // 2, bx - 3 * k] = 190
    gfill(img, lambda x, y: (x - bx) ** 2 + (y - by) ** 2 <= 9, 248)
    gfill(img, lambda x, y: (x - bx) ** 2 + (y - by) ** 2 <= 1.5 and (x + y) % 2 == 0, 30)
    img[by - 2, bx + 1] = 30; img[by + 2, bx - 1] = 30
    return print_photo(img)


def make_news_rain():
    """Nuvem pesada soltando chuva sobre os telhados do bairro, com um guarda-chuva na rua."""
    img = gray_canvas(NEWS_W, NEWS_H, 92)
    rng = random.Random(5)
    for cx, cy, rx, ry, v in ((16, 8, 14, 6, 214), (34, 6, 16, 7, 224), (50, 9, 13, 6, 210), (28, 11, 18, 5, 200)):
        gfill(img, lambda x, y: ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1, v)
    for _ in range(70):                                                 # pingos de chuva (riscos inclinados)
        x, y = rng.randrange(-4, NEWS_W), rng.randrange(14, 40)
        for k in range(3):
            if 0 <= x - k < NEWS_W and y + 2 * k < NEWS_H:
                img[y + 2 * k, x - k] = 225
    heights = (34, 31, 36, 29, 33, 35, 30, 34)                          # telhados
    for i, top in enumerate(heights):
        x0 = i * 8
        grect(img, x0, top, x0 + 7, 43, 36)
        for wy in range(top + 3, 42, 4):
            for wx in (x0 + 2, x0 + 5):
                if rng.random() < 0.55:
                    img[wy, wx] = 215
    gfill(img, lambda x, y: ((x - 46) / 6) ** 2 + ((y - 33) / 3.2) ** 2 <= 1 and y <= 33, 244)   # guarda-chuva
    grect(img, 46, 33, 46, 40, 20)
    grect(img, 45, 41, 47, 43, 20)
    return print_photo(img)


def make_news_ufo():
    """Disco voador sobre os telhados do bairro, abduzindo um carrinho de compras."""
    img = gray_canvas(NEWS_W, NEWS_H, 88)
    rng = random.Random(7)
    for _ in range(26):
        img[rng.randrange(0, 26), rng.randrange(NEWS_W)] = 235
    for y in range(17, 37):                                             # raio de luz
        t = (y - 17) / 19
        half = int(5 + t * 13)
        for x in range(32 - half, 32 + half + 1):
            if 0 <= x < NEWS_W:
                img[y, x] = min(255, img[y, x] + 70)
    gfill(img, lambda x, y: ((x - 32) / 7) ** 2 + ((y - 11) / 6) ** 2 <= 1 and y <= 12, 232)   # cúpula
    gfill(img, lambda x, y: ((x - 32) / 17) ** 2 + ((y - 14) / 4) ** 2 <= 1, 176)              # disco
    grect(img, 16, 15, 48, 15, 120)
    for x in range(19, 47, 4):                                          # luzinhas
        img[14, x] = 255
    grect(img, 28, 24, 36, 27, 30)                                      # carrinho subindo
    grect(img, 29, 25, 35, 26, 150)
    grect(img, 36, 22, 37, 23, 30)
    img[29, 29] = 30; img[29, 35] = 30
    grect(img, 29, 28, 35, 28, 30)
    heights = (34, 31, 36, 29, 33, 35, 30, 34)                          # telhados
    for i, top in enumerate(heights):
        x0 = i * 8
        grect(img, x0, top, x0 + 7, 43, 34)
        for wy in range(top + 3, 42, 4):
            for wx in (x0 + 2, x0 + 5):
                if rng.random() < 0.55:
                    img[wy, wx] = 210
    return print_photo(img)


def make_news_alien(happy=True):
    """O Zorg sorrindo e acenando (boa notícia) ou triste, com uma lágrima (foi barrado)."""
    img = gray_canvas(NEWS_W, NEWS_H, 214)
    for y in (8, 20, 32):                                               # prateleiras ao fundo
        grect(img, 0, y, 63, y, 186)
    gfill(img, lambda x, y: y >= 34 and abs(x - 32) <= 12 + (y - 34), 92)        # ombros (camisa)
    gfill(img, lambda x, y: ((x - 32) / 12.5) ** 2 + ((y - 20) / 13) ** 2 <= 1, 146)  # cabeça
    for ax, tip in ((26, 21), (38, 43)):                                # antenas
        for k in range(6):
            x = ax + (tip - ax) * k // 10
            img[7 - k, x] = 60
        grect(img, tip - 1 if tip < 32 else tip - 1, 0, tip if tip < 32 else tip, 1, 236)
    for ex in (26, 38):                                                 # olhos grandes
        gfill(img, lambda x, y: ((x - ex) / 3.6) ** 2 + ((y - 19) / 4.6) ** 2 <= 1, 18)
        img[17, ex - 1] = 255
    if happy:
        for x in range(27, 38):                                         # sorriso
            y = 27 + (1 if 29 <= x <= 35 else 0)
            img[y, x] = 30
        hand = gray_canvas(NEWS_W, NEWS_H, 0)                           # mão aberta acenando
        grect(hand, 51, 25, 55, 35, 1)                                  # braço
        grect(hand, 47, 16, 57, 25, 1)                                  # palma
        for fx in (47, 51, 55):                                         # três dedos abertos, com vão
            grect(hand, fx, 8 + (2 if fx != 51 else 0), fx + 1, 15, 1)
        grect(hand, 43, 19, 45, 21, 1)                                  # polegar
        for y in range(NEWS_H):
            for x in range(NEWS_W):
                if hand[y, x]:
                    img[y, x] = 146
                elif hand[max(0, y - 1):y + 2, max(0, x - 1):x + 2].any():
                    img[y, x] = 40
    else:
        for x in range(28, 37):                                         # boca triste
            y = 29 - (1 if 30 <= x <= 34 else 0)
            img[y, x] = 30
        for k in range(4):                                              # sobrancelhas caídas
            img[14 - k // 2, 22 + k] = 40
            img[14 - k // 2, 42 - k] = 40
        grect(img, 24, 24, 24, 26, 250)                                 # lágrima
        img[27, 24] = 250
    return print_photo(img)


# --- Principal -----------------------------------------------------------------------------------

def main():
    for value in (1, 10, 25, 50, 100):
        save_coin(value, coin_frames_for(value))
    for value, color in BILL_COLORS.items():
        save(make_bill(value, color), ROOT / "money" / f"bill_{value}.png")
    save(make_card_machine(), ROOT / "checkout" / "card_machine.png")
    save(make_scanner_frame(), ROOT / "checkout" / "scanner_frame.png")
    save(make_head(), ROOT / "characters" / "head.png")
    save(make_sweat(), ROOT / "characters" / "sweat.png")
    save(make_body(), ROOT / "characters" / "body.png")
    for style in ("short", "long", "bun", "antenna"):
        save(make_hair(style), ROOT / "characters" / f"hair_{style}.png")
    for mood in ("neutral", "happy", "angry", "nervous"):
        save(make_face(mood), ROOT / "characters" / f"face_{mood}.png")
    # Variações do rosto feliz (o `face_happy.png` é o sorriso delicado).
    for smile in ("grin", "smirk"):
        save(make_face("happy", smile), ROOT / "characters" / f"face_happy_{smile}.png")
    beer = make_beer_can()
    if beer is not None:
        save(beer, ROOT / "items" / "beer_can.png")
    save(make_menu_sky(), ROOT / "ui" / "menu_sky.png")
    save(make_news_football(), ROOT / "news" / "futebol.png")
    save(make_news_rain(), ROOT / "news" / "chuva.png")
    save(make_news_ufo(), ROOT / "news" / "ovni.png")
    save(make_news_alien(happy=True), ROOT / "news" / "alien_feliz.png")
    save(make_news_alien(happy=False), ROOT / "news" / "alien_triste.png")
    print("Arte gerada em", ROOT)


if __name__ == "__main__":
    main()
