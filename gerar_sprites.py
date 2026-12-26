"""Sprites provisorios pre-renderizados para a fase teste (beat 'em up).
Cada animacao vira uma tira PNG horizontal + sprites.json com quadros/fps/loop.
Para usar os seus sprites depois: troque o PNG mantendo o nome (ou edite o json)."""
import json, math, os
import cairocffi as cairo

OUT = "/home/claude/briga/assets/sprites/"
os.makedirs(OUT, exist_ok=True)
FW, FH = 320, 288
FOOT = (160, 278)          # ponto dos pes dentro do quadro (= origem do personagem)

# ------------------------------------------------------------ personagens
PEDRO = dict(pele=(0.93, 0.76, 0.62), cabelo=(0.22, 0.14, 0.09), camisa=(0.16, 0.40, 0.78),
             camisa2=(0.10, 0.27, 0.58), calca=(0.20, 0.25, 0.40), tenis=(0.95, 0.95, 0.95),
             barba=True, careca=False, faixa=None)
CAPANGA = dict(pele=(0.80, 0.58, 0.44), cabelo=None, camisa=(0.75, 0.15, 0.14),
               camisa2=(0.52, 0.09, 0.09), calca=(0.32, 0.32, 0.34), tenis=(0.15, 0.12, 0.10),
               barba=False, careca=True, faixa=(0.1, 0.1, 0.1))

# medidas do esqueleto
HIP_H, TORSO, UARM, LARM, THIGH, SHIN, HEAD_R = 104, 66, 36, 34, 50, 50, 21


def rad(a):
    return math.radians(a)


def seg(p, ang, L):
    """angulo em graus: 0 = para baixo, positivo = para frente (direita)."""
    return (p[0] + math.sin(rad(ang)) * L, p[1] + math.cos(rad(ang)) * L)


def capsule(cr, a, b, w, cor, contorno=True):
    cr.set_line_cap(cairo.LINE_CAP_ROUND)
    if contorno:
        cr.set_source_rgb(0.08, 0.07, 0.08)
        cr.set_line_width(w + 5)
        cr.move_to(*a); cr.line_to(*b); cr.stroke()
    cr.set_source_rgb(*cor)
    cr.set_line_width(w)
    cr.move_to(*a); cr.line_to(*b); cr.stroke()
    # brilho
    cr.set_source_rgba(1, 1, 1, 0.18)
    cr.set_line_width(w * 0.3)
    dx, dy = b[0] - a[0], b[1] - a[1]
    n = math.hypot(dx, dy) or 1
    ox, oy = -dy / n * w * 0.22, dx / n * w * 0.22
    cr.move_to(a[0] - ox, a[1] - oy); cr.line_to(b[0] - ox, b[1] - oy); cr.stroke()


def escurece(c, k=0.72):
    return tuple(v * k for v in c)


def desenha_trotinete(cr, roda, linhas=True):
    INK = (0.08, 0.07, 0.08)
    # tabua
    cr.rectangle(-72, -22, 132, 12)
    cr.set_source_rgb(*INK); cr.set_line_width(5); cr.stroke_preserve()
    cr.set_source_rgb(0.15, 0.15, 0.17); cr.fill()
    cr.rectangle(-68, -20, 124, 3); cr.set_source_rgb(0.2, 0.75, 0.9); cr.fill()
    # haste e guiador
    cr.move_to(52, -16); cr.line_to(64, -150)
    cr.set_source_rgb(*INK); cr.set_line_width(12); cr.stroke()
    cr.move_to(52, -16); cr.line_to(64, -150)
    cr.set_source_rgb(0.75, 0.78, 0.8); cr.set_line_width(7); cr.stroke()
    cr.move_to(50, -150); cr.line_to(80, -152)
    cr.set_source_rgb(*INK); cr.set_line_width(10); cr.stroke()
    # rodas a girar
    for wx in (-60, 54):
        cr.arc(wx, -6, 15, 0, 2 * math.pi); cr.set_source_rgb(*INK); cr.fill()
        cr.arc(wx, -6, 9, 0, 2 * math.pi); cr.set_source_rgb(0.6, 0.6, 0.62); cr.fill()
        a = roda
        cr.move_to(wx + math.cos(a) * 9, -6 + math.sin(a) * 9); cr.line_to(wx - math.cos(a) * 9, -6 - math.sin(a) * 9)
        cr.set_source_rgb(*INK); cr.set_line_width(3); cr.stroke()
    # linhas de velocidade
    for k, y in enumerate((-60, -95, -130) if linhas else ()):
        cr.move_to(-120 - k * 6, y); cr.line_to(-85 - k * 4, y)
        cr.set_source_rgba(1, 1, 1, 0.8); cr.set_line_width(4); cr.stroke()


