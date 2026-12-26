"""Ceu: duas camadas de nuvens (longe e perto) e a gaivota batendo asas. Tudo imagem pronta.
As nuvens ficam em faixas transparentes de 2048 de largura (repetem sem emenda);
no jogo cada camada anda sozinha devagar (autoscroll) e tambem tem parallax."""
import math, random
import cairocffi as cairo
from PIL import Image

OUT = "/home/claude/briga/assets/cenario/"
W = 2048


def nuvem(cr, x, y, larg, alt, seed, alpha=1.0, sombra=(0.80, 0.84, 0.90)):
    r = random.Random(seed)
    bolas = []
    n = int(larg / 38) + 4
    for i in range(n):
        t = i / (n - 1)
        bx = x - larg / 2 + t * larg
        # mais alta no meio, achatada embaixo
        h = alt * (0.55 + 0.45 * math.sin(math.pi * t)) * r.uniform(0.8, 1.1)
        br = r.uniform(0.35, 0.55) * h
        bolas.append((bx, y - br * 0.6 - r.uniform(0, h * 0.35), br))
    for bx, by, br in bolas:            # corpo com a parte de baixo mais cinza
        g = cairo.LinearGradient(0, by - br, 0, by + br)
        g.add_color_stop_rgba(0, 1, 1, 1, alpha)
        g.add_color_stop_rgba(0.65, 0.97, 0.97, 0.98, alpha)
        g.add_color_stop_rgba(1, sombra[0], sombra[1], sombra[2], alpha)
        cr.set_source(g)
        cr.arc(bx, by, br, 0, 2 * math.pi)
        cr.fill()
    for bx, by, br in bolas[1:-1:2]:   # brilho do sol por cima
        cr.set_source_rgba(1, 1, 1, 0.55 * alpha)
        cr.arc(bx - br * 0.2, by - br * 0.35, br * 0.45, 0, 2 * math.pi)
        cr.fill()


def camada(nome, h, n, tam, alt_rng, seed, alpha, y_rng):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, W, h)
    cr = cairo.Context(s)
    r = random.Random(seed)
    xs = [W * (i + r.uniform(0.1, 0.9)) / n for i in range(n)]
    for i, x in enumerate(xs):
        larg = r.uniform(*tam)
        alt = r.uniform(*alt_rng)
        y = r.uniform(*y_rng)
        sd = r.randint(0, 99999)
        for dx in (-W, 0, W):           # repete do outro lado da emenda
            nuvem(cr, x + dx, y, larg, alt, sd, alpha)
    s.write_to_png(OUT + nome)


# longe: nuvens menores e mais transparentes; perto: maiores e mais brancas
camada("1b_nuvens_longe.png", 900, 7, (160, 300), (60, 100), 4, 0.75, (180, 860))
camada("1c_nuvens_perto.png", 900, 5, (320, 520), (110, 170), 9, 0.95, (220, 860))


# gaivota: 4 quadros batendo asas (vista de lado)
def gaivota(cr, i, w, h):
    cx, cy = w / 2, h / 2 + 4
    asa = [-0.9, -0.3, 0.35, -0.3][i]           # angulo das asas
    cr.set_line_cap(cairo.LINE_CAP_ROUND)
    cr.set_line_join(cairo.LINE_JOIN_ROUND)
    for lado in (-1, 1):
        ex = cx + lado * 34
        ey = cy + asa * 26
        cr.move_to(cx + lado * 4, cy - 2)
        cr.curve_to(cx + lado * 14, cy - 10 + asa * 10, ex - lado * 8, ey - 6, ex, ey)
        cr.set_source_rgb(0.2, 0.2, 0.22); cr.set_line_width(7); cr.stroke_preserve()
        cr.set_source_rgb(0.92, 0.93, 0.95); cr.set_line_width(4); cr.stroke()
        cr.move_to(ex - lado * 6, ey - 2); cr.line_to(ex, ey)    # ponta preta da asa
        cr.set_source_rgb(0.1, 0.1, 0.12); cr.set_line_width(5); cr.stroke()
    cr.save(); cr.translate(cx, cy); cr.scale(1.0, 0.55)
    cr.arc(0, 0, 9, 0, 2 * math.pi); cr.restore()
    cr.set_source_rgb(0.2, 0.2, 0.22); cr.set_line_width(3); cr.stroke_preserve()
    cr.set_source_rgb(0.97, 0.97, 0.98); cr.fill()
    cr.move_to(cx + 8, cy - 1); cr.line_to(cx + 14, cy + 1); cr.line_to(cx + 8, cy + 2)   # bico
    cr.set_source_rgb(0.95, 0.7, 0.15); cr.fill()


fw, fh = 90, 60
s = cairo.ImageSurface(cairo.FORMAT_ARGB32, fw * 4, fh)
cr = cairo.Context(s)
for i in range(4):
    cr.save(); cr.translate(i * fw, 0); gaivota(cr, i, fw, fh); cr.restore()
s.write_to_png(OUT + "gaivota.png")

# previa do ceu com as nuvens
prev = Image.open(OUT + "1_ceu.png").convert("RGBA")
nl = Image.open(OUT + "1b_nuvens_longe.png"); npp = Image.open(OUT + "1c_nuvens_perto.png")
prev.alpha_composite(nl, (0, 600)); prev.alpha_composite(npp, (0, 700))
g = Image.open(OUT + "gaivota.png")
for k in range(4):
    prev.alpha_composite(g.crop((k * fw, 0, (k + 1) * fw, fh)).resize((180, 120)), (200 + k * 220, 900))
prev.crop((0, 500, W, 1700)).convert("RGB").resize((1024, 600)).save("/home/claude/ceu_prev.jpg")
print("ok")
