"""Itens, power-ups, caixotes, balao de 'hic!' e barrinha de vida dos inimigos (imagens prontas)."""
import math
import cairocffi as cairo

OUT = "/home/claude/briga/assets/sprites/"
INK = (0.08, 0.07, 0.08)


def surf(w, h):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h)
    cr = cairo.Context(s)
    cr.set_line_join(cairo.LINE_JOIN_ROUND); cr.set_line_cap(cairo.LINE_CAP_ROUND)
    return s, cr


def contorno(cr, cor, lw=4):
    cr.set_source_rgb(*INK); cr.set_line_width(lw); cr.stroke_preserve()
    cr.set_source_rgb(*cor); cr.fill()


def elipse(cr, x, y, rx, ry):
    cr.save(); cr.translate(x, y); cr.scale(rx, ry); cr.arc(0, 0, 1, 0, 2 * math.pi); cr.restore()


def brilho(cr, x, y, rx, ry, a=0.45):
    elipse(cr, x, y, rx, ry); cr.set_source_rgba(1, 1, 1, a); cr.fill()


S = 80   # tamanho dos itens


def nata():
    s, cr = surf(S, S)
    elipse(cr, 40, 46, 30, 18); contorno(cr, (0.80, 0.55, 0.22))
    elipse(cr, 40, 42, 24, 13); contorno(cr, (0.98, 0.82, 0.38), 3)
    for x, y, r in ((32, 40, 4), (46, 44, 5), (40, 37, 3), (50, 39, 3)):
        elipse(cr, x, y, r, r * 0.7); cr.set_source_rgba(0.35, 0.18, 0.05, 0.85); cr.fill()
    brilho(cr, 30, 38, 6, 2.5)
    s.write_to_png(OUT + "item_nata.png")


def bifana():
    s, cr = surf(S, S)
    elipse(cr, 40, 50, 33, 13); contorno(cr, (0.86, 0.66, 0.36))
    elipse(cr, 40, 44, 32, 7); contorno(cr, (0.55, 0.28, 0.16), 3)
    elipse(cr, 40, 36, 31, 13); contorno(cr, (0.92, 0.72, 0.42))
    brilho(cr, 30, 31, 10, 3.5)
    s.write_to_png(OUT + "item_bifana.png")


def frango():
    s, cr = surf(S, S)
    elipse(cr, 40, 58, 36, 10); contorno(cr, (0.92, 0.92, 0.9))
    elipse(cr, 40, 44, 26, 18); contorno(cr, (0.72, 0.38, 0.14))
    for sx in (-1, 1):
        cr.move_to(40 + sx * 18, 38); cr.line_to(40 + sx * 30, 24)
        cr.set_source_rgb(*INK); cr.set_line_width(11); cr.stroke()
        cr.move_to(40 + sx * 18, 38); cr.line_to(40 + sx * 30, 24)
        cr.set_source_rgb(0.75, 0.42, 0.16); cr.set_line_width(7); cr.stroke()
        elipse(cr, 40 + sx * 31, 22, 5, 5); contorno(cr, (0.97, 0.95, 0.88), 3)
    brilho(cr, 32, 37, 9, 4)
    s.write_to_png(OUT + "item_frango.png")


def moeda():
    s, cr = surf(S, S)
    elipse(cr, 40, 42, 24, 24); contorno(cr, (0.95, 0.75, 0.15))
    elipse(cr, 40, 42, 16, 16); cr.set_source_rgb(0.85, 0.62, 0.1); cr.set_line_width(3); cr.stroke()
    cr.select_font_face("DejaVu Sans", 0, 1); cr.set_font_size(20)
    cr.move_to(33, 50); cr.show_text("€")
    brilho(cr, 32, 32, 7, 3.5, 0.6)
    s.write_to_png(OUT + "item_moeda.png")


def notas():
    s, cr = surf(S, S)
    for i in range(3):
        cr.save(); cr.translate(40, 48 - i * 6); cr.rotate(-0.12 + i * 0.08)
        cr.rectangle(-30, -14, 60, 28); contorno(cr, (0.45, 0.72, 0.45) if i < 2 else (0.55, 0.82, 0.55), 3)
        elipse(cr, 0, 0, 8, 8); cr.set_source_rgb(0.3, 0.55, 0.3); cr.set_line_width(2.5); cr.stroke()
        cr.restore()
    s.write_to_png(OUT + "item_notas.png")


