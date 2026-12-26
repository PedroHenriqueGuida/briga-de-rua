"""Monta as tiras dos jogadores a partir dos sprites fotografados (assets/fonte/<personagem>/).
Tem so walk (6), jump, shoot e fall; as outras animacoes reaproveitam esses quadros,
com versoes giradas/espelhadas geradas aqui uma vez (imagens prontas, nada desenhado no jogo).
Quando tiver mais fotos (soco, chute, apanhando...), e so trocar o quadro na tabela ANIMS."""
import json, os
import numpy as np
from PIL import Image
from scipy.ndimage import label

FONTE = "/home/claude/briga/assets/fonte/"
SRC = FONTE
OUT = "/home/claude/briga/assets/sprites/"
FW, FH = 320, 288
FOOT = (160, 278)
ALTURA = 250          # altura da pessoa dentro do quadro (igual aos outros personagens)


def limpa(im):
    """Remove pontinhos soltos do recorte (mantem so as partes grandes)."""
    a = np.array(im)
    mask = a[..., 3] > 40
    lab, n = label(mask)
    if n > 1:
        sizes = np.bincount(lab.ravel())
        sizes[0] = 0
        keep = sizes >= max(800, sizes.max() * 0.02)
        a[..., 3] = np.where(keep[lab], a[..., 3], 0)
    # o recorte das fotos deixou pernas meio transparentes: deixa mais solido
    al = a[..., 3].astype(float)
    a[..., 3] = np.where(al > 25, np.clip(al * 1.7, 0, 255), 0).astype(np.uint8)
    # um pouco mais de luz e contraste para combinar com o cenario
    rgb = a[..., :3].astype(float)
    rgb = (rgb - 128) * 1.12 + 128 + 14
    a[..., :3] = np.clip(rgb, 0, 255).astype(np.uint8)
    return Image.fromarray(a)


def carrega(nome):
    im = limpa(Image.open(SRC + nome + ".png").convert("RGBA"))
    return im.crop(im.getbbox())


def ancora(im):
    """Ponto dos pes: centro de massa na horizontal, ponto mais baixo na vertical."""
    a = np.array(im)[..., 3].astype(float)
    xs = np.arange(a.shape[1])
    cx = (a.sum(0) * xs).sum() / max(a.sum(), 1)
    return cx, im.height



K = 1.0


def quadro(nome, rot=0.0, espelho=False, dy=0, dx=0, sy=1.0):
    im = carrega(nome)
    if espelho:
        im = im.transpose(Image.FLIP_LEFT_RIGHT)
    im = im.resize((max(1, int(im.width * K)), max(1, int(im.height * K * sy))), Image.LANCZOS)
    cx, by = ancora(im)
    if rot:
        # gira em volta do quadril (meio do corpo) e recalcula a ancora
        big = Image.new("RGBA", (im.width * 3, im.height * 3))
        big.alpha_composite(im, (im.width, im.height))
        piv = (im.width + cx, im.height + im.height * 0.55)
        big = big.rotate(rot, resample=Image.BICUBIC, center=piv)
        bb = big.getbbox()
        im = big.crop(bb)
        cx = piv[0] - bb[0]
        by = im.height
    f = Image.new("RGBA", (FW, FH))
    f.alpha_composite(im, (int(FOOT[0] - cx + dx), int(FOOT[1] - by + dy)))
    return f


