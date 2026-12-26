"""Chuva (imagens prontas): duas texturas de pingos que repetem sem emenda (longe e perto),
o respingo no chao (4 quadros) e tres pocas. Mais os botoes de escolher a fase do menu."""
import math, random
import cairocffi as cairo

OUT = "/home/claude/briga/assets/sprites/"
T = 512
ANG = 0.28            # inclinacao da chuva (vento)


def pingos(nome, n, comp, larg, alpha, seed):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, T, T)
    cr = cairo.Context(s)
    cr.set_line_cap(cairo.LINE_CAP_ROUND)
    r = random.Random(seed)
    for _ in range(n):
        x, y = r.uniform(0, T), r.uniform(0, T)
        L = comp * r.uniform(0.7, 1.2)
        a = alpha * r.uniform(0.6, 1.0)
        for dx in (-T, 0, T):           # repete do outro lado das bordas
            for dy in (-T, 0, T):
                g = cairo.LinearGradient(x + dx, y + dy, x + dx - L * ANG, y + dy - L)
                g.add_color_stop_rgba(0, 0.85, 0.9, 1.0, a)
                g.add_color_stop_rgba(1, 0.85, 0.9, 1.0, 0)
                cr.set_source(g)
                cr.set_line_width(larg)
                cr.move_to(x + dx, y + dy)
                cr.line_to(x + dx - L * ANG, y + dy - L)
                cr.stroke()
    s.write_to_png(OUT + nome)


pingos("chuva_longe.png", 260, 34, 1.6, 0.45, 1)
pingos("chuva_perto.png", 90, 80, 3.0, 0.7, 2)


# respingo: gotinhas pulando e um anel abrindo
fw, fh = 80, 50
s = cairo.ImageSurface(cairo.FORMAT_ARGB32, fw * 4, fh)
cr = cairo.Context(s)
for i in range(4):
    cx, cy = i * fw + fw / 2, fh - 10
    k = i / 3
    cr.save(); cr.translate(cx, cy); cr.scale(1, 0.32)
    cr.arc(0, 0, 8 + 26 * k, 0, 2 * math.pi); cr.restore()
    cr.set_source_rgba(0.85, 0.9, 1.0, 0.8 * (1 - k)); cr.set_line_width(2.5); cr.stroke()
    for j in range(5):
        a = math.pi + j * math.pi / 4
        d = 6 + 18 * k
        x = cx + math.cos(a) * d
        y = cy + math.sin(a) * d * 1.1 - 14 * math.sin(math.pi * min(1, k * 1.3))
        cr.arc(x, y, 2.2 * (1 - k * 0.6), 0, 2 * math.pi)
        cr.set_source_rgba(0.9, 0.95, 1.0, 0.9 * (1 - k)); cr.fill()
s.write_to_png(OUT + "respingo.png")

# pocas d'agua (aparecem no chao quando chove)
for i, (w, h) in enumerate(((220, 50), (160, 40), (300, 64))):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h)
    cr = cairo.Context(s)
    r = random.Random(i)
    cr.save(); cr.translate(w / 2, h / 2); cr.scale(w / 2 - 4, h / 2 - 4)
    cr.move_to(1, 0)
    for k in range(1, 25):
        a = k * 2 * math.pi / 24
        rr = r.uniform(0.82, 1.0)
        cr.line_to(math.cos(a) * rr, math.sin(a) * rr)
    cr.close_path(); cr.restore()
    g = cairo.LinearGradient(0, 0, 0, h)
    g.add_color_stop_rgba(0, 0.55, 0.62, 0.72, 0.65)
    g.add_color_stop_rgba(1, 0.25, 0.30, 0.38, 0.65)
    cr.set_source(g); cr.fill()
    cr.save(); cr.translate(w * 0.4, h * 0.38); cr.scale(w * 0.22, h * 0.12)
    cr.arc(0, 0, 1, 0, 2 * math.pi); cr.restore()
    cr.set_source_rgba(1, 1, 1, 0.35); cr.fill()
    s.write_to_png(OUT + f"poca{i + 1}.png")


# botoes de fase do menu (o nome vai por cima, em texto)
for nome, cor, borda, lw in (("pill_off.png", (0.12, 0.14, 0.22), (1, 1, 1), 5), ("pill_on.png", (0.9, 0.55, 0.1), (1, 0.9, 0.4), 9)):
    w, h = 400, 130
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h)
    cr = cairo.Context(s)
    r = h / 2 - 8
    cr.new_sub_path()
    cr.arc(w - r - 8, h / 2, r, -math.pi / 2, math.pi / 2)
    cr.arc(r + 8, h / 2, r, math.pi / 2, 3 * math.pi / 2)
    cr.close_path()
    cr.set_source_rgba(cor[0], cor[1], cor[2], 0.85); cr.fill_preserve()
    cr.set_source_rgb(*borda); cr.set_line_width(lw); cr.stroke()
    s.write_to_png(OUT + nome)
print("ok")