def desenha(cr, ch, p):
    """p: dict de pose."""
    cr.save()
    cr.translate(FOOT[0] + p.get("dx", 0), FOOT[1])
    if p.get("mir"):
        cr.scale(-1, 1)
    if p.get("rot"):
        piv = p.get("piv", 30)
        cr.translate(0, -piv)
        cr.rotate(rad(p["rot"]))
        cr.translate(0, piv)
    hip = (0, -HIP_H + p.get("crouch", 0) + p.get("dy", 0))
    t = p.get("torso", 8)
    neck = seg(hip, 180 - t, TORSO)                  # para cima
    ombro = seg(hip, 180 - t, TORSO - 8)

    def perna(ang_coxa, ang_canela, frente):
        joelho = seg(hip, ang_coxa, THIGH)
        pe = seg(joelho, ang_canela, SHIN)
        k = 1.0 if frente else 0.78
        capsule(cr, hip, joelho, 28, escurece(ch["calca"], k))
        capsule(cr, joelho, pe, 23, escurece(ch["calca"], k))
        # tenis
        ponta = (pe[0] + 13, pe[1] + 2)
        capsule(cr, (pe[0] - 4, pe[1] + 1), ponta, 17, escurece(ch["tenis"], k))

    def braco(ang_up, ang_low, frente, punho=False):
        cot = seg(ombro, ang_up, UARM)
        mao = seg(cot, ang_low, LARM)
        k = 1.0 if frente else 0.75
        capsule(cr, ombro, cot, 23, escurece(ch.get("manga") or (ch["camisa"] if not ch["careca"] else ch["pele"]), k))
        capsule(cr, cot, mao, 19, escurece(ch["pele"], k))
        r = 14 if punho else 11
        cr.arc(mao[0], mao[1], r + 2.5, 0, 2 * math.pi); cr.set_source_rgb(0.08, 0.07, 0.08); cr.fill()
        cr.arc(mao[0], mao[1], r, 0, 2 * math.pi); cr.set_source_rgb(*escurece(ch["pele"], k)); cr.fill()
        return mao

    if ch.get("trotinete"):
        desenha_trotinete(cr, p.get("roda", 0))
    braco(*p["bt"], False)
    perna(*p["pt"], False)
    # tronco
    capsule(cr, hip, neck, 58, ch["camisa"])
    capsule(cr, seg(hip, 180 - t, 30), neck, 64, ch["camisa"], contorno=False)
    capsule(cr, (hip[0], hip[1] - 2), seg(hip, 180 - t, 16), 54, ch["calca"], contorno=False)
    if ch["faixa"]:
        capsule(cr, seg(hip, 180 - t, 14), seg(hip, 180 - t, 20), 56, ch["faixa"], contorno=False)
    perna(*p["pf"], True)
    if ch.get("vestido"):
        w = seg(hip, 180 - t, 24)
        h = (hip[0] + p.get("saia", 0), hip[1] + 46)
        cr.move_to(w[0] - 27, w[1]); cr.line_to(w[0] + 27, w[1])
        cr.line_to(h[0] + 42, h[1]); cr.line_to(h[0] - 42, h[1]); cr.close_path()
        cr.set_source_rgb(0.08, 0.07, 0.08); cr.set_line_width(5); cr.stroke_preserve()
        cr.set_source_rgb(*ch["vestido"]); cr.fill()
        cr.move_to(h[0] - 30, h[1] - 6); cr.line_to(h[0] + 30, h[1] - 6)
        cr.set_source_rgba(1, 1, 1, 0.25); cr.set_line_width(3); cr.stroke()
    # cabeca
    hc = seg(neck, 180 - t - p.get("head", 0), HEAD_R + 6)
    if ch.get("longo"):
        cr.save(); cr.translate(hc[0] - 9, hc[1] + 16); cr.scale(1, 1.55)
        cr.arc(0, 0, 22, 0, 2 * math.pi); cr.restore()
        cr.set_source_rgb(0.08, 0.07, 0.08); cr.set_line_width(5); cr.stroke_preserve()
        cr.set_source_rgb(*ch["cabelo"]); cr.fill()
    cr.arc(hc[0], hc[1], HEAD_R + 2.5, 0, 2 * math.pi); cr.set_source_rgb(0.08, 0.07, 0.08); cr.fill()
    cr.arc(hc[0], hc[1], HEAD_R, 0, 2 * math.pi); cr.set_source_rgb(*ch["pele"]); cr.fill()
    if ch["cabelo"]:
        cr.arc(hc[0] - 3, hc[1] - 4, HEAD_R + 1, math.pi * 0.95, math.pi * 2.05); cr.set_source_rgb(*ch["cabelo"]); cr.fill()
        cr.arc(hc[0] - 10, hc[1] - 2, 9, 0, 2 * math.pi); cr.fill()
    else:
        cr.arc(hc[0] - 5, hc[1] - 8, 6, 0, 2 * math.pi); cr.set_source_rgba(1, 1, 1, 0.3); cr.fill()
    if ch["barba"]:
        cr.arc(hc[0] + 6, hc[1] + 9, 9, 0.0 * math.pi, 1.0 * math.pi); cr.set_source_rgb(*ch["cabelo"]); cr.fill()
    if ch.get("touca"):
        cr.arc(hc[0] - 1, hc[1] - 3, HEAD_R + 3, math.pi * 1.0, math.pi * 2.0)
        cr.close_path()
        cr.set_source_rgb(0.03, 0.03, 0.04); cr.set_line_width(4); cr.stroke_preserve()
        cr.set_source_rgb(*ch["touca"]); cr.fill()
        cr.rectangle(hc[0] - HEAD_R - 4, hc[1] - 8, 2 * HEAD_R + 6, 9)
        cr.set_source_rgb(0.03, 0.03, 0.04); cr.set_line_width(3); cr.stroke_preserve()
        cr.set_source_rgb(0.16, 0.16, 0.18); cr.fill()
        for k in range(4):   # costuras do tricot
            xk = hc[0] - 14 + k * 9
            cr.move_to(xk, hc[1] - 10); cr.line_to(xk + 2, hc[1] - HEAD_R - 1)
            cr.set_source_rgba(1, 1, 1, 0.12); cr.set_line_width(2); cr.stroke()
    if ch.get("moicano"):
        for k in range(5):
            bx = hc[0] - 14 + k * 7
            cr.move_to(bx - 5, hc[1] - HEAD_R + 6); cr.line_to(bx + p.get("vento", 0) - 6, hc[1] - HEAD_R - 16 - (k % 2) * 6)
            cr.line_to(bx + 5, hc[1] - HEAD_R + 6); cr.close_path()
            cr.set_source_rgb(0.08, 0.07, 0.08); cr.set_line_width(4); cr.stroke_preserve()
            cr.set_source_rgb(*ch["moicano"]); cr.fill()
    if ch.get("oculos"):
        cr.rectangle(hc[0] + 2, hc[1] - 7, 19, 8); cr.set_source_rgb(0.05, 0.05, 0.08); cr.fill()
        cr.rectangle(hc[0] + 4, hc[1] - 6, 6, 2); cr.set_source_rgba(1, 1, 1, 0.5); cr.fill()
        cr.arc(hc[0] + 12, hc[1] + 9, 5, 0, 2 * math.pi); cr.set_source_rgb(0.35, 0.05, 0.05); cr.fill()  # boca aberta
    if ch.get("bochecha"):
        cr.arc(hc[0] + 9, hc[1] + 6, 5.5, 0, 2 * math.pi); cr.set_source_rgba(0.95, 0.25, 0.3, 0.55); cr.fill()
    # olho e sobrancelha
    if p.get("olho", "aberto") == "fechado":
        cr.set_source_rgb(0.1, 0.1, 0.1); cr.set_line_width(2.5)
        cr.move_to(hc[0] + 7, hc[1] - 2); cr.line_to(hc[0] + 13, hc[1] - 2); cr.stroke()
    else:
        cr.arc(hc[0] + 10, hc[1] - 2, 2.6, 0, 2 * math.pi); cr.set_source_rgb(0.1, 0.1, 0.1); cr.fill()
        cr.set_line_width(2.5); cr.move_to(hc[0] + 5, hc[1] - 9); cr.line_to(hc[0] + 15, hc[1] - 6); cr.stroke()
    mao = braco(*p["bf"], True, p.get("punho", False))
    if ch.get("garrafa"):
        cr.save(); cr.translate(*mao); cr.rotate(rad(p.get("garr", -15)))
        cr.rectangle(-9, -38, 18, 40); cr.rectangle(-4, -54, 8, 18)
        cr.set_source_rgb(0.08, 0.07, 0.08); cr.set_line_width(5); cr.stroke_preserve()
        cr.set_source_rgb(0.15, 0.45, 0.2); cr.fill()
        cr.rectangle(-9, -26, 18, 12); cr.set_source_rgb(0.95, 0.9, 0.75); cr.fill()
        cr.rectangle(-5, -36, 4, 30); cr.set_source_rgba(1, 1, 1, 0.35); cr.fill()
        cr.restore()
        braco(*p["bf"], True, False)
    cr.restore()


