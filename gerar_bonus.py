"""Gera a arte da fase bonus de trotinete (vista diagonal). Tudo pre-renderizado.

Projecao (igual em scripts/bonus.gd):
  u = avanco na pista, v = lado (negativo = lado dos predios, la em cima a esquerda), z = altura
  tela = FWD * u + LAT * v + (0, -z)
"""
import math, random, os
import cairocffi as cairo

FWD = (0.643, -0.536)
LAT = (0.766, 0.45)
L = 512                     # comprimento de cada bloco de rua (u)
V_PREDIO = -300.0           # fachada dos predios
V_GUIA_L = -190.0           # meio-fio do lado dos predios
V_GUIA_P = 190.0            # meio-fio do lado do rio
V_GRADE = 280.0             # grade do cais
V_RIO = 300.0
V_FIM = 1150.0
FUNDO_TELHADO = 170.0

OUT = "assets/bonus/"
os.makedirs(OUT, exist_ok=True)


def P(u, v, z=0.0):
    return (FWD[0] * u + LAT[0] * v, FWD[1] * u + LAT[1] * v - z)


def rgb(h):
    h = h.lstrip("#")
    if len(h) == 3:
        h = "".join(c * 2 for c in h)
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


def mix(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def poly(cr, pts, cor, a=1.0):
    cr.move_to(*pts[0])
    for p in pts[1:]:
        cr.line_to(*p)
    cr.close_path()
    cr.set_source_rgba(*cor, a)
    cr.fill()


def chao(cr, u0, u1, v0, v1, cor, a=1.0, z=0.0):
    poly(cr, [P(u0, v0, z), P(u1, v0, z), P(u1, v1, z), P(u0, v1, z)], cor, a)


def fachada(cr, u0, u1, z0, z1, cor, v=V_PREDIO):
    poly(cr, [P(u0, v, z0), P(u1, v, z0), P(u1, v, z1), P(u0, v, z1)], cor)


def lado(cr, u, v0, v1, z0, z1, cor):
    # face virada para -u (aparece a esquerda/baixo)
    poly(cr, [P(u, v0, z0), P(u, v1, z0), P(u, v1, z1), P(u, v0, z1)], cor)


# ------------------------------------------------------------------ blocos de rua
PALETAS = [
    ["#e9b949", "#d9744a", "#f2ead8", "#5f8fb8", "#c94f4f", "#e7d4a8"],
    ["#f0c24a", "#7aa8c9", "#e8e2d2", "#d98a5a", "#9cc28e", "#c75a4a"],
    ["#e48a62", "#f1e6c8", "#5b86b0", "#e9c45b", "#b9d0c6", "#d35b5b"],
]


def predio(cr, rnd, u0, u1, h, cor, h_viz):
    base = rgb(cor)
    escuro = mix(base, (0, 0, 0), 0.32)
    # lado esquerdo aparece se este predio for mais alto que o vizinho mais perto
    if h > h_viz:
        lado(cr, u0, V_PREDIO, V_PREDIO - FUNDO_TELHADO, h_viz, h, escuro)
    fachada(cr, u0, u1, 0, h, base)
    azulejo = rnd.random() < 0.4
    if azulejo:
        # azulejo: losangos pequenos na fachada (pre-renderizado)
        az = rgb(rnd.choice(["#2f5f9e", "#3a7a6a", "#8a3a3a"]))
        for zz in range(70, int(h) - 30, 22):
            for uu in range(int(u0) + 8, int(u1) - 8, 22):
                o = (zz // 22) % 2 * 11
                x, y = P(uu + o, V_PREDIO, zz)
                cr.move_to(x, y - 4)
                cr.line_to(x + 4, y)
                cr.line_to(x, y + 4)
                cr.line_to(x - 4, y)
                cr.close_path()
                cr.set_source_rgba(*az, 0.55)
                cr.fill()
    # telhado (visto de cima) e beiral
    poly(cr, [P(u0, V_PREDIO, h), P(u1, V_PREDIO, h), P(u1, V_PREDIO - FUNDO_TELHADO, h), P(u0, V_PREDIO - FUNDO_TELHADO, h)],
         rgb("#b5523b"))
    for k in range(1, 6):
        t = V_PREDIO - FUNDO_TELHADO * k / 6
        a, b = P(u0, t, h), P(u1, t, h)
        cr.move_to(*a); cr.line_to(*b)
        cr.set_source_rgba(*rgb("#8e3b2a"), 0.7); cr.set_line_width(2); cr.stroke()
    fachada(cr, u0, u1, h - 10, h, mix(base, (1, 1, 1), 0.35))
    # janelas por andar
    w = u1 - u0
    n = max(2, int(w // 62))
    passo = w / n
    for zz in range(95, int(h) - 55, 82):
        for i in range(n):
            cu = u0 + passo * (i + 0.5)
            a, b = cu - 15, cu + 15
            fachada(cr, a - 4, b + 4, zz - 4, zz + 50, rgb("#f4f1e8"))
            fachada(cr, a, b, zz, zz + 46, rgb("#3b4a5a"))
            fachada(cr, a + 2, a + 12, zz + 2, zz + 44, rgb("#2f6b4a"))
            fachada(cr, b - 12, b - 2, zz + 2, zz + 44, rgb("#2f6b4a"))
            if rnd.random() < 0.5:   # varanda de ferro
                for k in range(7):
                    uu = a - 6 + k * (b - a + 12) / 6
                    x0, y0 = P(uu, V_PREDIO + 14, zz - 6)
                    x1, y1 = P(uu, V_PREDIO + 14, zz + 14)
                    cr.move_to(x0, y0); cr.line_to(x1, y1)
                cr.set_source_rgb(*rgb("#222")); cr.set_line_width(1.6); cr.stroke()
                poly(cr, [P(a - 6, V_PREDIO, zz - 6), P(b + 6, V_PREDIO, zz - 6), P(b + 6, V_PREDIO + 14, zz - 6), P(a - 6, V_PREDIO + 14, zz - 6)], rgb("#555"))
                x0, y0 = P(a - 6, V_PREDIO + 14, zz + 14); x1, y1 = P(b + 6, V_PREDIO + 14, zz + 14)
                cr.move_to(x0, y0); cr.line_to(x1, y1); cr.set_line_width(2.4); cr.stroke()
    # terreo: portas e loja
    for i in range(n):
        cu = u0 + passo * (i + 0.5)
        if (i + int(u0)) % 3 == 0:
            fachada(cr, cu - 22, cu + 22, 0, 62, rgb("#5a3a2a"))
            fachada(cr, cu - 18, cu + 18, 4, 58, rgb("#6b4a35"))
        else:
            fachada(cr, cu - 26, cu + 26, 8, 58, rgb("#2c3a48"))
            fachada(cr, cu - 24, cu + 24, 10, 34, rgb("#7fa3bf"))
    # toldo listrado de algumas lojas
    if rnd.random() < 0.5:
        c1 = rgb(rnd.choice(["#c0392b", "#2e7d5b", "#2a5d9a"]))
        k = 10
        for i in range(k):
            a = u0 + 8 + (w - 16) * i / k
            b = u0 + 8 + (w - 16) * (i + 1) / k
            poly(cr, [P(a, V_PREDIO, 74), P(b, V_PREDIO, 74), P(b, V_PREDIO + 38, 58), P(a, V_PREDIO + 38, 58)],
                 c1 if i % 2 == 0 else rgb("#f3efe4"))


def calcada(cr, rnd, u0, u1, v0, v1, ondas=True):
    chao(cr, u0, u1, v0, v1, rgb("#e7e3da"))
    for _ in range(int((u1 - u0) * (v1 - v0) / 260)):
        u = rnd.uniform(u0, u1); v = rnd.uniform(v0, v1)
        x, y = P(u, v)
        cr.rectangle(x, y, 2, 2)
        cr.set_source_rgba(0.55, 0.53, 0.5, 0.35); cr.fill()
    if ondas:
        # ondas pretas da calcada portuguesa (periodo divide o bloco: emenda sem costura)
        meio = (v0 + v1) / 2
        amp = (v1 - v0) * 0.22
        for faixa in (-1, 1):
            pts_a = []
            pts_b = []
            for i in range(0, 65):
                u = u0 + (u1 - u0) * i / 64
                vv = meio + faixa * 6 + amp * math.sin(u / L * 2 * math.pi * 2)
                pts_a.append(P(u, vv - 5)); pts_b.append(P(u, vv + 5))
            poly(cr, pts_a + pts_b[::-1], rgb("#2b2b2b"), 0.85)


def bloco(nome, seed):
    rnd = random.Random(seed)
    # caixa da imagem
    pts = [P(u, v, z) for u in (-4, L + 4) for v in (V_PREDIO - FUNDO_TELHADO, V_FIM) for z in (-46, 560)]
    xs = [p[0] for p in pts]; ys = [p[1] for p in pts]
    x0, y0 = math.floor(min(xs)) - 4, math.floor(min(ys)) - 4
    W, H = math.ceil(max(xs) - x0) + 4, math.ceil(max(ys) - y0) + 4
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, W, H)
    cr = cairo.Context(surf)
    cr.translate(-x0, -y0)
    E = 2.0  # sobra para nao aparecer emenda entre blocos
    # rio
    chao(cr, -E, L + E, V_GRADE, V_FIM, rgb("#3f7f9e"), z=-46)
    for _ in range(60):
        u = rnd.uniform(0, L - 60); v = rnd.uniform(V_RIO + 40, V_FIM - 20)
        a, b = P(u, v, -46), P(u + rnd.uniform(30, 70), v, -46)
        cr.move_to(*a); cr.line_to(*b)
        cr.set_source_rgba(0.85, 0.95, 1.0, rnd.uniform(0.25, 0.55)); cr.set_line_width(2.5); cr.stroke()
    # muro do cais (face virada para o rio)
    poly(cr, [P(-E, V_GRADE + 6, 0), P(L + E, V_GRADE + 6, 0), P(L + E, V_RIO, -46), P(-E, V_RIO, -46)], rgb("#9c9284"))
    for k in range(0, L, 64):
        a, b = P(k, V_GRADE + 6, 0), P(k, V_RIO, -46)
        cr.move_to(*a); cr.line_to(*b); cr.set_source_rgba(0.4, 0.37, 0.33, 0.6); cr.set_line_width(1.5); cr.stroke()
    # calcadas
    calcada(cr, rnd, -E, L + E, V_GUIA_P, V_GRADE + 6, ondas=True)
    calcada(cr, rnd, -E, L + E, V_PREDIO, V_GUIA_L, ondas=True)
    # asfalto
    chao(cr, -E, L + E, V_GUIA_L, V_GUIA_P, rgb("#55595f"))
    for _ in range(900):
        u = rnd.uniform(0, L); v = rnd.uniform(V_GUIA_L, V_GUIA_P)
        x, y = P(u, v)
        c = rnd.uniform(0.25, 0.5)
        cr.rectangle(x, y, 2, 2); cr.set_source_rgba(c, c, c, 0.5); cr.fill()
    # meio-fio (um pouco mais claro)
    chao(cr, -E, L + E, V_GUIA_L, V_GUIA_L + 10, rgb("#b9b4aa"))
    chao(cr, -E, L + E, V_GUIA_P - 10, V_GUIA_P, rgb("#b9b4aa"))
    # trilhos do eletrico na faixa de perto
    for vv in (104, 148):
        chao(cr, -E, L + E, vv - 3, vv + 3, rgb("#3a3c40"))
        chao(cr, -E, L + E, vv - 1, vv + 1, rgb("#a9adb3"))
    # faixas tracejadas (periodo 128: emenda certinha)
    for vv in (-63, 63):
        for k in range(0, L, 128):
            chao(cr, k + 10, k + 80, vv - 4, vv + 4, rgb("#f1efe6"))
    # grade do cais (ferro verde escuro)
    for k in range(0, L, 64):
        a, b = P(k + 20, V_GRADE, 0), P(k + 20, V_GRADE, 46)
        cr.move_to(*a); cr.line_to(*b)
        cr.set_source_rgb(*rgb("#1f3a2c")); cr.set_line_width(4); cr.stroke()
    for zz in (44, 26):
        a, b = P(-E, V_GRADE, zz), P(L + E, V_GRADE, zz)
        cr.move_to(*a); cr.line_to(*b)
        cr.set_source_rgb(*rgb("#1f3a2c")); cr.set_line_width(3 if zz == 44 else 2); cr.stroke()
    # predios: do mais longe (u grande) para o mais perto, para os lados taparem certo
    pal = PALETAS[seed % len(PALETAS)]
    larguras = []
    resto = L
    while resto > 0:
        w = min(resto, rnd.choice([128, 128, 192, 256]))
        if resto - w < 96 and resto - w > 0:
            w = resto
        larguras.append(w)
        resto -= w
    alturas = [rnd.choice([330, 380, 420, 470, 520]) for _ in larguras]
    us = [sum(larguras[:i]) for i in range(len(larguras))]
    for i in reversed(range(len(larguras))):
        viz = alturas[i - 1] if i > 0 else 0
        predio(cr, rnd, us[i], us[i] + larguras[i], alturas[i], rnd.choice(pal), viz)
    surf.write_to_png(OUT + nome)
    return (-x0, -y0)


ORIGEM = None
for i, n in enumerate(["rua_a.png", "rua_b.png", "rua_c.png"]):
    ORIGEM = bloco(n, i)


# ------------------------------------------------------------------ objetos
ANCORAS = {}


def objeto(nome, W, H, ax, ay, desenha):
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, W, H)
    cr = cairo.Context(surf)
    cr.translate(ax, ay)
    desenha(cr)
    surf.write_to_png(OUT + nome)
    ANCORAS[nome] = (ax, ay)


def sombra(cr):
    # circulo de raio 60 no chao, borda macia
    m = cairo.Matrix(FWD[0], FWD[1], LAT[0], LAT[1], 0, 0)
    cr.save()
    cr.transform(m)
    g = cairo.RadialGradient(0, 0, 0, 0, 0, 60)
    g.add_color_stop_rgba(0, 0, 0, 0, 1.0)
    g.add_color_stop_rgba(0.6, 0, 0, 0, 0.85)
    g.add_color_stop_rgba(1, 0, 0, 0, 0)
    cr.set_source(g)
    cr.arc(0, 0, 60, 0, 2 * math.pi)
    cr.fill()
    cr.restore()


objeto("sombra.png", 160, 100, 80, 50, sombra)


def cone(cr):
    cr.move_to(-16, -4); cr.line_to(16, -4); cr.line_to(4, -52); cr.line_to(-4, -52); cr.close_path()
    cr.set_source_rgb(*rgb("#f07a1a")); cr.fill()
    for y0, y1 in ((-38, -30), (-22, -14)):
        k0 = (52 + y0) / 48; k1 = (52 + y1) / 48
        cr.move_to(-4 - 12 * k0, y0); cr.line_to(4 + 12 * k0, y0); cr.line_to(4 + 12 * k1, y1); cr.line_to(-4 - 12 * k1, y1); cr.close_path()
        cr.set_source_rgb(0.97, 0.97, 0.95); cr.fill()
    poly(cr, [P(-22, -22), P(22, -22), P(22, 22), P(-22, 22)], rgb("#d4601a"))
    cr.move_to(-16, -4); cr.line_to(-4, -52); cr.set_source_rgba(1, 1, 1, 0.3); cr.set_line_width(2); cr.stroke()


objeto("cone.png", 70, 80, 35, 50, cone)


def barreira(meia):
    def d(cr):
        # barreira de obra atravessada na pista (ao longo de v)
        poly(cr, [P(-8, -meia), P(8, -meia), P(16, meia + 10), P(0, meia + 10)], (0, 0, 0), 0.3)
        for vv in (-meia + 8, meia - 8):
            for uu in (-8, 8):
                a, b = P(uu, vv), P(0, vv, 58)
                cr.move_to(*a); cr.line_to(*b)
            cr.set_source_rgb(*rgb("#3a3a3a")); cr.set_line_width(4); cr.stroke()
        # tabua listrada
        n = int(meia * 2 / 24)
        for i in range(n):
            v0 = -meia + i * meia * 2 / n
            v1 = -meia + (i + 1) * meia * 2 / n
            poly(cr, [P(0, v0, 34), P(0, v1, 34), P(0, v1, 58), P(0, v0, 58)], rgb("#d62f2f") if i % 2 == 0 else rgb("#f6f3ea"))
        poly(cr, [P(0, -meia, 58), P(0, meia, 58), P(-6, meia, 60), P(-6, -meia, 60)], rgb("#9a2222"))
        # luz amarela
        x, y = P(0, -meia + 8, 66)
        cr.arc(x, y, 5, 0, 7); cr.set_source_rgb(1, 0.82, 0.2); cr.fill()
    return d


objeto("barreira.png", 140, 120, 60, 80, barreira(62))


CARRO_K = 1.6     # carros maiores (do tamanho certo perto do piloto)


def carro(corpo):
    def d(cr):
        cr.scale(CARRO_K, CARRO_K)    # a projecao e linear: escalar o desenho = carro maior no mundo
        c = rgb(corpo)
        esc = mix(c, (0, 0, 0), 0.3)
        cl = mix(c, (1, 1, 1), 0.2)
        CU, CV, CH = 105, 44, 46
        # sombra no chao (luz vindo de cima, um pouco do lado dos predios)
        poly(cr, [P(-CU - 6, -CV + 6), P(CU + 6, -CV + 6), P(CU + 18, CV + 22), P(-CU + 6, CV + 22)], (0, 0, 0), 0.35)
        # rodas (lado de perto)
        for uu in (-68, 68):
            x, y = P(uu, CV, 14)
            cr.save(); cr.translate(x, y); cr.scale(1, 1.0); cr.arc(0, 0, 15, 0, 7); cr.restore()
            cr.set_source_rgb(0.1, 0.1, 0.1); cr.fill()
        lado(cr, -CU, -CV, CV, 12, CH, esc)                       # traseira
        poly(cr, [P(-CU, CV, 12), P(CU, CV, 12), P(CU, CV, CH), P(-CU, CV, CH)], c)   # lado
        poly(cr, [P(-CU, -CV, CH), P(CU, -CV, CH), P(CU, CV, CH), P(-CU, CV, CH)], cl)  # capo/teto baixo
        # cabine
        A, B, T = -50, 40, 84
        lado(cr, A, -CV + 6, CV - 6, CH, T, mix(rgb("#26394a"), esc, 0.3))
        poly(cr, [P(A, CV - 6, CH), P(B, CV - 6, CH), P(B, CV - 6, T), P(A, CV - 6, T)], rgb("#2d4458"))
        poly(cr, [P(A, -CV + 6, T), P(B, -CV + 6, T), P(B, CV - 6, T), P(A, CV - 6, T)], cl)
        poly(cr, [P(A + 6, CV - 5, CH + 4), P(B - 6, CV - 5, CH + 4), P(B - 6, CV - 5, T - 6), P(A + 6, CV - 5, T - 6)], rgb("#86b3d1"))
        # lanternas
        for vv in (-CV + 10, CV - 10):
            poly(cr, [P(-CU, vv - 7, 30), P(-CU, vv + 7, 30), P(-CU, vv + 7, 38), P(-CU, vv - 7, 38)], rgb("#e23b3b"))
    return d


objeto("carro1.png", 390, 320, 178, 240, carro("#c8432b"))
objeto("carro2.png", 390, 320, 178, 240, carro("#2f6db5"))


def poca(cr):
    m = cairo.Matrix(FWD[0], FWD[1], LAT[0], LAT[1], 0, 0)
    cr.save(); cr.transform(m)
    cr.save(); cr.scale(1.3, 0.9); cr.arc(0, 0, 48, 0, 7); cr.restore()
    cr.set_source_rgba(*rgb("#4f6f86"), 0.92); cr.fill()
    cr.save(); cr.scale(1.3, 0.9); cr.arc(-6, -6, 30, 0, 7); cr.restore()
    cr.set_source_rgba(0.75, 0.88, 0.97, 0.45); cr.fill()
    cr.restore()


objeto("poca.png", 170, 110, 85, 55, poca)


def rampa(cr):
    CU, CV, H = 70, 52, 48
    poly(cr, [P(-CU, CV), P(CU, CV), P(CU, CV + 30)], (0, 0, 0), 0.35)
    poly(cr, [P(-CU, CV, 0), P(CU, CV, 0), P(CU, CV, H)], rgb("#8a6a2a"))      # lado
    lado(cr, CU, -CV, CV, 0, 0, rgb("#000"))
    poly(cr, [P(-CU, -CV, 0), P(CU, -CV, H), P(CU, CV, H), P(-CU, CV, 0)], rgb("#f2c230"))  # rampa
    for k in range(4):   # setas pretas
        u0 = -CU + 20 + k * 30
        poly(cr, [P(u0, -CV + 8, (u0 + CU) / (2 * CU) * H), P(u0 + 14, 0, (u0 + 14 + CU) / (2 * CU) * H),
                  P(u0, CV - 8, (u0 + CU) / (2 * CU) * H), P(u0 + 8, 0, (u0 + 8 + CU) / (2 * CU) * H)], rgb("#222"))


objeto("rampa.png", 200, 160, 90, 90, rampa)


def faixa_chegada(cr):
    n = 16
    for i in range(n):
        for j in range(2):
            v0 = V_GUIA_L + (V_GUIA_P - V_GUIA_L) * i / n
            v1 = V_GUIA_L + (V_GUIA_P - V_GUIA_L) * (i + 1) / n
            c = (0.08, 0.08, 0.08) if (i + j) % 2 == 0 else (0.97, 0.97, 0.97)
            poly(cr, [P(-24 + 24 * j, v0), P(24 * j, v0), P(24 * j, v1), P(-24 + 24 * j, v1)], c)


objeto("chegada.png", 340, 230, 160, 100, faixa_chegada)


# moeda girando (6 quadros)
def moedas():
    S = 64
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, S * 6, S)
    cr = cairo.Context(surf)
    for i in range(6):
        k = abs(math.cos(i / 6 * math.pi))
        k = max(k, 0.18)
        cx, cy = S * i + S / 2, S / 2
        cr.save(); cr.translate(cx, cy); cr.scale(k, 1)
        cr.arc(0, 0, 26, 0, 7); cr.set_source_rgb(*rgb("#b8860b")); cr.fill()
        cr.arc(0, 0, 22, 0, 7); cr.set_source_rgb(*rgb("#f7c531")); cr.fill()
        cr.arc(0, 0, 14, 0, 7); cr.set_source_rgb(*rgb("#e5ad1c")); cr.fill()
        cr.restore()
        cr.save(); cr.translate(cx - 8 * k, cy - 10)
        cr.arc(0, 0, 5 * k + 1, 0, 7); cr.set_source_rgba(1, 1, 0.9, 0.8); cr.fill(); cr.restore()
    surf.write_to_png(OUT + "moeda.png")


moedas()


# trotinete: base (tabua e rodas) e haste (guidao) separados
def trot_base(cr):
    for x in (-66, 66):
        cr.arc(x, 16, 15, 0, 7); cr.set_source_rgb(0.08, 0.08, 0.08); cr.fill()
        cr.arc(x, 16, 7, 0, 7); cr.set_source_rgb(0.75, 0.75, 0.78); cr.fill()
    cr.rectangle(-72, -2, 144, 12); cr.set_source_rgb(*rgb("#2a2d33")); cr.fill()
    cr.rectangle(-72, -4, 144, 4); cr.set_source_rgb(*rgb("#f2c12e")); cr.fill()
    cr.move_to(-66, 16); cr.line_to(-60, 2); cr.set_source_rgb(*rgb("#2a2d33")); cr.set_line_width(6); cr.stroke()
    cr.move_to(66, 16); cr.line_to(76, -6); cr.set_line_width(7); cr.stroke()
    cr.move_to(-84, 4); cr.line_to(-72, 4); cr.set_source_rgb(0.9, 0.2, 0.2); cr.set_line_width(4); cr.stroke()


objeto("trot_base.png", 180, 50, 90, 4, trot_base)


def trot_haste(cr):
    # haste de 200 px para cima (o jogo estica ate a mao)
    cr.rectangle(-5, -200, 10, 200); cr.set_source_rgb(*rgb("#f2c12e")); cr.fill()
    cr.rectangle(-5, -200, 3, 200); cr.set_source_rgba(1, 1, 1, 0.35); cr.fill()
    cr.rectangle(-9, -206, 18, 12); cr.set_source_rgb(0.1, 0.1, 0.1); cr.fill()
    cr.arc(6, -150, 7, 0, 7); cr.set_source_rgb(1, 1, 0.85); cr.fill()


objeto("trot_haste.png", 30, 214, 15, 208, trot_haste)


# ------------------------------------------------------------------ dados para o jogo
with open("scripts/bonus_dados.gd", "w") as f:
    f.write("extends RefCounted\n## gerado por gerar_bonus.py\n\n")
    f.write("const FWD := Vector2(%s, %s)\n" % FWD)
    f.write("const LAT := Vector2(%s, %s)\n" % LAT)
    f.write("const BLOCO := %d\n" % L)
    f.write("const ORIGEM_BLOCO := Vector2(%d, %d)\n" % ORIGEM)
    f.write("const ANCORAS := {\n")
    for k, (ax, ay) in ANCORAS.items():
        f.write('\t"%s": Vector2(%d, %d),\n' % (k, ax, ay))
    f.write("}\n")
print("ok", ORIGEM, ANCORAS)

# imagens comprimidas precisam de largura/altura multiplas de 4 (senao somem no navegador)
exec(open("/home/claude/briga/ajustar_multiplo4.py").read())
