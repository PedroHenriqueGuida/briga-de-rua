"""Cenario do Porto (fase 2): casario colorido da Ribeira, ponte D. Luis I de ferro,
Torre dos Clerigos e Se ao fundo, cais de granito para a briga e, com o celular em pe,
o rio Douro com barcos rabelos no primeiro plano. Tudo imagem pronta, tileavel em 2048.
Reaproveita as funcoes do gerar_rua.py (predios, janelas, portas...) com outra paleta."""
import math, random, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import cairocffi as cairo

OUT = "/home/claude/briga/assets/cenario/porto/"
os.makedirs(OUT, exist_ok=True)

# ---------------------------------------------------- funcoes do gerar_rua (com ajustes)
src = open("/home/claude/briga/gerar_rua.py").read()
src = src.split("ceu(); fundo()")[0]
src = src.replace("ws.append(random.randint(250, 380))", "ws.append(random.randint(*LARG))")
src = src.replace("        azulejo = i in (2, 5)", "        azulejo = (i in (2, 5)) if not AZUL_RANDOM else random.random() < AZUL_RANDOM")
src = src.replace("""                janela(d, wx, fy + 24, 46, 70, pers, varanda)
            fy -= andar_h""", """                janela(d, wx, fy + 24, 46, 70, pers, varanda)
            if ROUPA and random.random() < ROUPA:      # roupa estendida na janela (bem Ribeira)
                ly = fy + 106
                d.line([x + 14, ly, x + bw - 14, ly], fill=(60, 60, 60, 255), width=2)
                cx_ = x + 22
                while cx_ < x + bw - 34:
                    cw, ch_ = random.randint(16, 30), random.randint(20, 34)
                    cor_ = random.choice([(240, 240, 235), (200, 40, 50), (60, 110, 190), (240, 200, 60), (90, 160, 90), (230, 140, 170)])
                    d.rectangle([cx_, ly, cx_ + cw, ly + ch_], fill=cor_ + (255,), outline=(60, 50, 45, 255))
                    cx_ += cw + random.randint(4, 10)
            fy -= andar_h""")
ns = {"LARG": (250, 380), "AZUL_RANDOM": 0, "ROUPA": 0}
exec(src, ns)
ns["OUT"] = OUT
ns["PALETA"] = [(196, 74, 54), (232, 186, 80), (90, 124, 172), (234, 226, 208), (124, 152, 100),
                (214, 140, 150), (176, 64, 52), (226, 206, 150)]
W, H, GROUND = ns["W"], ns["H"], ns["GROUND"]
to_img, soft_noise, celulas = ns["to_img"], ns["soft_noise"], ns["celulas"]
INK = (34, 28, 26, 255)

# ------------------------------------------------------------------- ceu (igual Lisboa)
for f in ("1_ceu.png",):
    Image.open("/home/claude/briga/assets/cenario/" + f).save(OUT + f)