# ------------------------------------------------------------------ poses
GUARDA = dict(torso=8, bt=(40, 150), bf=(25, 135), pt=(-14, -4), pf=(16, 4), crouch=4)


def P(**kw):
    d = dict(GUARDA); d.update(kw); return d


def idle():
    return [P(crouch=4 + 3 * math.sin(i / 4 * 2 * math.pi), bf=(25 + 3 * math.sin(i / 4 * 6.28), 135)) for i in range(4)]


def walk():
    fr = []
    for i in range(6):
        s = math.sin(i / 6 * 2 * math.pi)
        fr.append(P(pf=(20 * s, 20 * s - 10 * abs(s)), pt=(-20 * s, -20 * s - 10 * abs(s)),
                    crouch=6 - 4 * abs(s), bt=(40 - 10 * s, 150), bf=(25 + 10 * s, 135)))
    return fr


ANIMS = {
    "idle": (idle(), 6, True),
    "walk": (walk(), 10, True),
    # jab, direto, chute
    "atk1": ([P(bf=(60, 100)), P(bf=(88, 90), punho=True, torso=12), P(bf=(60, 100))], 14, False),
    "atk2": ([P(bt=(70, 110), torso=4), P(bt=(30, 150), bf=(90, 90), punho=True, torso=18), P(bf=(55, 110))], 14, False),
    "atk3": ([P(pf=(40, 0), torso=-4, crouch=8), P(pf=(95, 90), pt=(-20, -10), torso=-18, bf=(-20, 60)),
              P(pf=(100, 95), pt=(-20, -10), torso=-20, bf=(-20, 60)), P(pf=(30, 10))], 12, False),
    "jump": ([P(pf=(50, -20), pt=(30, -40), crouch=0, bf=(60, 120), bt=(70, 140)),
              P(pf=(20, 0), pt=(-10, -20), crouch=0, bf=(120, 150), bt=(130, 160))], 4, False),
    "jumpkick": ([P(pf=(100, 95), pt=(20, -40), torso=-14, bf=(-30, 40), bt=(-40, 30))], 1, False),
    "grab": ([P(bf=(80, 80), bt=(75, 85), torso=14)], 1, True),
    "knee": ([P(bf=(80, 80), bt=(75, 85), torso=18), P(pf=(85, -10), bf=(70, 95), bt=(65, 100), torso=22, crouch=0),
              P(bf=(80, 80), bt=(75, 85), torso=14)], 14, False),
    "throw": ([P(bf=(60, 60), bt=(60, 60), torso=20), P(bf=(150, 160), bt=(150, 170), torso=-20, crouch=0),
               P(bf=(110, 90), bt=(100, 100), torso=-10), P()], 12, False),
    "special": ([P(bf=(90, 90), bt=(-90, -90), torso=0, crouch=10, dx=-6),
                 P(bf=(90, 90), bt=(-90, -90), torso=0, crouch=14, olho="fechado"),
                 P(bf=(-90, -90), bt=(90, 90), torso=0, crouch=10, dx=6),
                 P(bf=(90, 90), bt=(-90, -90), torso=0, crouch=14)], 14, True),
    "cast": ([P(bf=(-40, 20), bt=(-50, 10), torso=-4, crouch=10), P(bf=(-30, 40), bt=(-40, 30), torso=-6, crouch=14),
              P(bf=(90, 90), bt=(88, 88), torso=18, crouch=12, pf=(35, 10), pt=(-30, -10), punho=True),
              P(bf=(90, 90), bt=(88, 88), torso=18, crouch=12, pf=(35, 10), pt=(-30, -10))], 12, False),
    # cadeia especial depois da voadora: chute rodado, chute virado, gancho
    "rkick": ([P(torso=-5, crouch=10, pf=(30, 10), bf=(40, 120), bt=(60, 130)),
               P(mir=True, torso=10, pf=(60, 40), bf=(-30, 30), bt=(-40, 20), crouch=6),
               P(pf=(100, 92), pt=(-15, -5), torso=-25, bf=(-40, 40), bt=(-50, 30), crouch=0),
               P(pf=(40, 20), torso=-5)], 16, False),
    "bkick": ([P(mir=True, torso=20, crouch=8, pf=(10, 0), pt=(-10, -5)),
               P(mir=True, torso=35, crouch=4, pf=(-20, -10), pt=(-100, -95)),
               P(torso=30, pt=(10, 0), pf=(112, 122), bf=(-30, 20), bt=(-40, 10), crouch=0),
               P()], 16, False),
    "upper": ([P(crouch=26, torso=22, bf=(-10, 40), bt=(30, 100), pf=(40, 0), pt=(-30, -20)),
               P(crouch=10, torso=6, bf=(150, 172), punho=True, pf=(10, 0), pt=(-20, -30)),
               P(crouch=4, torso=-4, bf=(168, 176), punho=True, bt=(40, 120), pf=(0, -20), pt=(-20, -40)),
               P()], 16, False),
    # mortal para frente: corpo encolhido girando em volta do quadril
    "flip": ([P(crouch=34, torso=40, head=10, pf=(125, 5), pt=(115, -5), bf=(70, 20), bt=(60, 10),
                rot=45 * i, piv=95, dy=-30) for i in range(8)], 21, False),
    "hurt": ([P(torso=-20, head=-15, bf=(-20, 30), bt=(-30, 20), olho="fechado"), P(torso=-12, head=-8)], 10, False),
    "grabbed": ([P(torso=30, head=10, bf=(20, 40), bt=(30, 50), crouch=14, olho="fechado")], 1, True),
    "fall": ([P(torso=-30, rot=-40, dx=40, bf=(-60, -40), bt=(-70, -50), olho="fechado"),
              P(torso=-10, rot=-85, dy=14, dx=100, bf=(-120, -100), bt=(-110, -90), pf=(30, 30), pt=(10, 10), olho="fechado")], 8, False),
    "down": ([P(torso=-10, rot=-90, dy=18, dx=100, bf=(-150, -140), bt=(-140, -130), pf=(10, 10), pt=(0, 0), olho="fechado")], 1, True),
    "getup": ([P(torso=40, crouch=40, bf=(10, 10), bt=(20, 20), pf=(80, -10), pt=(-20, -80)), P(torso=20, crouch=20)], 6, False),
}


