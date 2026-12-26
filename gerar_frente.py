"""Primeiro plano de baixo (aparece com o celular em pe): o lado de ca da rua, em 4 camadas
de parallax (quanto mais embaixo = mais perto da camera = mais rapido):
  5a: calcada, murinho com grade e roseiras      (1,1)
  5b: fileira de casinhas pequenas e arvores     (1,2)
  5c: pista de carro                             (1,3)  + carrinhos (car_*.png)
  5d: casinhas maiores, arvores e jardins        (1,45)
Tudo tileavel na horizontal (2048) e em imagens prontas."""
import math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import gaussian_filter, zoom

W, H = 2048, 1100
OUT = "/home/claude/briga/assets/cenario/"
rng = random.Random(5)
INK = (34, 28, 26, 255)


def noise(h, w, scale, seed):
    r = np.random.default_rng(seed)
    sh, sw = max(2, h // scale), max(2, w // scale)
    n = gaussian_filter(r.random((sh, sw)), 1.0, mode="wrap")
    n = zoom(n, (h / sh, w / sw), order=1, mode="grid-wrap")[:h, :w]
    return (n - n.min()) / (n.max() - n.min() + 1e-6)


img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
d = ImageDraw.Draw(img)


def wrap(fn, x, *a, **k):
    """desenha no x e tambem do outro lado da emenda (para repetir sem corte)"""
    for dx in (-W, 0, W):
        fn(x + dx, *a, **k)


# ---------------------------------------------------- meio-fio e calcada de ca
chao = Image.open(OUT + "4_chao.png")
calcada = chao.crop((0, 650, W, 794)).transpose(Image.FLIP_TOP_BOTTOM)   # meio-fio fica em cima
img.alpha_composite(calcada, (0, 18))
CALC_FIM = 18 + 144


# ------------------------------------------------------- murinho com grade
MURO_Y = CALC_FIM - 6
MURO_H = 70
d.rectangle([0, MURO_Y, W, MURO_Y + MURO_H], fill=(214, 206, 190, 255))
d.rectangle([0, MURO_Y, W, MURO_Y + 10], fill=(236, 230, 218, 255))
d.line([0, MURO_Y + MURO_H, W, MURO_Y + MURO_H], fill=(150, 140, 125, 255), width=5)
for x in range(0, W, 64):          # juntas das pedras
    d.line([x, MURO_Y + 12, x, MURO_Y + MURO_H - 2], fill=(180, 170, 155, 255), width=2)
GRADE_Y = MURO_Y - 70
d.rectangle([0, GRADE_Y, W, GRADE_Y + 6], fill=(40, 42, 40, 255))
for x in range(0, W, 22):
    d.line([x, GRADE_Y, x, MURO_Y], fill=(40, 42, 40, 255), width=4)
    d.polygon([(x - 6, GRADE_Y), (x, GRADE_Y - 12), (x + 6, GRADE_Y)], fill=(40, 42, 40, 255))
for x in range(0, W, 256):         # pilaretes do muro
    d.rectangle([x - 16, GRADE_Y - 18, x + 16, MURO_Y + MURO_H], fill=(226, 218, 204, 255), outline=(150, 140, 125, 255), width=3)
    d.rectangle([x - 22, GRADE_Y - 28, x + 22, GRADE_Y - 16], fill=(240, 234, 222, 255), outline=(150, 140, 125, 255), width=3)


def roseira(x, y, larg, alt, seed):
    r = random.Random(seed)
    for _ in range(int(larg * alt / 90)):
        px = x + r.uniform(-larg / 2, larg / 2)
        py = y - r.uniform(0, alt) * (1 - abs(px - x) / (larg * 0.6))
        rr = r.uniform(9, 16)
        g = r.choice([(46, 110, 52), (60, 132, 60), (38, 92, 44)])
        d.ellipse([px - rr, py - rr, px + rr, py + rr], fill=g + (255,))
    for _ in range(int(larg / 9)):
        px = x + r.uniform(-larg / 2.2, larg / 2.2)
        py = y - r.uniform(5, alt * 0.9) * (1 - abs(px - x) / (larg * 0.7))
        cor = r.choice([(214, 36, 60), (236, 92, 128), (250, 200, 210), (196, 20, 40)])
        rr = r.uniform(6, 9)
        d.ellipse([px - rr, py - rr, px + rr, py + rr], fill=cor + (255,), outline=(120, 15, 30, 255))
        d.ellipse([px - rr * 0.4, py - rr * 0.4, px + rr * 0.4, py + rr * 0.4], fill=tuple(max(0, c - 50) for c in cor) + (255,))


# roseiras subindo pela grade
for i, x in enumerate(range(90, W, 330)):
    wrap(lambda xx, s=i: roseira(xx, MURO_Y + 8, 170, 110, 100 + s), x)


# --------------------------------------------------- casinhas descendo a ladeira
CORES = [(238, 232, 220), (236, 206, 120), (228, 168, 150), (190, 210, 222), (226, 214, 180), (244, 238, 230)]
TELHA = [(182, 82, 52), (196, 96, 60), (166, 74, 48)]


def casinha(x, base, larg, alt, s, seed):
    """casinha vista de frente e um pouco de cima: parede, janelas, porta e telhado de barro"""
    r = random.Random(seed)
    cor = r.choice(CORES)
    tel = r.choice(TELHA)
    top = base - alt
    d.rectangle([x, top, x + larg, base], fill=cor + (255,), outline=INK, width=max(2, int(3 * s)))
    # barra de baixo (rodape)
    d.rectangle([x, base - 14 * s, x + larg, base], fill=(170, 160, 145, 255))
    # telhado (trapezio) com fileiras de telha
    th = 44 * s
    d.polygon([(x - 12 * s, top), (x + larg + 12 * s, top), (x + larg - 6 * s, top - th), (x + 6 * s, top - th)],
              fill=tel + (255,), outline=INK)
    for k in range(1, 4):
        yy = top - th * k / 4
        d.line([x - 12 * s + 18 * s * k / 4, yy, x + larg + 12 * s - 18 * s * k / 4, yy], fill=tuple(c - 30 for c in tel) + (255,), width=max(1, int(2 * s)))
    # chamine
    if r.random() < 0.6:
        cx = x + larg * r.uniform(0.2, 0.8)
        d.rectangle([cx, top - th - 22 * s, cx + 18 * s, top - th * 0.3], fill=(230, 224, 214, 255), outline=INK, width=2)
    # porta e janelas
    pw = 30 * s
    px = x + larg * r.uniform(0.15, 0.55)
    d.rectangle([px, base - 64 * s, px + pw, base - 14 * s], fill=r.choice([(90, 55, 35), (40, 80, 60), (60, 70, 110)]) + (255,), outline=INK, width=2)
    for k in range(int(larg / (60 * s))):
        wx = x + 14 * s + k * 60 * s
        if abs(wx - px) < 44 * s:
            continue
        d.rectangle([wx, top + 18 * s, wx + 30 * s, top + 52 * s], fill=(110, 130, 150, 255), outline=(240, 236, 228, 255), width=max(2, int(3 * s)))
        d.rectangle([wx - 4 * s, top + 52 * s, wx + 34 * s, top + 58 * s], fill=(200, 192, 180, 255))
        if r.random() < 0.5:   # vasinho de flor na janela
            for f in range(3):
                fx = wx + 6 * s + f * 9 * s
                d.ellipse([fx - 5 * s, top + 44 * s, fx + 5 * s, top + 54 * s], fill=r.choice([(214, 36, 60), (240, 200, 60), (236, 92, 128)]) + (255,))


def cerquinha(x0, x1, y, s):
    """cerca branca de madeira"""
    d.rectangle([x0, y - 26 * s, x1, y - 20 * s], fill=(244, 242, 236, 255), outline=INK)
    d.rectangle([x0, y - 12 * s, x1, y - 6 * s], fill=(244, 242, 236, 255), outline=INK)
    x = x0
    while x < x1:
        d.polygon([(x, y), (x, y - 34 * s), (x + 5 * s, y - 40 * s), (x + 10 * s, y - 34 * s), (x + 10 * s, y)],
                  fill=(250, 248, 244, 255), outline=INK)
        x += 18 * s


def fileira(y_base, s, seed, x_off):
    """uma fileira de casinhas com jardins entre elas (mais embaixo = mais perto = maior)"""
    r = random.Random(seed)
    x = x_off
    while x < W + x_off:
        larg = r.randint(int(190 * s), int(300 * s))
        alt = r.randint(int(110 * s), int(150 * s))
        wrap(lambda xx, a=alt, l=larg, sd=r.randint(0, 9999): casinha(xx, y_base, l, a, s, sd), x)
        x += larg + 20 * s
        jardim = r.randint(int(90 * s), int(160 * s))
        # jardim: grama, roseira e cerquinha na frente
        wrap(lambda xx, j=jardim: d.rectangle([xx - 10 * s, y_base - 30 * s, xx + j, y_base], fill=(92, 150, 70, 255)), x)
        wrap(lambda xx, j=jardim, sd=r.randint(0, 9999): roseira(xx + j / 2, y_base - 20 * s, j * 0.9, 70 * s, sd), x)
        wrap(lambda xx, j=jardim: cerquinha(xx - 8 * s, xx + j, y_base + 2, s), x)
        x += jardim + 20 * s




def nova(h):
    global img, d
    img = Image.new("RGBA", (W, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)


def arvore(x, base, s, seed):
    """arvore de rua: tronco e copa redonda de varias bolas de folhas"""
    r = random.Random(seed)
    th = 90 * s
    d.rectangle([x - 9 * s, base - th, x + 9 * s, base], fill=(96, 66, 42, 255), outline=INK)
    d.line([x - 3 * s, base - th, x - 3 * s, base], fill=(120, 86, 56, 255), width=max(1, int(3 * s)))
    cy = base - th - 40 * s
    bolas = [(r.uniform(-48, 48) * s, r.uniform(-40, 30) * s, r.uniform(26, 40) * s) for _ in range(9)]
    for bx, by, br in bolas:     # contorno
        d.ellipse([x + bx - br - 3, cy + by - br - 3, x + bx + br + 3, cy + by + br + 3], fill=INK)
    for bx, by, br in bolas:
        g = r.choice([(52, 120, 56), (64, 140, 62), (44, 104, 50)])
        d.ellipse([x + bx - br, cy + by - br, x + bx + br, cy + by + br], fill=g + (255,))
    for bx, by, br in bolas[:5]:   # luz por cima
        d.ellipse([x + bx - br * 0.5, cy + by - br * 0.8, x + bx + br * 0.3, cy + by - br * 0.1], fill=(96, 170, 84, 255))


def fileira_casas(y_base, s, seed, x_off, arvores=True, jardins=True):
    r = random.Random(seed)
    x = x_off
    while x < W + x_off:
        larg = r.randint(int(190 * s), int(300 * s))
        alt = r.randint(int(110 * s), int(150 * s))
        wrap(lambda xx, a=alt, l=larg, sd=r.randint(0, 9999): casinha(xx, y_base, l, a, s, sd), x)
        x += larg + 16 * s
        vao = r.randint(int(100 * s), int(170 * s))
        if jardins:
            wrap(lambda xx, j=vao, sd=r.randint(0, 9999): roseira(xx + j * 0.3, y_base - 14 * s, j * 0.5, 60 * s, sd), x)
            wrap(lambda xx, j=vao: cerquinha(xx - 6 * s, xx + j, y_base + 2, s), x)
        if arvores and r.random() < 0.75:   # arvore no vao entre uma casa e outra
            wrap(lambda xx, j=vao, sd=r.randint(0, 9999): arvore(xx + j * 0.6, y_base + 4 * s, s, sd), x)
        x += vao + 16 * s


def salva(nome):
    arr = np.array(img).astype(float)
    h = arr.shape[0]
    alpha = arr[..., 3] > 0
    arr[..., :3] += (np.random.default_rng(len(nome)).normal(0, 5, (h, W)) + (noise(h, W, 40, len(nome)) - 0.5) * 18)[..., None]
    arr[~alpha] = 0
    Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8)).save(OUT + nome)