def luva():
    s, cr = surf(S, S)
    elipse(cr, 42, 36, 24, 22); contorno(cr, (0.88, 0.12, 0.12))
    elipse(cr, 22, 42, 10, 12); contorno(cr, (0.88, 0.12, 0.12))
    cr.rectangle(30, 54, 26, 16); contorno(cr, (0.95, 0.95, 0.95))
    brilho(cr, 36, 27, 10, 5)
    s.write_to_png(OUT + "item_luva.png")


def tenis():
    s, cr = surf(S, S)
    for i, y in enumerate((30, 40, 50)):
        cr.move_to(6, y); cr.line_to(22 - i * 3, y)
        cr.set_source_rgba(0.3, 0.7, 1, 0.9); cr.set_line_width(4); cr.stroke()
    cr.move_to(24, 58); cr.line_to(24, 30); cr.line_to(46, 30); cr.line_to(52, 42)
    cr.curve_to(66, 44, 74, 50, 72, 58); cr.close_path(); contorno(cr, (0.15, 0.45, 0.9))
    cr.rectangle(22, 56, 52, 8); contorno(cr, (0.97, 0.97, 0.97), 3)
    brilho(cr, 36, 38, 9, 3)
    s.write_to_png(OUT + "item_tenis.png")


def estrela():
    s, cr = surf(S, S)
    for k in range(10):
        r = 30 if k % 2 == 0 else 13
        a = -math.pi / 2 + k * math.pi / 5
        (cr.move_to if k == 0 else cr.line_to)(40 + math.cos(a) * r, 42 + math.sin(a) * r)
    cr.close_path(); contorno(cr, (1.0, 0.85, 0.15))
    brilho(cr, 34, 34, 6, 3, 0.6)
    s.write_to_png(OUT + "item_estrela.png")


def halo():
    s, cr = surf(130, 130)
    g = cairo.RadialGradient(65, 65, 10, 65, 65, 62)
    g.add_color_stop_rgba(0, 1, 1, 0.7, 0.75); g.add_color_stop_rgba(0.5, 1, 0.85, 0.3, 0.35); g.add_color_stop_rgba(1, 1, 0.7, 0, 0)
    cr.arc(65, 65, 62, 0, 2 * math.pi); cr.set_source(g); cr.fill()
    s.write_to_png(OUT + "item_halo.png")


def caixote():
    w, h = 120, 110
    s, cr = surf(w, h)
    cr.rectangle(8, 14, 104, 90); contorno(cr, (0.66, 0.46, 0.25), 5)
    for y in (14, 44, 74):
        cr.rectangle(8, y, 104, 30); cr.set_source_rgb(*INK); cr.set_line_width(3); cr.stroke()
        cr.rectangle(12, y + 4, 96, 6); cr.set_source_rgba(1, 1, 1, 0.15); cr.fill()
    cr.move_to(12, 100); cr.line_to(108, 18); cr.set_source_rgb(0.48, 0.32, 0.16); cr.set_line_width(12); cr.stroke()
    cr.move_to(12, 100); cr.line_to(108, 18); cr.set_source_rgb(*INK); cr.set_line_width(2); cr.stroke()
    s.write_to_png(OUT + "caixote.png")


def lixo():
    # contentor do lixo verde, como os de Lisboa
    w, h = 110, 130
    s, cr = surf(w, h)
    cr.move_to(14, 30); cr.line_to(96, 30); cr.line_to(90, 118); cr.line_to(20, 118); cr.close_path()
    contorno(cr, (0.18, 0.48, 0.25), 5)
    cr.rectangle(8, 18, 94, 16); contorno(cr, (0.14, 0.38, 0.2), 4)
    for x in (32, 55, 78):
        cr.move_to(x, 44); cr.line_to(x - 2, 108); cr.set_source_rgba(0, 0, 0, 0.25); cr.set_line_width(5); cr.stroke()
    for x in (26, 84):
        elipse(cr, x, 120, 8, 8); contorno(cr, (0.15, 0.15, 0.15), 3)
    brilho(cr, 30, 60, 5, 22, 0.2)
    s.write_to_png(OUT + "lixo.png")


def hic():
    w, h = 110, 70
    s, cr = surf(w, h)
    elipse(cr, 55, 30, 48, 24); contorno(cr, (1, 1, 1), 4)
    cr.move_to(30, 48); cr.line_to(20, 66); cr.line_to(44, 50); cr.close_path(); contorno(cr, (1, 1, 1), 4)
    elipse(cr, 55, 30, 44, 20); cr.set_source_rgb(1, 1, 1); cr.fill()
    cr.select_font_face("DejaVu Sans", 0, 1); cr.set_font_size(28)
    cr.move_to(24, 40); cr.set_source_rgb(0.15, 0.1, 0.25); cr.show_text("hic!")
    s.write_to_png(OUT + "hic.png")


