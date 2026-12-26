"""Gera um cenario de rua de Lisboa em camadas (parallax) para beat 'em up.
Camadas tileaveis na horizontal, 2048x1080, prontas para o Godot."""
import math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import gaussian_filter, zoom

random.seed(7)
rng = np.random.default_rng(7)
W, H = 2048, 1080
GROUND = 650          # linha onde os predios tocam a calcada
OUT = "/home/claude/rua/"


def soft_noise(h, w, scale, seed):
    """Ruido suave tileavel (feito em baixa resolucao e ampliado)."""
    r = np.random.default_rng(seed)
    sh, sw = max(2, h // scale), max(2, w // scale)
    n = r.random((sh, sw))
    n = gaussian_filter(n, 1.0, mode="wrap")
    n = zoom(n, (h / sh, w / sw), order=1, mode="grid-wrap")[:h, :w]
    n = (n - n.min()) / (n.max() - n.min() + 1e-6)
    return n


def to_img(arr):
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8))


# ---------------------------------------------------------------- CEU
def ceu():
    y = np.linspace(0, 1, H)[:, None]
    top = np.array([92, 146, 205]); hor = np.array([236, 222, 200])
    t = y ** 0.8
    sky = top * (1 - t)[..., None] + hor * t[..., None]
    sky = np.repeat(sky, W, axis=1)
    nuvem = soft_noise(H, W, 90, 1) * 0.6 + soft_noise(H, W, 30, 2) * 0.4
    mask = np.clip((nuvem - 0.55) * 3.0, 0, 1) * np.clip(1.2 - y * 1.6, 0, 1)
    nuv_cor = np.array([250, 246, 240])
    sky = sky * (1 - mask[..., None]) + nuv_cor * mask[..., None]
    sky[..., :] -= (soft_noise(H, W, 30, 3) * 18 * mask)[..., None]
    a = np.full((H, W, 1), 255)
    # o ceu e so degrade com nuvens macias: 512x512 esticado 4x no jogo fica igual e gasta 16x menos memoria
    to_img(np.concatenate([sky, a], 2)).resize((512, 512), Image.LANCZOS).save(OUT + "1_ceu.png")


# ---------------------------------------------------------- COLINA FUNDO
def fundo():
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # perfil da colina (tileavel: soma de senos com periodo W)
    xs = np.arange(W)
    perfil = 175 + 40 * np.sin(2 * math.pi * xs / W) + 25 * np.sin(4 * math.pi * xs / W + 1.3) \
        + 12 * np.sin(10 * math.pi * xs / W + 0.4)
    cores = [(200, 190, 175), (214, 200, 182), (190, 186, 182), (220, 206, 190), (205, 178, 160)]
    x = 0
    while x < W:
        bw = random.randint(26, 60)
        top = int(perfil[min(x, W - 1)]) - random.randint(10, 60)
        c = random.choice(cores)
        d.rectangle([x, top, x + bw, H], fill=c + (255,))
        d.rectangle([x, top - 5, x + bw, top], fill=(180, 120, 95, 255))  # telhado
        for wy in range(top + 10, 700, 16):
            for wx in range(x + 5, x + bw - 6, 11):
                if random.random() < 0.75:
                    d.rectangle([wx, wy, wx + 4, wy + 7], fill=(120, 125, 140, 255))
        x += bw
    # cupula/igreja ao longe
    cx = 1350
    d.rectangle([cx - 40, 300, cx + 40, H], fill=(225, 215, 200, 255))
    d.ellipse([cx - 34, 250, cx + 34, 330], fill=(232, 222, 208, 255))
    d.rectangle([cx - 3, 225, cx + 3, 252], fill=(225, 215, 200, 255))
    arr = np.array(img).astype(float)
    # neblina atmosferica (azulada)
    haze = np.array([196, 205, 216])
    arr[..., :3] = arr[..., :3] * 0.45 + haze * 0.55
    arr[..., :3] += (soft_noise(H, W, 6, 11)[..., None] - 0.5) * 10
    to_img(arr).filter(ImageFilter.GaussianBlur(0.8)).save(OUT + "2_colina_fundo.png")