# ------------------------------------------- 5a: calcada, muro com grade e roseiras
A_H = 300
nova(A_H)
img.alpha_composite(calcada, (0, 18))
d.rectangle([0, MURO_Y, W, MURO_Y + MURO_H], fill=(214, 206, 190, 255))
d.rectangle([0, MURO_Y, W, MURO_Y + 10], fill=(236, 230, 218, 255))
d.line([0, MURO_Y + MURO_H, W, MURO_Y + MURO_H], fill=(150, 140, 125, 255), width=5)
for x in range(0, W, 64):
    d.line([x, MURO_Y + 12, x, MURO_Y + MURO_H - 2], fill=(180, 170, 155, 255), width=2)
d.rectangle([0, GRADE_Y, W, GRADE_Y + 6], fill=(40, 42, 40, 255))
for x in range(0, W, 22):
    d.line([x, GRADE_Y, x, MURO_Y], fill=(40, 42, 40, 255), width=4)
    d.polygon([(x - 6, GRADE_Y), (x, GRADE_Y - 12), (x + 6, GRADE_Y)], fill=(40, 42, 40, 255))
for x in range(0, W, 256):
    d.rectangle([x - 16, GRADE_Y - 18, x + 16, MURO_Y + MURO_H], fill=(226, 218, 204, 255), outline=(150, 140, 125, 255), width=3)
    d.rectangle([x - 22, GRADE_Y - 28, x + 22, GRADE_Y - 16], fill=(240, 234, 222, 255), outline=(150, 140, 125, 255), width=3)