BEB1 = dict(pele=(0.96, 0.80, 0.68), cabelo=(0.95, 0.80, 0.35), camisa=(0.85, 0.12, 0.22),
            camisa2=(0.6, 0.08, 0.15), calca=(0.96, 0.80, 0.68), tenis=(0.12, 0.1, 0.12),
            barba=False, careca=False, faixa=None, vestido=(0.85, 0.12, 0.22), manga=(0.96, 0.80, 0.68),
            longo=True, bochecha=True, garrafa=True)
BEB2 = dict(BEB1, pele=(0.78, 0.56, 0.42), cabelo=(0.12, 0.08, 0.06), camisa=(0.10, 0.55, 0.45),
            vestido=(0.10, 0.55, 0.45), calca=(0.78, 0.56, 0.42), manga=(0.78, 0.56, 0.42), tenis=(0.55, 0.1, 0.4))


def _beb_walk():
    fr = []
    for i in range(8):
        s_ = math.sin(i / 8 * 2 * math.pi); c_ = math.cos(i / 8 * 2 * math.pi)
        fr.append(P(torso=6 + 14 * s_, head=12 * c_, dx=7 * s_, saia=-4 * s_,
                    pf=(16 * s_, 16 * s_ - 6 * abs(s_)), pt=(-16 * s_, -16 * s_ - 6 * abs(s_)),
                    bt=(20 + 12 * s_, 25), bf=(25 - 18 * s_, 55 + 12 * c_), garr=-15 - 25 * c_,
                    crouch=6 - 3 * abs(s_), olho="fechado" if i in (3, 4) else "aberto"))
    return fr


