"""Celulares Android (e WebGL em aparelhos fracos) nao mostram imagens com mais de
2048-4096 pixels de largura: aparece um quadrado preto. Este script quebra toda tira
comprida em grade (varias linhas), no maximo 2048 de largura, e anota "cols" no sprite_data.
Rode depois de gerar_sprites.py e montar_sprites_fotos.py."""
import json
from PIL import Image

OUT = "/home/claude/briga/assets/sprites/"
MAXW = 2048


def regrade(file, n, fw, fh):
    im = Image.open(OUT + file)
    if im.width <= MAXW and im.height == fh:
        return n          # ja cabe numa linha
    cols = max(1, MAXW // fw)
    rows = -(-n // cols)
    g = Image.new("RGBA", (cols * fw, rows * fh))
    for i in range(n):
        src = im.crop((i * fw, 0, (i + 1) * fw, fh)) if im.height == fh else \
              im.crop(((i % cols) * fw, (i // cols) * fh, (i % cols + 1) * fw, (i // cols + 1) * fh))
        g.alpha_composite(src, ((i % cols) * fw, (i // cols) * fh))
    g.save(OUT + file)
    return cols


meta = json.load(open(OUT + "sprites.json"))
FW, FH = meta["frame_size"]
for nome, anims in meta.items():
    if nome in ("frame_size", "foot"):
        continue
    for a, m in anims.items():
        fw, fh = (m["w"], m["h"]) if nome == "fx" else (FW, FH)
        m["cols"] = regrade(m["file"], m["frames"], fw, fh)
json.dump(meta, open(OUT + "sprites.json", "w"), indent=1)
open("/home/claude/briga/scripts/sprite_data.gd", "w").write(
    "# Gerado por gerar_sprites.py / montar_sprites_fotos.py / reorganizar_tiras.py.\n"
    "# Cada animacao e uma grade de quadros (cols por linha, no maximo 2048 px de largura).\n"
    "extends RefCounted\n\nconst DATA := " + json.dumps(meta, indent=1) + "\n")
largas = [(n, a, m["cols"]) for n, an in meta.items() if n not in ("frame_size", "foot") for a, m in an.items() if m["cols"] < m["frames"]]
print("viraram grade:", largas)