for i, x in enumerate(range(90, W, 330)):
    wrap(lambda xx, s_=i: roseira(xx, MURO_Y + 8, 170, 110, 100 + s_), x)
d.rectangle([0, MURO_Y + MURO_H, W, A_H], fill=(104, 150, 82, 255))   # grama atras do muro
salva("5a_frente_muro.png")

# --------------------------------------- 5b: casinhas pequenas (logo depois do muro)
B_Y, B_H = 200, 330           # comeca 200 px abaixo do topo da frente
nova(B_H)
d.rectangle([0, 60, W, B_H], fill=(100, 146, 78, 255))
fileira_casas(B_H - 40, 0.95, 21, 30)
d.rectangle([0, B_H - 40, W, B_H], fill=(100, 146, 78, 255))
salva("5b_frente_casas1.png")

# ------------------------------------------------------- 5c: pista de carro
C_Y, C_H = 500, 230
nova(C_H)
d.rectangle([0, 0, W, 26], fill=(208, 200, 186, 255))                 # passeio de cima
d.rectangle([0, 22, W, 34], fill=(150, 144, 134, 255))                # lancil
d.rectangle([0, 34, W, C_H - 34], fill=(64, 66, 70, 255))             # asfalto
d.rectangle([0, C_H - 34, W, C_H - 22], fill=(150, 144, 134, 255))
d.rectangle([0, C_H - 22, W, C_H], fill=(208, 200, 186, 255))         # passeio de baixo
mid = (34 + C_H - 34) // 2
for x in range(0, W, 128):                                            # faixa tracejada
    d.rectangle([x, mid - 4, x + 70, mid + 4], fill=(240, 236, 220, 255))
