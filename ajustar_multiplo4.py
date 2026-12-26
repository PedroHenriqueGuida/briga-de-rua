"""Completa com transparente (a direita e embaixo) as imagens comprimidas (Basis) que nao tem
largura/altura multiplas de 4. A compressao para celular/navegador trabalha em blocos 4x4: sem isso,
o navegador nao mostra a imagem (ficava uma faixa preta). Rode depois dos geradores de arte.
O canto de cima a esquerda nao muda, entao nada muda de lugar no jogo."""
import glob
from PIL import Image

n = 0
for f in glob.glob("assets/**/*.png", recursive=True):
    try:
        modo = open(f + ".import").read().split("compress/mode=")[1][0]
    except FileNotFoundError:
        continue
    if modo != "4":
        continue
    im = Image.open(f)
    w, h = im.size
    w4, h4 = (w + 3) // 4 * 4, (h + 3) // 4 * 4
    if (w4, h4) != (w, h):
        novo = Image.new("RGBA", (w4, h4), (0, 0, 0, 0))
        novo.paste(im.convert("RGBA"), (0, 0))
        novo.save(f)
        n += 1
        print("ajustada", f, (w, h), "->", (w4, h4))
print(n, "imagens ajustadas")