BEB_ANIMS = {
    "walk": (_beb_walk(), 8, True),
    "idle": ([P(torso=6 + 10 * math.sin(i * 1.57), head=8 * math.cos(i * 1.57), dx=4 * math.sin(i * 1.57),
                bt=(20, 25), bf=(35, 70), garr=-30, pf=(10, 4), pt=(-10, -4)) for i in range(4)], 4, True),
    "drink": ([P(bf=(60, 120), garr=-60, bt=(20, 25), pf=(10, 4), pt=(-10, -4)),
               P(bf=(115, 195), garr=-130, head=-10, bt=(20, 25), pf=(10, 4), pt=(-10, -4)),
               P(bf=(130, 212), garr=-160, head=-22, torso=-6, olho="fechado", bt=(20, 25), pf=(10, 4), pt=(-10, -4)),
               P(bf=(130, 212), garr=-165, head=-24, torso=-8, olho="fechado", bt=(20, 25), pf=(10, 4), pt=(-10, -4))], 4, False),
}


# doidao: alto, pele negra e touca preta
DOIDAO = dict(pele=(0.36, 0.23, 0.16), cabelo=None, camisa=(0.93, 0.93, 0.92), camisa2=(0.75, 0.75, 0.74),
              calca=(0.22, 0.30, 0.52), tenis=(0.9, 0.15, 0.2), barba=False, careca=False, faixa=None,
              manga=(0.36, 0.23, 0.16), touca=(0.07, 0.07, 0.08), oculos=True, trotinete=True, alto=1.12)
DOIDAO_PE = dict(DOIDAO, trotinete=False)
RIDE = {"ride": ([P(torso=24, head=-6, crouch=14 + 3 * (i % 2), dy=-14, pf=(18, -6), pt=(-12, -14),
                    bf=(78, 100), bt=(72, 96), roda=i * 0.8, vento=-6 - 3 * (i % 2)) for i in range(4)], 14, True)}
DOIDAO_CAI = {a: ANIMS[a] for a in ("fall", "down")}

# quando um inimigo arremessado bate nela: cai e levanta
for _a in ("fall", "down", "getup"):
    BEB_ANIMS[_a] = ANIMS[_a]


def gera_personagem(nome, ch, skip=(), anims=None):
    meta = {}
    for anim, (poses, fps, loop) in (anims or ANIMS).items():
        if anim in skip:
            continue
        n = len(poses)
        surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, FW * n, FH)
        cr = cairo.Context(surf)
        cr.set_line_join(cairo.LINE_JOIN_ROUND)
        for i, p in enumerate(poses):
            cr.save(); cr.translate(i * FW, 0)
            cr.translate(FOOT[0], FOOT[1]); cr.scale(1.12, 1.12); cr.translate(-FOOT[0], -FOOT[1])
            if ch.get("alto"):
                cr.translate(FOOT[0], FOOT[1]); cr.scale(1.0, ch["alto"]); cr.translate(-FOOT[0], -FOOT[1])
            if ch is CAPANGA:
                # capanga: mais largo e um pouco maior
                cr.translate(FOOT[0], FOOT[1]); cr.scale(1.08, 1.04); cr.translate(-FOOT[0], -FOOT[1])
            desenha(cr, ch, p)
            cr.restore()
        f = f"{nome}_{anim}.png"
        surf.write_to_png(OUT + f)
        meta[anim] = dict(file=f, frames=n, fps=fps, loop=loop)
    return meta


# ------------------------------------------------------------- efeitos
def strip(nome, n, w, h, fn):
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, w * n, h)
    cr = cairo.Context(surf)
    for i in range(n):
        cr.save(); cr.translate(i * w, 0); fn(cr, i, w, h); cr.restore()
    surf.write_to_png(OUT + nome)