for x in range(0, W, 2):                                              # bordas brancas
    pass
d.rectangle([0, 42, W, 46], fill=(225, 222, 210, 255))
d.rectangle([0, C_H - 46, W, C_H - 42], fill=(225, 222, 210, 255))
salva("5c_frente_pista.png")
PISTA_FAIXAS = (C_Y + 34 + 46, C_Y + C_H - 34 - 28)    # y dos pneus em cada faixa (relativo ao topo da frente)

# ------------------------------------------- 5d: casinhas maiores, mais perto
D_Y, D_H = 690, 560
nova(D_H)
d.rectangle([0, 20, W, D_H], fill=(96, 142, 74, 255))
fileira_casas(330, 1.4, 31, -80)
d.rectangle([0, 330, W, D_H], fill=(96, 142, 74, 255))
fileira_casas(D_H - 10, 1.75, 32, 60)
arr = np.array(img).astype(float)
yy = np.arange(D_H)[:, None]
arr[..., :3] *= (1 - np.clip(yy / D_H, 0, 1) * 0.3)[..., None]   # mais perto = um pouco mais escuro
img = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8))
d = ImageDraw.Draw(img)
salva("5d_frente_casas2.png")


# ------------------------------------------------------------------ carrinhos
def carro(nome, cor):
    w, h = 230, 110
    c = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    g = ImageDraw.Draw(c)
    g.ellipse([20, 92, 210, 108], fill=(0, 0, 0, 90))                                   # sombra
    g.rounded_rectangle([10, 46, 220, 92], 16, fill=cor + (255,), outline=INK, width=4)  # corpo
    g.polygon([(56, 48), (78, 12), (160, 12), (188, 48)], fill=cor + (255,), outline=INK)  # cabine
    g.polygon([(70, 46), (86, 18), (118, 18), (118, 46)], fill=(150, 190, 215, 255), outline=INK)
    g.polygon([(124, 46), (124, 18), (156, 18), (176, 46)], fill=(150, 190, 215, 255), outline=INK)
    g.rectangle([204, 56, 220, 66], fill=(255, 236, 150, 255))                          # farol
    g.rectangle([10, 56, 20, 66], fill=(220, 40, 40, 255))
    for wx in (58, 172):
        g.ellipse([wx - 20, 72, wx + 20, 112], fill=INK)
        g.ellipse([wx - 10, 82, wx + 10, 102], fill=(170, 170, 175, 255))
    g.line([30, 58, 200, 58], fill=tuple(min(255, k + 50) for k in cor) + (255,), width=4)  # brilho
    c.save(OUT + nome)