def anims(PARADO, GUARDA, SOCOS, LANCE, PULO, W, walk_fps):
    """Mesmo numero de quadros que o jogo espera em cada animacao (os golpes acertam num quadro certo).
    PARADO: em pe reto (para cair/levantar). GUARDA: parado de briga. SOCOS: [preparo, soco, soco esticado]."""
    S0, S1, S2 = SOCOS
    return {
        "idle": ([quadro(GUARDA), quadro(GUARDA, sy=0.985)], 3, True),
        "walk": ([quadro(n) for n in W], walk_fps, True),
        # o soco fica esticado por 3 quadros (antes era 1 so e quase nao dava para ver)
        "atk1": ([quadro(S0), quadro(S1), quadro(S2), quadro(S2), quadro(S0)], 16, False),
        "atk2": ([quadro(S0), quadro(S2, dx=8), quadro(S2, dx=8), quadro(S1), quadro(S0)], 16, False),
        "atk3": ([quadro(GUARDA), quadro(LANCE), quadro(LANCE), quadro(GUARDA)], 16, False),
        "jump": ([quadro(PULO), quadro(PULO)], 4, False),
        "jumpkick": ([quadro(LANCE, rot=-8)], 1, False),
        "flip": ([quadro(PULO, rot=-45 * i) for i in range(8)], 21, False),
        "grab": ([quadro(S2)], 1, True),
        "knee": ([quadro(S2), quadro(PULO), quadro(S2)], 14, False),
        "throw": ([quadro(S2), quadro(PULO, espelho=True), quadro(LANCE), quadro(GUARDA)], 12, False),
        "special": ([quadro(PULO), quadro(PULO, espelho=True), quadro(PULO), quadro(PULO, espelho=True)], 14, True),
        "cast": ([quadro(GUARDA), quadro(S0), quadro(S2), quadro(S2)], 12, False),
        "rkick": ([quadro(GUARDA), quadro(LANCE, espelho=True), quadro(LANCE), quadro(GUARDA)], 16, False),
        "bkick": ([quadro(GUARDA, espelho=True), quadro(LANCE, espelho=True), quadro(LANCE, rot=-10), quadro(GUARDA)], 16, False),
        "upper": ([quadro(GUARDA, sy=0.92), quadro(PULO), quadro(PULO), quadro(GUARDA)], 16, False),
        # tras-tras + soco: gira e solta a onda para tras com a perna (sem virar)
        "boom": ([quadro(GUARDA), quadro(GUARDA, espelho=True), quadro(LANCE), quadro(LANCE), quadro(GUARDA)], 14, False),
        # frente-frente + soco: abaixa, pega a pedra no chao e taca
        "stone": ([quadro(PARADO, sy=0.86, rot=-10), quadro(PARADO, sy=0.74, rot=-18), quadro(PARADO, sy=0.86, rot=-8),
                   quadro(S0), quadro(S2), quadro(S2)], 12, False),
        "hurt": ([quadro(PARADO, rot=14), quadro(PARADO, rot=7)], 10, False),
        "fall": ([quadro(PARADO, rot=40, dx=40), quadro(PARADO, rot=82, dy=6, dx=95)], 8, False),
        "down": ([quadro(PARADO, rot=90, dy=8, dx=100)], 1, True),
        "getup": ([quadro(PARADO, rot=45, dx=45), quadro(PARADO, rot=15, dx=10)], 6, False),
    }


def monta(prefixo, pasta, cfg):
    global SRC, K
    SRC = FONTE + pasta + "/"
    # todas as fotos de um personagem tem a mesma escala: usa a pose em pe como referencia
    K = ALTURA / carrega(cfg["PARADO"]).height
    meta_p = {}
    for a, (frames, fps, loop) in anims(**cfg).items():
        strip = Image.new("RGBA", (FW * len(frames), FH))
        for i, f in enumerate(frames):
            strip.alpha_composite(f, (i * FW, 0))
        fn = f"{prefixo}_{a}.png"
        strip.save(OUT + fn)
        meta_p[a] = dict(file=fn, frames=len(frames), fps=fps, loop=loop)
    return meta_p


PERSONAGENS = {
    # Pedro: so tem walk, jump, shoot e fall
    "pedro": dict(PARADO="walk/walk_04", GUARDA="walk/walk_04",
                  SOCOS=["walk/walk_04", "shoot/shoot_01", "shoot/shoot_01"],
                  LANCE="fall/fall_01", PULO="jump/jump_01",
                  W=[f"walk/walk_{i:02d}" for i in range(1, 7)], walk_fps=11),
    # Hundalto: tem 6 quadros de soco (guarda -> braco esticado) e 13 de andar
    "hundalto": dict(PARADO="walk/Hundalto_walk_07", GUARDA="attack/Hundalto_attack_01",
                     SOCOS=["attack/Hundalto_attack_03", "attack/Hundalto_attack_05", "attack/Hundalto_attack_06"],
                     LANCE="fall/fall_01_ok", PULO="jump/hundaltojump_01_ok",
                     W=[f"walk/Hundalto_walk_{i:02d}" for i in range(1, 14)], walk_fps=22),
}

meta = json.load(open(OUT + "sprites.json"))
for nome, cfg in PERSONAGENS.items():
    meta[nome] = monta(nome, nome, cfg)
json.dump(meta, open(OUT + "sprites.json", "w"), indent=1)
open("/home/claude/briga/scripts/sprite_data.gd", "w").write(
    "# Gerado por gerar_sprites.py / montar_sprites_fotos.py: quadros de cada animacao.\n"
    "# Para trocar por seus sprites: substitua os PNG e ajuste frames/fps aqui.\n"
    "extends RefCounted\n\nconst DATA := " + json.dumps(meta, indent=1) + "\n")

# folha para conferir
from PIL import Image as _I
for nome in PERSONAGENS:
    rows = [_I.open(OUT + m["file"]) for m in meta[nome].values()]
    Wm = max(r.width for r in rows)
    sheet = _I.new("RGBA", (Wm, sum(r.height for r in rows)), (90, 90, 90, 255))
    y = 0
    for r in rows:
        sheet.alpha_composite(r, (0, y)); y += r.height
    sheet.convert("RGB").resize((Wm // 3, sheet.height // 3)).save(f"/home/claude/{nome}_contato.jpg")
print("ok")

# quebra as tiras compridas em grade (celular nao mostra imagem larga demais)
import runpy
runpy.run_path("/home/claude/briga/reorganizar_tiras.py")

# imagens comprimidas precisam de largura/altura multiplas de 4 (senao somem no navegador)
exec(open("/home/claude/briga/ajustar_multiplo4.py").read())