def fogo(cr, i, w, h):
    cx, cy = w * 0.62, h / 2
    for k in range(6, 0, -1):  # rastro
        x = cx - k * 13
        r = 22 - k * 2.6 + (i % 2) * 2
        g = cairo.RadialGradient(x, cy, 0, x, cy, r)
        g.add_color_stop_rgba(0, 1, 0.9, 0.5, 0.5); g.add_color_stop_rgba(1, 1, 0.3, 0, 0)
        cr.set_source(g); cr.arc(x, cy + math.sin(i + k) * 3, r, 0, 6.29); cr.fill()
    r = 30 + (i % 2) * 3
    g = cairo.RadialGradient(cx, cy, 0, cx, cy, r)
    g.add_color_stop_rgba(0, 1, 1, 1, 1); g.add_color_stop_rgba(0.35, 0.5, 0.9, 1, 1)
    g.add_color_stop_rgba(0.75, 0.1, 0.4, 1, 0.8); g.add_color_stop_rgba(1, 0.1, 0.2, 1, 0)
    cr.set_source(g); cr.arc(cx, cy, r, 0, 6.29); cr.fill()


def faisca(cr, i, w, h):
    cx, cy = w / 2, h / 2
    r = 18 + i * 14
    a = 1 - i * 0.28
    cr.set_source_rgba(1, 0.95, 0.6, a); cr.set_line_width(6 - i * 1.5)
    for k in range(8):
        ang = k * math.pi / 4 + i * 0.2
        cr.move_to(cx + math.cos(ang) * r * 0.4, cy + math.sin(ang) * r * 0.4)
        cr.line_to(cx + math.cos(ang) * r, cy + math.sin(ang) * r); cr.stroke()
    cr.arc(cx, cy, 14 - i * 4, 0, 6.29); cr.set_source_rgba(1, 1, 1, a); cr.fill()


def aura(cr, i, w, h):
    cx, cy = w / 2, h * 0.62
    r = 70 + i * 22
    g = cairo.RadialGradient(cx, cy, r * 0.5, cx, cy, r)
    g.add_color_stop_rgba(0, 1, 0.8, 0.2, 0); g.add_color_stop_rgba(0.8, 1, 0.75, 0.2, 0.7 - i * 0.15)
    g.add_color_stop_rgba(1, 1, 0.5, 0, 0)
    cr.save(); cr.translate(cx, cy); cr.scale(1, 0.55); cr.translate(-cx, -cy)
    cr.set_source(g); cr.arc(cx, cy, r, 0, 6.29); cr.fill(); cr.restore()


def sombra():
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, 120, 40)
    cr = cairo.Context(surf)
    cr.translate(60, 20); cr.scale(1, 0.33)
    g = cairo.RadialGradient(0, 0, 0, 0, 0, 58)
    g.add_color_stop_rgba(0, 0, 0, 0, 0.55); g.add_color_stop_rgba(1, 0, 0, 0, 0)
    cr.set_source(g); cr.arc(0, 0, 58, 0, 6.29); cr.fill()
    surf.write_to_png(OUT + "sombra.png")


# ------------------------------------------------------- controles de toque
def botao(nome, texto, cor, r=110):
    s = r * 2 + 12
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, s, s)
    cr = cairo.Context(surf)
    c = s / 2
    g = cairo.RadialGradient(c - 20, c - 25, 10, c, c, r)
    g.add_color_stop_rgba(0, min(1, cor[0] + .35), min(1, cor[1] + .35), min(1, cor[2] + .35), 0.75)
    g.add_color_stop_rgba(1, cor[0], cor[1], cor[2], 0.6)
    cr.arc(c, c, r, 0, 6.29); cr.set_source(g); cr.fill_preserve()
    cr.set_source_rgba(1, 1, 1, 0.85); cr.set_line_width(5); cr.stroke()
    cr.select_font_face("DejaVu Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD)
    fs = 44 if len(texto) <= 5 else 34
    cr.set_font_size(fs)
    ext = cr.text_extents(texto)
    xb, yb, ew, eh = ext[0], ext[1], ext[2], ext[3]
    cr.move_to(c - ew / 2 - xb, c - eh / 2 - yb)
    cr.text_path(texto)
    cr.set_source_rgba(0, 0, 0, 0.6); cr.set_line_width(6); cr.stroke_preserve()
    cr.set_source_rgb(1, 1, 1); cr.fill()
    surf.write_to_png(OUT + nome)


def joystick():
    for nome, r, a in (("joy_base.png", 170, 0.28), ("joy_pino.png", 75, 0.65)):
        s = r * 2 + 12
        surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, s, s)
        cr = cairo.Context(surf)
        cr.arc(s / 2, s / 2, r, 0, 6.29)
        cr.set_source_rgba(1, 1, 1, a); cr.fill_preserve()
        cr.set_source_rgba(1, 1, 1, 0.8); cr.set_line_width(5); cr.stroke()
        surf.write_to_png(OUT + nome)