carro("car_vermelho.png", (200, 40, 40))
carro("car_amarelo.png", (236, 190, 40))
carro("car_azul.png", (50, 100, 190))
open(OUT + "../../scripts/frente_dados.gd", "w").write(
    "# Gerado por gerar_frente.py: onde ficam as camadas da frente e as faixas da pista\n"
    "extends RefCounted\n\n"
    f"const CAMADAS := [[\"5a_frente_muro.png\", 0, 1.1], [\"5b_frente_casas1.png\", {B_Y}, 1.2], "
    f"[\"5c_frente_pista.png\", {C_Y}, 1.3], [\"5d_frente_casas2.png\", {D_Y}, 1.45]]\n"
    f"const PISTA_FAIXAS := [{PISTA_FAIXAS[0]}, {PISTA_FAIXAS[1]}]\n")

# previa (sem parallax)
prev = Image.new("RGBA", (W, 1080 + 1300))
sky = Image.open(OUT + "1_ceu.png").crop((0, 968, W, 2048)); prev.alpha_composite(sky, (0, 0))
for f in ("2b_predios_longe.png", "2c_predios_meio.png", "3_predios.png", "4_chao.png"):
    prev.alpha_composite(Image.open(OUT + f), (0, 0))
prev.alpha_composite(Image.open(OUT + "4b_chao_extra.png"), (0, 1080))
for f, y in (("5a_frente_muro.png", 0), ("5b_frente_casas1.png", B_Y), ("5c_frente_pista.png", C_Y), ("5d_frente_casas2.png", D_Y)):
    prev.alpha_composite(Image.open(OUT + f), (0, 1075 + y))
prev.alpha_composite(Image.open(OUT + "car_vermelho.png"), (300, 1075 + PISTA_FAIXAS[0] - 105))
prev.alpha_composite(Image.open(OUT + "car_azul.png").transpose(Image.FLIP_LEFT_RIGHT), (700, 1075 + PISTA_FAIXAS[1] - 105))
prev.crop((0, 300, 1100, 2380)).convert("RGB").resize((440, 832)).save("/home/claude/frente_prev.jpg")
print("ok", PISTA_FAIXAS)

# imagens comprimidas precisam de largura/altura multiplas de 4 (senao somem no navegador)
exec(open("/home/claude/briga/ajustar_multiplo4.py").read())