# ------------------------------------------------- colina: casario, Clerigos e Se ao fundo
def colina():
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    xs = np.arange(W)
    perfil = 300 + 50 * np.sin(2 * math.pi * xs / W + 0.5) + 25 * np.sin(6 * math.pi * xs / W)
    r = random.Random(3)
    cores = [(210, 190, 170), (220, 200, 180), (196, 176, 160), (214, 170, 150)]
    x = 0
    while x < W:
        bw = r.randint(24, 50)
        top = int(perfil[min(x, W - 1)]) - r.randint(0, 50)
        d.rectangle([x, top, x + bw, H], fill=r.choice(cores) + (255,))
        d.rectangle([x, top - 6, x + bw, top], fill=(176, 104, 84, 255))
        for wy in range(top + 10, 700, 15):
            for wx in range(x + 5, x + bw - 6, 10):
                if r.random() < 0.7:
                    d.rectangle([wx, wy, wx + 4, wy + 6], fill=(120, 120, 135, 255))
        x += bw

    def clerigos(cx, base):
        # torre alta e fina, com varandas e a lanterna no topo
        d.rectangle([cx - 34, base - 300, cx + 34, base], fill=(222, 214, 198, 255))
        for k, y in enumerate(range(base - 300, base, 60)):
            d.rectangle([cx - 40, y, cx + 40, y + 8], fill=(236, 230, 216, 255))
            d.rectangle([cx - 12, y + 18, cx + 12, y + 44], fill=(110, 110, 125, 255))
        d.rectangle([cx - 26, base - 360, cx + 26, base - 300], fill=(222, 214, 198, 255))
        d.ellipse([cx - 26, base - 392, cx + 26, base - 340], fill=(222, 214, 198, 255))
        d.rectangle([cx - 8, base - 420, cx + 8, base - 386], fill=(222, 214, 198, 255))
        d.ellipse([cx - 9, base - 432, cx + 9, base - 414], fill=(222, 214, 198, 255))

    def se(cx, base):
        # duas torres quadradas com ameias
        for dx in (-70, 70):
            d.rectangle([cx + dx - 32, base - 220, cx + dx + 32, base], fill=(214, 206, 190, 255))
            for k in range(4):
                d.rectangle([cx + dx - 32 + k * 18, base - 234, cx + dx - 22 + k * 18, base - 220], fill=(214, 206, 190, 255))
        d.rectangle([cx - 40, base - 160, cx + 40, base], fill=(206, 198, 182, 255))
        d.ellipse([cx - 18, base - 140, cx + 18, base - 104], fill=(120, 110, 115, 255))

    clerigos(560, int(perfil[560]) + 10)
    se(1460, int(perfil[1460]) + 20)
    arr = np.array(img).astype(float)
    haze = np.array([190, 200, 214])
    arr[..., :3] = arr[..., :3] * 0.45 + haze * 0.55
    to_img(arr).filter(ImageFilter.GaussianBlur(0.8)).save(OUT + "2_colina_fundo.png")


# ------------------------------------------------------------------ ponte D. Luis I
def ponte():
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, W, H)
    cr = cairo.Context(s)
    ferro = (0.30, 0.31, 0.34)
    x0, x1 = 260, 1790
    pe_y, topo_y = 640, 200
    deck_y = 190                       # tabuleiro de cima (metro passa la)
    baixo_y = 520                      # tabuleiro de baixo (carros)

    def arco(off, lw):
        cr.move_to(x0, pe_y + off)
        cr.curve_to(x0 + 300, topo_y - 120 + off, x1 - 300, topo_y - 120 + off, x1, pe_y + off)
        cr.set_source_rgb(*ferro); cr.set_line_width(lw); cr.stroke()

    def arco_y(x, off=0):
        # y do arco no x (aproximacao da curva)
        t = (x - x0) / (x1 - x0)
        return (pe_y + off) * (1 - t) ** 3 + 3 * (topo_y - 120 + off) * t * (1 - t) ** 2 * 1 + 3 * (topo_y - 120 + off) * t * t * (1 - t) + (pe_y + off) * t ** 3

    arco(0, 14)
    arco(46, 10)
    # trelica do arco (linhas em ziguezague entre os dois arcos)
    cr.set_line_width(4)
    for k in range(40):
        xa = x0 + (x1 - x0) * k / 40
        xb = x0 + (x1 - x0) * (k + 1) / 40
        cr.move_to(xa, arco_y(xa)); cr.line_to(xb, arco_y(xb, 46)); cr.stroke()
        cr.move_to(xa, arco_y(xa, 46)); cr.line_to(xb, arco_y(xb)); cr.stroke()
    # tabuleiro de cima, de margem a margem, com pilares nas pontas
    cr.rectangle(0, deck_y, W, 22); cr.fill()
    for xp in range(0, W, 26):
        cr.move_to(xp, deck_y); cr.line_to(xp + 13, deck_y + 22); cr.line_to(xp + 26, deck_y)
        cr.set_source_rgb(0.42, 0.43, 0.46); cr.set_line_width(2); cr.stroke()
    cr.set_source_rgb(*ferro)
    for xp in (x0 - 40, x1 + 40):
        cr.rectangle(xp - 40, deck_y, 80, H - deck_y); cr.fill()
    # pilares verticais entre o tabuleiro e o arco
    for k in range(1, 16):
        xp = x0 + (x1 - x0) * k / 16
        cr.rectangle(xp - 6, deck_y + 20, 12, arco_y(xp) - deck_y - 20); cr.fill()
    # tabuleiro de baixo pendurado no arco
    cr.rectangle(x0, baixo_y, x1 - x0, 18); cr.fill()
    for k in range(2, 15):
        xp = x0 + (x1 - x0) * k / 16
        ya = arco_y(xp, 46)
        if ya < baixo_y:
            cr.rectangle(xp - 3, ya, 6, baixo_y - ya); cr.fill()
    s.write_to_png(OUT + "2b_ponte.png")
    im = Image.open(OUT + "2b_ponte.png")
    arr = np.array(im).astype(float)
    haze = np.array([170, 180, 196])
    a = arr[..., 3:] / 255.0
    arr[..., :3] = arr[..., :3] * 0.7 + haze * 0.3 * a
    to_img(arr).save(OUT + "2b_ponte.png")