def barra(nome, w, h, cor):
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h)
    cr = cairo.Context(surf)
    g = cairo.LinearGradient(0, 0, 0, h)
    g.add_color_stop_rgb(0, min(1, cor[0] + .3), min(1, cor[1] + .3), min(1, cor[2] + .3))
    g.add_color_stop_rgb(1, *cor)
    cr.rectangle(0, 0, w, h); cr.set_source(g); cr.fill()
    surf.write_to_png(OUT + nome)


meta = {"frame_size": [FW, FH], "foot": list(FOOT),
        "pedro": gera_personagem("pedro", PEDRO),
        "bebada1": gera_personagem("bebada1", BEB1, anims=BEB_ANIMS),
        "doidao": gera_personagem("doidao", DOIDAO, anims=RIDE),
        "doidao_pe": gera_personagem("doidao_pe", DOIDAO_PE, anims=DOIDAO_CAI),
        "bebada2": gera_personagem("bebada2", BEB2, anims=BEB_ANIMS),
        "capanga": gera_personagem("capanga", CAPANGA, skip=("special", "cast", "rkick", "bkick", "upper", "flip"))}
for a, fps in (("atk1", 20), ("atk2", 20), ("atk3", 16)):
    meta["pedro"][a]["fps"] = fps

strip("fx_bola.png", 4, 128, 96, fogo)
strip("fx_faisca.png", 3, 96, 96, faisca)
strip("fx_aura.png", 4, 320, 200, aura)
def lascas(cr, i, w, h):
    # pedacos de madeira e papel voando quando um caixote quebra
    import random as _r
    rr = _r.Random(3)
    cx, cy = w / 2, h * 0.7
    for k in range(11):
        ang = rr.uniform(-2.8, -0.35)
        sp = rr.uniform(18, 34)
        x = cx + math.cos(ang) * sp * (i + 1)
        y = cy + math.sin(ang) * sp * (i + 1) + 6 * i * i
        cr.save(); cr.translate(x, y); cr.rotate(k + i * 0.9)
        cor = [(0.62, 0.42, 0.22), (0.5, 0.33, 0.17), (0.85, 0.85, 0.8), (0.3, 0.55, 0.3)][k % 4]
        cr.rectangle(-9, -3.5, 18, 7)
        cr.set_source_rgba(0.1, 0.08, 0.06, 1 - i * 0.22); cr.set_line_width(3); cr.stroke_preserve()
        cr.set_source_rgba(cor[0], cor[1], cor[2], 1 - i * 0.22); cr.fill()
        cr.restore()


strip("fx_lascas.png", 4, 200, 170, lascas)


def impacto(cr, i, w, h):
    # explosao da magia: clarao, anel de energia e particulas voando
    import random as _r
    rr = _r.Random(11)
    cx, cy = w / 2, h / 2
    n = 7
    k = i / (n - 1)
    # clarao central
    r0 = 30 + 70 * k
    g = cairo.RadialGradient(cx, cy, 0, cx, cy, r0)
    g.add_color_stop_rgba(0, 1, 1, 1, 1 - k * 0.9)
    g.add_color_stop_rgba(0.4, 0.5, 0.9, 1, (1 - k) * 0.9)
    g.add_color_stop_rgba(1, 0.1, 0.4, 1, 0)
    cr.set_source(g); cr.arc(cx, cy, r0, 0, 6.29); cr.fill()
    # anel
    rr_ = 20 + 120 * k
    cr.set_line_width(14 * (1 - k) + 2)
    cr.set_source_rgba(0.55, 0.9, 1, 1 - k)
    cr.arc(cx, cy, rr_, 0, 6.29); cr.stroke()
    cr.set_line_width(5 * (1 - k) + 1)
    cr.set_source_rgba(1, 1, 1, (1 - k) * 0.9)
    cr.arc(cx, cy, rr_ * 0.8, 0, 6.29); cr.stroke()
    # raios
    for j in range(8):
        ang = j * math.pi / 4 + 0.3
        a1 = 25 + 90 * k; a2 = a1 + 40 * (1 - k) + 10
        cr.move_to(cx + math.cos(ang) * a1, cy + math.sin(ang) * a1)
        cr.line_to(cx + math.cos(ang) * a2, cy + math.sin(ang) * a2)
        cr.set_source_rgba(0.8, 0.95, 1, 1 - k); cr.set_line_width(4); cr.stroke()
    # particulas
    for j in range(22):
        ang = rr.uniform(0, 6.283)
        sp = rr.uniform(60, 140)
        d = sp * k * 1.1 + 10
        x = cx + math.cos(ang) * d
        y = cy + math.sin(ang) * d + 30 * k * k
        r = rr.uniform(3, 7) * (1 - k * 0.7)
        cor = (1, 1, 1) if j % 3 == 0 else ((0.4, 0.85, 1) if j % 3 == 1 else (1, 0.9, 0.4))
        cr.set_source_rgba(cor[0], cor[1], cor[2], 1 - k * 0.85)
        cr.arc(x, y, r, 0, 6.29); cr.fill()


strip("fx_impacto.png", 7, 300, 300, impacto)