# ---------------------------------------------------------------- AZULEJO
def azulejo_tile(s=22, azul=(70, 98, 160)):
    t = Image.new("RGB", (s, s), (236, 236, 230))
    d = ImageDraw.Draw(t)
    m = s // 2
    d.polygon([(m, 3), (s - 3, m), (m, s - 3), (3, m)], outline=azul, width=2)
    d.ellipse([m - 2, m - 2, m + 2, m + 2], fill=azul)
    for cx, cy in [(0, 0), (s, 0), (0, s), (s, s)]:
        d.ellipse([cx - 3, cy - 3, cx + 3, cy + 3], fill=azul)
    d.rectangle([0, 0, s - 1, s - 1], outline=(205, 205, 198))
    return t


# --------------------------------------------------------------- PREDIOS
PALETA = [(226, 184, 92), (218, 150, 130), (170, 196, 210), (236, 228, 212),
          (200, 112, 82), (214, 196, 150), (160, 178, 140)]
PERSIANAS = [(52, 96, 70), (110, 70, 45), (60, 80, 110), (140, 40, 40)]


def janela(d, x, y, w, h, persiana, varanda):
    # moldura de pedra
    d.rectangle([x - 6, y - 8, x + w + 6, y + h + 6], fill=(232, 226, 210))
    d.rectangle([x - 6, y - 8, x + w + 6, y - 4], fill=(245, 240, 228))
    # vidro com reflexo
    for i in range(h):
        k = i / h
        c = (int(70 + 50 * (1 - k)), int(85 + 50 * (1 - k)), int(105 + 45 * (1 - k)))
        d.line([x, y + i, x + w, y + i], fill=c)
    d.polygon([(x + 4, y + h), (x + w * 0.55, y), (x + w * 0.75, y), (x + 10, y + h)],
              fill=(150, 170, 190))
    d.line([x + w // 2, y, x + w // 2, y + h], fill=(235, 230, 220), width=3)
    d.line([x, y + h // 3, x + w, y + h // 3], fill=(235, 230, 220), width=2)
    # portadas (persianas) entreabertas
    if persiana:
        fech = random.choice([0, 0.3, 0.5, 1.0])
        pw = int(w / 2 * fech)
        for px in (x, x + w - pw):
            if pw > 0:
                d.rectangle([px, y, px + pw, y + h], fill=persiana)
                for ly in range(y + 4, y + h, 6):
                    d.line([px + 2, ly, px + pw - 2, ly], fill=tuple(max(0, c - 25) for c in persiana))
    # varanda de ferro
    if varanda:
        by = y + h + 6
        d.rectangle([x - 16, by, x + w + 16, by + 7], fill=(215, 208, 195))
        d.rectangle([x - 16, by + 7, x + w + 16, by + 10], fill=(150, 140, 128))
        d.rectangle([x - 14, by - 42, x + w + 14, by - 39], fill=(35, 35, 38))
        for bx in range(x - 14, x + w + 15, 7):
            d.line([bx, by - 40, bx, by], fill=(35, 35, 38), width=2)
        # flores
        if random.random() < 0.5:
            for _ in range(10):
                fx = random.randint(x - 10, x + w + 10)
                fy = random.randint(by - 50, by - 38)
                cor = random.choice([(200, 40, 60), (230, 120, 160), (240, 200, 60), (60, 130, 50)])
                d.ellipse([fx - 4, fy - 4, fx + 4, fy + 4], fill=cor)


def porta(d, x, y, w, h, cor):
    d.rectangle([x - 8, y - 10, x + w + 8, y + h], fill=(230, 224, 208))
    d.pieslice([x - 8, y - 10 - w // 2, x + w + 8, y - 10 + w // 2], 180, 360, fill=(230, 224, 208))
    d.rectangle([x, y, x + w, y + h], fill=cor)
    d.pieslice([x, y - w // 2, x + w, y + w // 2], 180, 360, fill=tuple(c - 20 for c in cor))
    for px in range(x + 8, x + w - 4, w // 3):
        d.rectangle([px, y + 15, px + w // 3 - 14, y + h // 2 - 8], outline=tuple(c - 35 for c in cor), width=3)
        d.rectangle([px, y + h // 2 + 6, px + w // 3 - 14, y + h - 15], outline=tuple(c - 35 for c in cor), width=3)
    d.ellipse([x + w - 16, y + h // 2, x + w - 9, y + h // 2 + 7], fill=(200, 170, 80))


def loja(d, x, y, w, h):
    d.rectangle([x - 6, y - 26, x + w + 6, y + h], fill=(60, 58, 55))
    d.rectangle([x, y - 20, x + w, y - 4], fill=(40, 38, 36))
    for i in range(h - 10):
        k = i / h
        d.line([x + 4, y + i, x + w - 4, y + i], fill=(int(140 - 50 * k), int(150 - 50 * k), int(150 - 40 * k)))
    d.polygon([(x + 10, y + h - 10), (x + w * 0.4, y), (x + w * 0.55, y), (x + 25, y + h - 10)], fill=(190, 200, 200))
    # toldo
    d.polygon([(x - 10, y - 30), (x + w + 10, y - 30), (x + w + 24, y + 12), (x - 24, y + 12)], fill=(150, 30, 35))
    for sx in range(x - 20, x + w + 20, 24):
        d.polygon([(sx, y + 12), (sx + 12, y + 12), (sx + 10, y - 30), (sx + 4, y - 30)], fill=(235, 230, 220))


def predios(nome="3_predios.png", escala=1.0, base=GROUND, becos=(), top_rng=(110, 330),
            seed=7, haze=0.0, beco_chao=True, baixos=()):
    """Fileira de predios. escala<1 = mais longe (desenha grande e reduz), base = onde tocam o chao.
    becos: indices das larguras que viram becos vazios (mostram as camadas de tras)."""
    global W, H, GROUND
    W0, H0, G0 = W, H, GROUND
    W, H = int(round(W0 / escala)), int(round(H0 / escala))
    GROUND = int(round(base / escala))
    random.seed(seed)
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # larguras que fecham exatamente em W (tileavel)
    ws = []
    while sum(ws) < W - 300:
        ws.append(random.randint(250, 380))
    ws.append(W - sum(ws))
    if ws[-1] < 200:
        ws[-2] += ws[-1]; ws.pop()
    for b in becos:
        if b < len(ws):
            ws[b] = -random.randint(150, 210)      # negativo = beco (largura vazia)
    sobra = W - sum(abs(v) for v in ws)
    ws[0] = (ws[0] + sobra) if ws[0] > 0 else (ws[0] - sobra)
    mask_az = np.zeros((H, W), bool)
    x = 0
    tops = []
    gaps = []
    for i, bw in enumerate(ws):
        if bw < 0:
            gaps.append((x, -bw))
            x += -bw
            continue
        top = int(random.randint(*top_rng) / escala)
        if i in baixos:
            top = int(random.randint(430, 470) / escala)   # predio baixo: deixa ver as camadas de tras por cima
        tops.append((x, bw, top))
        cor = PALETA[i % len(PALETA)] if i else PALETA[0]
        d.rectangle([x, top, x + bw - 1, GROUND], fill=cor + (255,))
        azulejo = i in (2, 5)
        if azulejo:
            mask_az[top + 40:GROUND - 150, x:x + bw] = True
        # cornija e beiral de telhas
        d.rectangle([x - 4, top, x + bw + 3, top + 18], fill=(236, 230, 216, 255))
        d.rectangle([x - 4, top + 18, x + bw + 3, top + 22], fill=(170, 160, 145, 255))
        d.rectangle([x, top - 26, x + bw - 1, top], fill=(170, 80, 55, 255))
        for tx in range(x, x + bw, 14):
            d.chord([tx, top - 32, tx + 14, top - 16], 0, 180, fill=(190, 95, 65, 255))
        # embasamento de pedra
        d.rectangle([x, GROUND - 150, x + bw - 1, GROUND], fill=(205, 198, 182, 255))
        d.line([x, GROUND - 150, x + bw, GROUND - 150], fill=(160, 150, 135, 255), width=4)
        # cunhais (cantos de pedra)
        d.rectangle([x, top + 22, x + 12, GROUND], fill=(230, 224, 210, 255))
        d.rectangle([x + bw - 13, top + 22, x + bw - 1, GROUND], fill=(230, 224, 210, 255))
        # andares
        pers = random.choice(PERSIANAS)
        nwin = max(2, (bw - 40) // 95)
        gap = (bw - 40) / nwin
        andar_h = 112
        fy = GROUND - 150 - andar_h
        andar = 0
        while fy > top + 40:
            varanda = (andar == 0 and random.random() < 0.8) or random.random() < 0.3
            for k in range(nwin):
                wx = int(x + 20 + gap * k + (gap - 46) / 2)
                janela(d, wx, fy + 24, 46, 70, pers, varanda)
            fy -= andar_h
            andar += 1
        # rez-do-chao: porta + loja
        if random.random() < 0.6 and bw > 280:
            loja(d, x + 30, GROUND - 120, bw - 160, 112)
            porta(d, x + bw - 100, GROUND - 120, 62, 120, random.choice([(90, 55, 35), (40, 70, 60), (120, 30, 30)]))
        else:
            porta(d, x + bw // 2 - 34, GROUND - 125, 68, 125, random.choice([(90, 55, 35), (40, 70, 60)]))
        # cano de esgoto
        d.rectangle([x + bw - 22, top + 20, x + bw - 16, GROUND], fill=(110, 110, 112, 255))
        x += bw

    arr = np.array(img).astype(float)
    # azulejos: aplica padrao onde a fachada eh lisa (nao sobre janelas)
    tile = np.array(azulejo_tile()).astype(float)
    th, tw = tile.shape[:2]
    pat = np.tile(tile, (H // th + 1, W // tw + 1, 1))[:H, :W]
    plain = np.zeros((H, W), bool)
    for x0, bw, top in tops:
        reg = arr[top:GROUND, x0:x0 + bw, :3]
        base = np.array(PALETA[[t[0] for t in tops].index(x0) % len(PALETA)], float) if False else reg[min(30, reg.shape[0] - 1), min(25, bw - 1)]
        plain[top:GROUND, x0:x0 + bw] = np.all(np.abs(reg - base) < 2, axis=2)
    sel = mask_az & plain
    arr[sel, :3] = pat[sel]

    # textura do reboco + sujeira de baixo para cima + escorridos
    alpha = arr[..., 3] > 0
    grao = rng.normal(0, 7, (H, W))
    manchas = soft_noise(H, W, 40, 21) - 0.5
    arr[..., :3] += (grao + manchas * 34)[..., None]
    yy = np.arange(H)[:, None]
    sujo = np.clip((yy - (GROUND - 260)) / 260, 0, 1) * 0.22
    escorrido = gaussian_filter(rng.random((1, W)), (0, 3), mode="wrap")
    escorrido = np.clip((escorrido - 0.5) * 4, 0, 1) * 0.0
    arr[..., :3] *= (1 - sujo - escorrido)[..., None]
    # luz da manha vindo da esquerda: sombra na lateral direita de cada predio
    for x0, bw, top in tops:
        grad = np.linspace(1.06, 0.9, bw)
        arr[top - 30:GROUND + 1, x0:x0 + bw, :3] *= grad[None, :, None]
        arr[top + 22:GROUND, x0:x0 + 8, :3] *= 0.8   # sombra de contato entre predios
    # oclusao sob a cornija
    for x0, bw, top in tops:
        for i in range(18):
            arr[top + 22 + i, x0:x0 + bw, :3] *= 0.78 + 0.22 * i / 18
    # becos: paredes laterais na sombra e o chao do beco subindo para o fundo (escadinhas)
    for gx, gw in gaps:
        for k in range(26):
            f = 0.45 + 0.55 * k / 26
            if gx - 1 - k >= 0:
                arr[:GROUND, gx - 1 - k, :3] *= f
            if gx + gw + k < W:
                arr[:GROUND, gx + gw + k, :3] *= f
    arr[~alpha] = 0
    out = to_img(arr)
    if beco_chao:
        dd = ImageDraw.Draw(out)
        prof = int(60 / escala)      # o chao do beco sobe ate a base das camadas de tras
        for gx, gw in gaps:
            for k in range(prof):
                t = k / prof
                y = GROUND - k
                inset = int(gw * 0.18 * t)
                c = int(200 - 50 * t)
                dd.line([gx + inset, y, gx + gw - inset, y], fill=(c, c - 6, c - 16, 255))
                if k % 9 == 0:   # degraus
                    dd.line([gx + inset, y, gx + gw - inset, y], fill=(c - 45, c - 50, c - 60, 255))
    if haze > 0:
        a2 = np.array(out).astype(float)
        hz = np.array([188, 200, 214])
        a2[..., :3] = a2[..., :3] * (1 - haze) + hz * haze
        out = to_img(a2)
    if escala != 1.0:
        out = out.resize((W0, H0), Image.LANCZOS)
    out.save(OUT + nome)
    W, H, GROUND = W0, H0, G0


# ------------------------------------------------------------- CHAO
def celulas(h, w, ch, cw, seed, row_heights=None):
    """Mapa de pedras: id de celula, distancia a borda (rejunte)."""
    r = np.random.default_rng(seed)
    if row_heights is None:
        row_heights = [ch] * (h // ch + 2)
    ys = np.zeros(h, int); ry = np.zeros(h)
    y = 0; row = 0
    bounds = []
    while y < h:
        rh = int(row_heights[min(row, len(row_heights) - 1)])
        bounds.append((y, rh))
        ys[y:y + rh] = row
        ry[y:y + rh] = (np.arange(min(rh, h - y))) / rh
        y += rh; row += 1
    nrows = row
    off = r.random(nrows)
    cwr = np.array([cw * (bounds[i][1] / ch) for i in range(nrows)])
    xs = np.arange(w)[None, :]
    colf = (xs / cwr[ys][:, None]) + off[ys][:, None]
    col = np.floor(colf).astype(int)
    fx = colf - col
    fy = ry[:, None]
    edge = np.minimum(np.minimum(fx, 1 - fx) * cwr[ys][:, None], np.minimum(fy, 1 - fy) * np.array([b[1] for b in bounds])[ys][:, None])
    cid = ys[:, None] * 100000 + col
    return cid, edge, ys


def chao():
    arr = np.zeros((H, W, 4))
    # ---- calcada portuguesa (GROUND .. 770)
    y0, y1 = GROUND, 772
    hh = y1 - y0
    cid, edge, _ = celulas(hh, W, 11, 11, 31)
    rnd = np.random.default_rng(5).random(cid.max() + 1) if False else None
    h_ = (cid * 2654435761 % 1000) / 1000.0
    # padrao de ondas (periodo divide W -> tileavel)
    xs = np.arange(W)[None, :]
    ys = np.arange(hh)[:, None]
    onda = hh * 0.5 + 22 * np.sin(2 * math.pi * xs / 256)
    preto = (np.abs(ys - onda) < 13) & ~(np.abs(ys - onda) < 6)
    cor = np.where(preto[..., None], np.array([55, 55, 58]), np.array([226, 222, 212]))
    cor = cor + ((h_ - 0.5) * 26)[..., None]
    rej = np.clip(edge / 2.2, 0, 1)
    cor = cor * (0.55 + 0.45 * rej)[..., None] * (1 + 0.10 * np.clip(edge / 4, 0, 1) - 0.04 * ((cid * 97) % 5))[..., None]
    arr[y0:y1, :, :3] = cor
    # lancil (meio-fio)
    arr[y1:y1 + 16, :, :3] = np.array([200, 196, 186])
    arr[y1 + 12:y1 + 22, :, :3] = np.array([120, 116, 110])
    # ---- rua em paralelepipedo com perspectiva
    r0 = y1 + 22
    rh = H - r0
    heights = [14 + i * 1.6 for i in range(60)]
    cid2, edge2, rows = celulas(rh, W, 14, 20, 41, heights)
    h2 = (cid2 * 2246822519 % 1000) / 1000.0
    base = np.array([118, 112, 106])
    cor2 = base + ((h2 - 0.5) * 40)[..., None]
    cor2 = cor2 + (soft_noise(rh, W, 4, 51)[..., None] - 0.5) * 18
    rej2 = np.clip(edge2 / 2.5, 0, 1)
    brilho = np.clip(1 - np.abs(edge2 - 4) / 4, 0, 1) * 0.12   # reflexo no topo das pedras
    # volume: cada pedra mais clara em cima, mais escura embaixo (luz do ceu)
    rows_h = np.array([int(v) for v in heights])
    vol = np.clip(edge2 / 5, 0, 1)
    lum = ((cid2 * 7919 % 13) - 6) * 2.5
    quente = ((cid2 * 104729 % 9) - 4) * 0.8
    tint = np.stack([lum + quente, lum, lum - quente], -1)
    cor2 = (cor2 + tint) * (0.40 + 0.60 * rej2)[..., None] * (0.85 + 0.25 * vol)[..., None] * (1 + brilho)[..., None]
    arr[r0:H, :, :3] = cor2
    # carris do eletrico
    for ry in (r0 + 120, r0 + 205):
        arr[ry - 3:ry + 7, :, :3] = np.array([70, 68, 66])
        arr[ry - 3:ry, :, :3] = np.array([175, 172, 168])
        arr[ry + 1:ry + 4, :, :3] = np.array([40, 38, 36])
    # sombra dos predios projetada sobre a calcada
    yy = np.arange(H)[:, None]
    sombra = np.clip(1 - (yy - GROUND) / 60, 0, 1) * 0.35
    sombra[:GROUND] = 0
    arr[..., :3] *= (1 - sombra)[..., None]
    # escurecer levemente o fundo da tela (vinheta de chao)
    arr[..., :3] *= (1 - np.clip((yy - 900) / 600, 0, 0.18))[..., None]
    arr[GROUND:, :, 3] = 255
    to_img(arr).save(OUT + "4_chao.png")


# ------------------------------------------------------------- FRENTE
def frente():
    """Postes e candeeiros de ferro (camada da frente, mais rapida)."""
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for px in (300, 1324):
        base = 790
        d.rectangle([px - 10, base - 16, px + 10, base + 4], fill=(30, 32, 30, 255))
        d.rectangle([px - 4, 300, px + 4, base - 16], fill=(34, 36, 34, 255))
        d.line([px - 2, 300, px - 2, base - 16], fill=(80, 84, 80, 255), width=2)
        d.arc([px - 2, 270, px + 60, 330], 180, 270, fill=(34, 36, 34, 255), width=6)
        lx = px + 58
        d.polygon([(lx - 16, 300), (lx + 16, 300), (lx + 11, 345), (lx - 11, 345)], fill=(40, 42, 40, 255))
        d.polygon([(lx - 12, 304), (lx + 12, 304), (lx + 8, 340), (lx - 8, 340)], fill=(235, 220, 170, 255))
        d.polygon([(lx - 20, 300), (lx + 20, 300), (lx, 284)], fill=(34, 36, 34, 255))
    img.save(OUT + "5_frente_postes.png")


ceu(); fundo()
# camadas de predios para o parallax (de tras para frente): longe, meio e a fachada da rua
predios("2b_predios_longe.png", escala=0.42, base=560, becos=(3,), top_rng=(60, 300), seed=31, haze=0.5, beco_chao=False)
predios("2c_predios_meio.png", escala=0.66, base=600, becos=(2, 6), top_rng=(110, 380), seed=19, haze=0.25, beco_chao=False)
predios("3_predios.png", escala=1.0, base=GROUND, becos=(1, 4), top_rng=(170, 330), seed=7, baixos=(3, 6))
chao(); frente()

# preview composto (1920x1080, como no celular deitado)
comp = Image.new("RGBA", (W, H))
for f in ["1_ceu", "2_colina_fundo", "3_predios", "4_chao", "5_frente_postes"]:
    comp = Image.alpha_composite(comp, Image.open(OUT + f + ".png"))
comp.crop((0, 0, 1920, 1080)).convert("RGB").save(OUT + "preview.jpg", quality=90)
print("ok")

# imagens comprimidas precisam de largura/altura multiplas de 4 (senao somem no navegador)
exec(open("/home/claude/briga/ajustar_multiplo4.py").read())