# --------------------------------------------------- chao do cais: lajes de granito
def chao_porto():
    arr = np.zeros((H, W, 4))
    y0, y1 = GROUND, 772
    hh = y1 - y0
    cid, edge, _ = celulas(hh, W, 30, 52, 31)          # passeio de lajes grandes
    h_ = (cid * 2654435761 % 1000) / 1000.0
    cor = np.array([178, 174, 168]) + ((h_ - 0.5) * 22)[..., None]
    cor = cor * (0.6 + 0.4 * np.clip(edge / 2.5, 0, 1))[..., None]
    arr[y0:y1, :, :3] = cor
    arr[y1:y1 + 16, :, :3] = np.array([190, 186, 178])
    arr[y1 + 12:y1 + 22, :, :3] = np.array([110, 106, 100])
    r0 = y1 + 22
    rh = H - r0
    heights = [22 + i * 2.2 for i in range(60)]
    cid2, edge2, _ = celulas(rh, W, 22, 34, 41, heights)  # cais de granito
    h2 = (cid2 * 2246822519 % 1000) / 1000.0
    cor2 = np.array([132, 130, 128]) + ((h2 - 0.5) * 34)[..., None]
    cor2 = cor2 + (soft_noise(rh, W, 4, 51)[..., None] - 0.5) * 16
    vol = np.clip(edge2 / 5, 0, 1)
    cor2 = cor2 * (0.42 + 0.58 * np.clip(edge2 / 2.5, 0, 1))[..., None] * (0.86 + 0.22 * vol)[..., None]
    arr[r0:H, :, :3] = cor2
    yy = np.arange(H)[:, None]
    sombra = np.clip(1 - (yy - GROUND) / 60, 0, 1) * 0.35
    sombra[:GROUND] = 0
    arr[..., :3] *= (1 - sombra)[..., None]
    arr[..., :3] *= (1 - np.clip((yy - 900) / 600, 0, 0.18))[..., None]
    arr[GROUND:, :, 3] = 255
    to_img(arr).save(OUT + "4_chao.png")
    # o cais continua para baixo (tela em pe)
    ch = Image.open(OUT + "4_chao.png")
    faixa = ch.crop((0, 1080 - 240, W, 1080))
    ext = Image.new("RGBA", (W, 480))
    ext.alpha_composite(faixa, (0, 0)); ext.alpha_composite(faixa, (0, 240))
    ext.save(OUT + "4b_chao_extra.png")