def onda(cr, i, w, h):
    # onda em meia-lua (tipo Sonic Boom): giratoria e brilhante
    cx, cy = w * 0.45, h / 2
    pul = 1 + 0.06 * (i % 2)
    for k, (r, a, cor) in enumerate(((70, 0.35, (1, 0.85, 0.3)), (58, 0.85, (1, 0.95, 0.6)), (46, 1.0, (1, 1, 1)))):
        cr.save(); cr.translate(cx, cy); cr.scale(0.55, 1.0 * pul)
        cr.new_path()
        cr.arc(0, 0, r, -1.25, 1.25)
        cr.arc_negative(-r * 0.35, 0, r * 0.8, 1.15, -1.15)
        cr.close_path(); cr.restore()
        cr.set_source_rgba(cor[0], cor[1], cor[2], a); cr.fill()
    for j in range(5):   # rastro
        x = cx - 30 - j * 14
        cr.set_source_rgba(1, 0.8, 0.3, 0.35 - j * 0.06)
        cr.rectangle(x, cy - 40 + j * 6, 8, 80 - j * 12); cr.fill()


def pedra(cr, i, w, h):
    cx, cy = w / 2, h / 2
    cr.save(); cr.translate(cx, cy); cr.rotate(i * math.pi / 4)
    pts = [(-20, -6), (-12, -18), (6, -20), (20, -8), (18, 10), (4, 19), (-14, 15), (-21, 4)]
    cr.move_to(*pts[0])
    for q in pts[1:]:
        cr.line_to(*q)
    cr.close_path()
    cr.set_source_rgb(0.08, 0.07, 0.08); cr.set_line_width(4); cr.stroke_preserve()
    g = cairo.LinearGradient(-20, -20, 20, 20)
    g.add_color_stop_rgb(0, 0.72, 0.70, 0.66); g.add_color_stop_rgb(1, 0.38, 0.36, 0.34)
    cr.set_source(g); cr.fill()
    cr.arc(-6, -8, 4, 0, 6.29); cr.set_source_rgba(1, 1, 1, 0.35); cr.fill()
    cr.arc(8, 6, 3, 0, 6.29); cr.set_source_rgba(0, 0, 0, 0.25); cr.fill()
    cr.restore()


strip("fx_onda.png", 4, 180, 180, onda)
strip("fx_pedra.png", 8, 64, 64, pedra)
meta["fx"] = {"bola": dict(file="fx_bola.png", frames=4, w=128, h=96, fps=14),
              "faisca": dict(file="fx_faisca.png", frames=3, w=96, h=96, fps=18),
              "aura": dict(file="fx_aura.png", frames=4, w=320, h=200, fps=14),
              "lascas": dict(file="fx_lascas.png", frames=4, w=200, h=170, fps=14),
              "impacto": dict(file="fx_impacto.png", frames=7, w=300, h=300, fps=20),
              "onda": dict(file="fx_onda.png", frames=4, w=180, h=180, fps=16),
              "pedra": dict(file="fx_pedra.png", frames=8, w=64, h=64, fps=20)}
def trotinete_solta():
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, FW, FH)
    cr = cairo.Context(surf)
    cr.set_line_join(cairo.LINE_JOIN_ROUND)
    cr.translate(FOOT[0], FOOT[1]); cr.scale(1.12, 1.12)
    desenha_trotinete(cr, 0.4, linhas=False)
    surf.write_to_png(OUT + "trotinete.png")


trotinete_solta()
sombra()
botao("btn_soco.png", "SOCO", (0.85, 0.2, 0.2))
botao("btn_pulo.png", "PULO", (0.2, 0.55, 0.9))
botao("btn_especial.png", "ESPECIAL", (0.95, 0.65, 0.1), r=95)
joystick()
barra("barra_verde.png", 8, 8, (0.2, 0.8, 0.25))
barra("barra_azul.png", 8, 8, (0.2, 0.55, 1.0))
barra("barra_vermelha.png", 8, 8, (0.85, 0.15, 0.15))
barra("barra_fundo.png", 8, 8, (0.1, 0.1, 0.12))
json.dump(meta, open(OUT + "sprites.json", "w"), indent=1)

# folha de contato para conferir
from PIL import Image
rows = []
for nome in ("pedro", "capanga"):
    for anim, m in meta[nome].items():
        rows.append(Image.open(OUT + m["file"]))
Wm = max(r.width for r in rows)
sheet = Image.new("RGBA", (Wm, sum(r.height for r in rows) // 2), (90, 90, 90, 255))
y = 0
for r in rows:
    r2 = r.resize((r.width // 2, r.height // 2))
    sheet.alpha_composite(r2, (0, y)); y += r2.height
sheet.convert("RGB").save("/home/claude/contato.jpg", quality=85)
print("ok", len(rows))

# quebra as tiras compridas em grade (celular nao mostra imagem larga demais)
import runpy
runpy.run_path("/home/claude/briga/reorganizar_tiras.py")

# imagens comprimidas precisam de largura/altura multiplas de 4 (senao somem no navegador)
exec(open("/home/claude/briga/ajustar_multiplo4.py").read())