def grito():
    w, h = 120, 80
    s, cr = surf(w, h)
    pts = []
    for k in range(16):
        r = 46 if k % 2 == 0 else 32
        a = k * math.pi / 8
        pts.append((60 + math.cos(a) * r * 1.15, 38 + math.sin(a) * r * 0.75))
    cr.move_to(*pts[0])
    for q in pts[1:]:
        cr.line_to(*q)
    cr.close_path(); contorno(cr, (1, 0.95, 0.4), 4)
    cr.select_font_face("DejaVu Sans", 0, 1); cr.set_font_size(30)
    cr.move_to(34, 50); cr.set_source_rgb(0.75, 0.05, 0.1); cr.show_text("AI!")
    s.write_to_png(OUT + "grito.png")


def cartao():
    # moldura do cartao de escolha de personagem (normal e escolhido)
    w, h = 640, 720
    for nome, borda, a in (("cartao.png", (1, 1, 1), 0.35), ("cartao_sel.png", (1, 0.82, 0.15), 0.55)):
        s, cr = surf(w, h)
        r = 36
        cr.new_sub_path()
        cr.arc(w - r - 8, r + 8, r, -math.pi / 2, 0); cr.arc(w - r - 8, h - r - 8, r, 0, math.pi / 2)
        cr.arc(r + 8, h - r - 8, r, math.pi / 2, math.pi); cr.arc(r + 8, r + 8, r, math.pi, 3 * math.pi / 2)
        cr.close_path()
        g = cairo.LinearGradient(0, 0, 0, h)
        g.add_color_stop_rgba(0, 0.1, 0.12, 0.2, a + 0.25); g.add_color_stop_rgba(1, 0.05, 0.05, 0.1, a + 0.4)
        cr.set_source(g); cr.fill_preserve()
        cr.set_source_rgb(*borda); cr.set_line_width(10 if "sel" in nome else 5); cr.stroke()
        s.write_to_png(OUT + nome)
    # botao JOGAR
    w, h = 460, 150
    s, cr = surf(w, h)
    r = 60
    cr.new_sub_path()
    cr.arc(w - r - 6, h / 2, r, -math.pi / 2, math.pi / 2); cr.arc(r + 6, h / 2, r, math.pi / 2, 3 * math.pi / 2)
    cr.close_path()
    g = cairo.LinearGradient(0, 0, 0, h)
    g.add_color_stop_rgb(0, 1, 0.8, 0.25); g.add_color_stop_rgb(1, 0.9, 0.45, 0.05)
    cr.set_source(g); cr.fill_preserve()
    cr.set_source_rgb(1, 1, 1); cr.set_line_width(6); cr.stroke()
    cr.select_font_face("DejaVu Sans", 0, 1); cr.set_font_size(64)
    ext = cr.text_extents("JOGAR")
    cr.move_to(w / 2 - ext[2] / 2 - ext[0], h / 2 - ext[3] / 2 - ext[1]); cr.text_path("JOGAR")
    cr.set_source_rgb(0.25, 0.08, 0.02); cr.set_line_width(8); cr.stroke_preserve()
    cr.set_source_rgb(1, 1, 1); cr.fill()
    s.write_to_png(OUT + "btn_jogar.png")


def barrinha():
    s, cr = surf(92, 16)
    cr.rectangle(2, 2, 88, 12); contorno(cr, (0.1, 0.1, 0.12), 3)
    s.write_to_png(OUT + "hp_fundo.png")
    s, cr = surf(84, 8)
    g = cairo.LinearGradient(0, 0, 0, 8)
    g.add_color_stop_rgb(0, 1, 0.45, 0.4); g.add_color_stop_rgb(1, 0.75, 0.08, 0.08)
    cr.rectangle(0, 0, 84, 8); cr.set_source(g); cr.fill()
    s.write_to_png(OUT + "hp_cheio.png")


for f in (cartao, grito, nata, bifana, frango, moeda, notas, luva, tenis, estrela, halo, caixote, lixo, hic, barrinha):
    f()

# folha para conferir
from PIL import Image
names = ["item_nata", "item_bifana", "item_frango", "item_moeda", "item_notas", "item_luva", "item_tenis", "item_estrela", "caixote", "lixo", "hic"]
ims = [Image.open(OUT + n + ".png") for n in names]
sh = Image.new("RGBA", (sum(i.width for i in ims) + 10 * len(ims), 140), (110, 110, 110, 255))
x = 0
for i in ims:
    sh.alpha_composite(i, (x, 5)); x += i.width + 10
sh.convert("RGB").save("/home/claude/itens.jpg")
print("ok")