# ---------------------------------------- primeiro plano (em pe): o rio Douro e os rabelos
def _ruido_horizontal(h, seed, sy, sx):
    from scipy.ndimage import gaussian_filter, zoom
    r = np.random.default_rng(seed)
    n = r.random((max(2, h // sy), max(2, W // sx)))
    n = gaussian_filter(n, 1.0, mode="wrap")
    n = zoom(n, (h / n.shape[0], W / n.shape[1]), order=1, mode="grid-wrap")[:h, :W]
    return (n - n.min()) / (n.max() - n.min() + 1e-6)


def agua(h, cor_top, cor_bot, seed, brilho=0.5):
    """agua do rio: degrade + ondinhas compridas na horizontal (brilhos e sombras)"""
    y = np.linspace(0, 1, h)[:, None]
    base = np.array(cor_top) * (1 - y[..., None]) + np.array(cor_bot) * y[..., None]
    base = np.broadcast_to(base.reshape(h, 1, 3), (h, W, 3)).copy()
    n1 = _ruido_horizontal(h, seed, 5, 64)
    n2 = _ruido_horizontal(h, seed + 1, 3, 24)
    ond = n1 * 0.6 + n2 * 0.4
    faixa = np.abs(np.sin(ond * 14.0))                 # varias "linhas" de onda
    claro = np.clip((faixa - 0.93) * 14, 0, 1) * brilho
    escuro = np.clip((0.12 - faixa) * 6, 0, 1) * 0.5
    base += claro[..., None] * 80
    base -= escuro[..., None] * 18
    a = np.full((h, W, 1), 255)
    return Image.fromarray(np.clip(np.concatenate([base, a], 2), 0, 255).astype(np.uint8))


def frente_porto():
    # 5a: borda do cais (granito) com cabecos de amarracao e cordas, e a agua comecando
    A_H = 300
    img = Image.new("RGBA", (W, A_H), (0, 0, 0, 0))
    img.alpha_composite(agua(A_H - 90, (70, 100, 110), (60, 88, 100), 5, 0.4), (0, 90))
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, W, 70], fill=(150, 146, 140, 255))
    for x in range(0, W, 96):
        d.line([x, 0, x, 70], fill=(118, 114, 108, 255), width=3)
    d.rectangle([0, 62, W, 92], fill=(124, 120, 114, 255))
    d.line([0, 92, W, 92], fill=(70, 66, 62, 255), width=4)
    for x in range(120, W, 340):
        d.rectangle([x - 16, 10, x + 16, 52], fill=(40, 42, 44, 255))
        d.ellipse([x - 22, 0, x + 22, 22], fill=(54, 56, 58, 255), outline=(30, 30, 32, 255), width=3)
        d.arc([x, 30, x + 180, 160], 180, 270, fill=(150, 120, 80, 255), width=5)   # corda
    img.save(OUT + "5a_frente_cais.png")
    # 5b: rio com reflexos (os rabelos navegam aqui)
    agua(420, (64, 94, 106), (52, 80, 94), 7, 0.6).save(OUT + "5b_frente_rio.png")
    # 5c: agua mais perto, mais escura, com ondas maiores
    im = agua(700, (50, 78, 92), (34, 56, 70), 9, 0.8)
    d = ImageDraw.Draw(im)
    r = random.Random(9)
    for _ in range(60):
        x, y = r.uniform(0, W), r.uniform(40, 680)
        lw = r.uniform(60, 180)
        d.arc([x, y, x + lw, y + 24], 200, 340, fill=(140, 170, 180, 255), width=3)
    im.save(OUT + "5c_frente_agua.png")


def rabelo(nome, s, vela_cor):
    """barco rabelo: casco de madeira curvo, vela quadrada e pipas de vinho no convés"""
    # todos na mesma tela, com o fundo do casco no mesmo ponto (ancora 378, 472)
    w, h = int(420 * 1.8), int(300 * 1.8)
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h)
    cr = cairo.Context(surf)
    cr.translate(378 - 210 * s, 472 - 262 * s)
    cr.scale(s, s)
    # reflexo na agua
    cr.save(); cr.translate(210, 262); cr.scale(1, 0.18)
    cr.arc(0, 0, 190, 0, 2 * math.pi); cr.restore()
    cr.set_source_rgba(0.1, 0.15, 0.2, 0.35); cr.fill()
    # casco
    cr.move_to(20, 200); cr.curve_to(60, 262, 360, 262, 404, 196)
    cr.line_to(380, 214); cr.line_to(40, 214); cr.close_path()
    cr.move_to(20, 200); cr.line_to(404, 196); cr.line_to(390, 228)
    cr.curve_to(330, 260, 90, 260, 30, 228); cr.close_path()
    cr.set_source_rgb(0.08, 0.06, 0.05); cr.set_line_width(5); cr.stroke_preserve()
    cr.set_source_rgb(0.36, 0.22, 0.12); cr.fill()
    for k in range(3):
        cr.move_to(40, 210 + k * 12); cr.line_to(384, 208 + k * 12)
        cr.set_source_rgba(0, 0, 0, 0.25); cr.set_line_width(2); cr.stroke()
    # pipas de vinho
    for px in (120, 170, 220, 270):
        cr.save(); cr.translate(px, 180); cr.scale(1, 0.85)
        cr.arc(0, 0, 22, 0, 2 * math.pi); cr.restore()
        cr.set_source_rgb(0.08, 0.06, 0.05); cr.set_line_width(4); cr.stroke_preserve()
        cr.set_source_rgb(0.52, 0.34, 0.18); cr.fill()
        cr.move_to(px - 8, 162); cr.line_to(px - 8, 198); cr.set_source_rgb(0.3, 0.3, 0.32); cr.set_line_width(3); cr.stroke()
    # mastro e vela quadrada
    cr.move_to(200, 200); cr.line_to(200, 20)
    cr.set_source_rgb(0.08, 0.06, 0.05); cr.set_line_width(8); cr.stroke()
    cr.move_to(120, 34); cr.line_to(280, 34); cr.line_to(270, 160); cr.line_to(130, 160); cr.close_path()
    cr.set_source_rgb(0.08, 0.06, 0.05); cr.set_line_width(5); cr.stroke_preserve()
    cr.set_source_rgb(*vela_cor); cr.fill()
    cr.move_to(125, 80); cr.line_to(276, 80); cr.move_to(128, 120); cr.line_to(273, 120)
    cr.set_source_rgba(0.2, 0.15, 0.1, 0.5); cr.set_line_width(5); cr.stroke()
    # leme comprido atras (espadela)
    cr.move_to(380, 150); cr.line_to(430, 250)
    cr.set_source_rgb(0.08, 0.06, 0.05); cr.set_line_width(7); cr.stroke()
    surf.write_to_png(OUT + nome)


colina()
ponte()
ns["predios"]("2c_predios_meio.png", escala=0.62, base=590, becos=(4,), top_rng=(60, 330), seed=72, haze=0.25, beco_chao=False)
ns["LARG"] = (170, 250)
ns["AZUL_RANDOM"] = 0.4
ns["ROUPA"] = 0.3
ns["predios"]("3_predios.png", escala=1.0, base=GROUND, becos=(3, 9), top_rng=(40, 170), seed=71)
chao_porto()
frente_porto()
# maiores que os personagens (antes eram 0.8 a 1.0)
rabelo("barco1.png", 1.5, (0.93, 0.90, 0.82))
rabelo("barco2.png", 1.8, (0.85, 0.30, 0.25))
rabelo("barco3.png", 1.65, (0.95, 0.85, 0.55))

# previa
prev = Image.new("RGBA", (W, 1080 + 1300))
prev.alpha_composite(Image.open(OUT + "1_ceu.png").resize((2048, 2048)).crop((0, 968, W, 2048)), (0, 0))
for f in ("2_colina_fundo.png", "2b_ponte.png", "2c_predios_meio.png", "3_predios.png", "4_chao.png"):
    prev.alpha_composite(Image.open(OUT + f), (0, 0))
prev.alpha_composite(Image.open(OUT + "4b_chao_extra.png"), (0, 1080))
for f, y in (("5a_frente_cais.png", 0), ("5b_frente_rio.png", 260), ("5c_frente_agua.png", 640)):
    prev.alpha_composite(Image.open(OUT + f), (0, 1075 + y))
b = Image.open(OUT + "barco2.png"); prev.alpha_composite(b, (500, 1075 + 470 - b.height))
prev.crop((0, 0, 2048, 2380)).convert("RGB").resize((683, 793)).save("/home/claude/porto_prev.jpg")
print("ok")

# imagens comprimidas precisam de largura/altura multiplas de 4 (senao somem no navegador)
exec(open("/home/claude/briga/ajustar_multiplo4.py").read())
