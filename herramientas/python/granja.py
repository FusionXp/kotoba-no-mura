# Granja mas grande: pone el mapa viejo en el centro de un mapa nuevo, arregla el caminito de la casa,
# dibuja las cosas nuevas y mueve todo en granja.tscn.
# Uso: python granja.py original.png  (desde esta carpeta, una sola vez)
import re
import sys
import numpy as np
from PIL import Image, ImageDraw

MAPAS = "../../assets/sprites/mapas/"
OBJETOS = "../../assets/sprites/objetos/"
ESCENA = "../../escenas/mapas/granja.tscn"
DX, DY = 80, 64
AN, AL = 640, 448
rng = np.random.default_rng(5)


def c(h, a=255):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def es_pasto(parche):
    a = np.array(parche.convert("RGB")).astype(int)
    verde = (a[..., 1] > a[..., 0] + 40) & (a[..., 1] > a[..., 2] + 60)
    return verde.mean() > 0.97


def parches_de_pasto(viejo):
    parches = []
    for y in range(0, viejo.height - 16, 8):
        for x in range(0, viejo.width - 16, 8):
            p = viejo.crop((x, y, x + 16, y + 16))
            if es_pasto(p):
                parches.append(p)
    return parches


def arreglar_caminito(img):
    for y in range(155, 180):
        for x in range(318, 343):
            img.putpixel((x, y), img.getpixel((x - 40, y)))
    borde = img.getpixel((300, 156))
    for y in range(126, 156):
        for x in range(320, 341):
            img.putpixel((x, y), img.getpixel((x - 40, 160 + (y % 14))))
        img.putpixel((319, y), borde)
        img.putpixel((341, y), borde)


def fondo(viejo):
    parches = parches_de_pasto(viejo)
    img = Image.new("RGBA", (AN, AL))
    for y in range(0, AL, 16):
        for x in range(0, AN, 16):
            img.paste(parches[int(rng.integers(0, len(parches)))], (x, y))
    for i in range(6000):
        p = parches[int(rng.integers(0, len(parches)))].crop((4, 4, 12, 12))
        img.paste(p, (int(rng.integers(-4, AN)), int(rng.integers(-4, AL))))
    d = ImageDraw.Draw(img)
    for i in range(120):
        x, y = int(rng.integers(0, AN)), int(rng.integers(0, AL))
        d.point((x, y), fill=c(["#f4e060", "#f8f8f8", "#e88ac0", "#a88ae8"][i % 4]))
    viejo2 = viejo.copy()
    arreglar_caminito(viejo2)
    img.paste(viejo2, (DX, DY))
    camino = viejo2.crop((0, 150, 40, 184))
    for x in range(0, DX, 40):
        img.paste(camino, (x, DY + 150))
    for x in range(DX + 480, AN, 40):
        img.paste(camino.crop((0, 0, min(40, AN - x), 34)), (x, DY + 150))
    d = ImageDraw.Draw(img)
    tierra = c("#8a6a44")
    for fila in range(4):
        y0 = DY + 330 + fila * 12
        d.rectangle((DX + 10, y0, DX + 150, y0 + 7), fill=tierra)
        d.line((DX + 10, y0, DX + 150, y0), fill=c("#6a4e30"))
    for fila in range(3):
        y0 = 18 + fila * 12
        d.rectangle((520, y0, 620, y0 + 7), fill=tierra)
        d.line((520, y0, 620, y0), fill=c("#6a4e30"))
    return img


# ---------------- cosas nuevas ----------------

def valla():
    img = Image.new("RGBA", (48, 14))
    d = ImageDraw.Draw(img)
    madera = c("#c89a5a")
    for x in [1, 16, 31, 45]:
        d.rectangle((x, 0, x + 2, 13), fill=madera)
        d.line((x + 2, 0, x + 2, 13), fill=c("#8a643a"))
        d.point((x + 1, 0), fill=c("#e8c08a"))
    for y in [3, 8]:
        d.rectangle((0, y, 47, y + 2), fill=madera)
        d.line((0, y + 2, 47, y + 2), fill=c("#8a643a"))
        d.line((0, y, 47, y), fill=c("#e8c08a"))
    return img


def gallinero():
    img = Image.new("RGBA", (64, 52))
    d = ImageDraw.Draw(img)
    d.polygon([(2, 20), (32, 4), (62, 20)], fill=c("#a83a2a"))
    d.line((2, 20, 32, 4), fill=c("#c85a4a"))
    d.line((32, 4, 62, 20), fill=c("#7a2a1e"))
    d.rectangle((6, 20, 58, 48), fill=c("#e8d0a0"))
    for x in range(8, 58, 5):
        d.line((x, 21, x, 48), fill=c("#d4b886"))
    d.rectangle((26, 30, 38, 48), fill=c("#5a3a22"))
    d.line((26, 44, 38, 30), fill=c("#3a2412"))
    d.rectangle((10, 26, 20, 34), fill=c("#5a3a22"))
    d.rectangle((11, 27, 19, 33), fill=c("#f8e08a"))
    d.polygon([(26, 48), (32, 51), (38, 48)], fill=c("#b8905a"))
    d.rectangle((44, 26, 54, 34), fill=c("#5a3a22"))
    d.rectangle((45, 27, 53, 33), fill=c("#f8e08a"))
    d.line((4, 48, 60, 48), fill=c("#8a6a44"))
    return img


def invernadero():
    img = Image.new("RGBA", (84, 56))
    d = ImageDraw.Draw(img)
    d.pieslice((2, 2, 81, 50), 180, 360, fill=c("#c8e8e0"))
    d.rectangle((2, 26, 81, 52), fill=c("#c8e8e0"))
    for x in range(8, 80, 10):
        d.line((x, 26, x, 52), fill=c("#f4f8f8"))
    for y in [10, 20, 30, 40]:
        d.line((2, y + 6, 81, y + 6), fill=c("#a8d0c8"))
    for x in range(6, 78, 7):
        d.ellipse((x, 42, x + 5, 48), fill=c("#4e9a46"))
        d.point((x + 2, 43), fill=c("#e83a3a"))
    d.rectangle((36, 32, 48, 52), fill=c("#8ab8b0"))
    d.line((42, 32, 42, 52), fill=c("#f4f8f8"))
    d.arc((2, 2, 81, 50), 180, 360, fill=c("#7a9a94"))
    d.line((2, 26, 2, 52), fill=c("#7a9a94"))
    d.line((81, 26, 81, 52), fill=c("#7a9a94"))
    d.line((2, 52, 81, 52), fill=c("#5a7a74"))
    d.line((10, 8, 22, 4), fill=c("#ffffff"))
    return img


def colmena():
    img = Image.new("RGBA", (16, 22))
    d = ImageDraw.Draw(img)
    d.rectangle((1, 6, 14, 18), fill=c("#f4d890"))
    for y in [9, 13]:
        d.line((1, y, 14, y), fill=c("#c8a860"))
    d.rectangle((0, 3, 15, 6), fill=c("#c89a5a"))
    d.rectangle((6, 15, 9, 16), fill=c("#3a2a1a"))
    d.rectangle((2, 19, 3, 21), fill=c("#6a4a2a"))
    d.rectangle((12, 19, 13, 21), fill=c("#6a4a2a"))
    for x, y in [(12, 0), (3, 1)]:
        d.point((x, y), fill=c("#f4c020"))
    return img


def carretilla():
    img = Image.new("RGBA", (26, 18))
    d = ImageDraw.Draw(img)
    d.polygon([(2, 4), (20, 4), (18, 12), (5, 12)], fill=c("#5a8ac8"))
    d.line((2, 4, 20, 4), fill=c("#8ab8e8"))
    d.ellipse((6, 1, 16, 6), fill=c("#8a6a44"))
    d.ellipse((2, 11, 8, 17), fill=c("#2a2a2a"))
    d.point((5, 14), fill=c("#8a8a8a"))
    d.line((18, 10, 25, 14), fill=c("#8a643a"))
    d.line((18, 12, 23, 17), fill=c("#5a5a60"))
    return img


def lena():
    img = Image.new("RGBA", (32, 20))
    d = ImageDraw.Draw(img)
    for fila, (y, x0) in enumerate([(10, 1), (10, 11), (10, 21), (4, 6), (4, 16)]):
        d.ellipse((x0, y, x0 + 9, y + 9), fill=c("#8a5a34"))
        d.ellipse((x0 + 2, y + 2, x0 + 7, y + 7), fill=c("#e8c08a"))
        d.point((x0 + 4, y + 4), fill=c("#a8784a"))
    return img


def girasoles():
    img = Image.new("RGBA", (34, 34))
    d = ImageDraw.Draw(img)
    for x, y in [(5, 6), (16, 2), (27, 7), (10, 14), (23, 15)]:
        d.line((x, y + 4, x, 33), fill=c("#4e8a3a"))
        d.ellipse((x - 3, y + 10, x, y + 13), fill=c("#5aa046"))
        d.ellipse((x - 4, y - 4, x + 4, y + 4), fill=c("#f4c020"))
        d.ellipse((x - 2, y - 2, x + 2, y + 2), fill=c("#6a4020"))
    return img


# ---------------- mover todo en la escena ----------------

NUEVOS = [
    ["gallinero", 600, 120, [[0, -10, 56, 20]]],
    ["invernadero", 280, 430, [[0, -12, 80, 24]]],
    ["colmena", 24, 120, [[0, -2, 12, 4]]],
    ["colmena", 44, 128, [[0, -2, 12, 4]]],
    ["lena", 40, 166, [[0, -3, 28, 6]]],
    ["carretilla", 66, 268, [[0, -2, 18, 4]]],
    ["girasoles", 30, 330, []],
    ["girasoles", 60, 346, []],
    ["girasoles", 30, 372, []],
    ["kaki", 22, 200, [[0, -3, 8, 6]]],
    ["kaki", 40, 300, [[0, -3, 8, 6]]],
    ["kaki", 610, 300, [[0, -3, 8, 6]]],
    ["arbol", 60, 30, [[0, -3, 8, 6]]],
    ["arbol", 200, 26, [[0, -3, 8, 6]]],
    ["arbol", 360, 24, [[0, -3, 8, 6]]],
    ["arbol", 480, 30, [[0, -3, 8, 6]]],
    ["arbol", 620, 420, [[0, -3, 8, 6]]],
    ["arbol", 470, 436, [[0, -3, 8, 6]]],
    ["arbol", 40, 430, [[0, -3, 8, 6]]],
    ["flores", 520, 380, []],
    ["flores", 400, 420, []],
    ["flores", 20, 60, []],
]
for x in [552, 600]:
    NUEVOS.append(["valla", x, 168, [[0, -3, 48, 6]]])


def mover_escena():
    texto = open(ESCENA, encoding="utf-8").read()
    bloques = texto.split("\n\n")
    salida = []
    for b in bloques:
        if b.startswith("[node") and 'parent="Escenario"]' in b.split("\n")[0]:
            m = re.search(r"position = Vector2\(([-\d.]+), ([-\d.]+)\)", b)
            x = float(m.group(1)) + DX
            y = float(m.group(2)) + DY
            b = b.replace(m.group(0), "position = Vector2(%.1f, %.1f)" % (x, y))
            viejo = re.search(r'name="([a-z_]+?)_(\d+)_(\d+)"', b)
            if viejo:
                nuevo = '%s_%d_%d' % (viejo.group(1), int(x), int(y))
                texto_viejo = viejo.group(1) + "_" + viejo.group(2) + "_" + viejo.group(3)
                b = b.replace('name="' + texto_viejo + '"', 'name="' + nuevo + '"')
                salida.append(("renombrar", texto_viejo, nuevo))
        salida.append(b)
    nombres = [s for s in salida if isinstance(s, tuple)]
    bloques = [s for s in salida if not isinstance(s, tuple)]
    texto = "\n\n".join(bloques)
    for _, viejo, nuevo in nombres:
        texto = texto.replace('parent="Escenario/' + viejo + '"', 'parent="Escenario/' + nuevo + '"')
        texto = texto.replace('parent="Escenario/' + viejo + '/', 'parent="Escenario/' + nuevo + '/')
    ids = [int(n) for n in re.findall(r'id="(\d+)_r"', texto)]
    siguiente = max(ids) + 1
    texturas = {}
    for t in re.findall(r'path="res://assets/sprites/objetos/(\w+)\.png" id="(\d+_r)"', texto):
        texturas[t[0]] = t[1]
    formas = {}
    for f in re.findall(r'\[sub_resource type="RectangleShape2D" id="(RectangleShape2D_\d+)"\]\nsize = Vector2\(([-\d.]+), ([-\d.]+)\)', texto):
        formas[(float(f[1]), float(f[2]))] = f[0]
    numero_forma = len(re.findall(r'id="RectangleShape2D_\d+"', texto)) + 1
    externos = ""
    subs = ""
    nodos = ""
    for t, x, y, cols in NUEVOS:
        if t not in texturas:
            texturas[t] = str(siguiente) + "_r"
            siguiente += 1
            externos += '[ext_resource type="Texture2D" path="res://assets/sprites/objetos/%s.png" id="%s"]\n' % (t, texturas[t])
        alto = Image.open(OBJETOS + t + ".png").height
        nombre = "%s_%d_%d" % (t, x, y)
        if ('name="' + nombre + '"') in texto:
            continue
        nodos += '[node name="%s" type="Sprite2D" parent="Escenario"]\nposition = Vector2(%.1f, %.1f)\ntexture = ExtResource("%s")\noffset = Vector2(0.0, %.1f)\n\n' % (nombre, x, y, texturas[t], -alto / 2 + 2)
        if cols:
            nodos += '[node name="Colision" type="StaticBody2D" parent="Escenario/%s"]\n\n' % nombre
        for k, f in enumerate(cols):
            tam = (float(f[2]), float(f[3]))
            if tam not in formas:
                formas[tam] = "RectangleShape2D_%d" % numero_forma
                numero_forma += 1
                subs += '[sub_resource type="RectangleShape2D" id="%s"]\nsize = Vector2(%.1f, %.1f)\n\n' % (formas[tam], tam[0], tam[1])
            nodos += '[node name="Forma%s" type="CollisionShape2D" parent="Escenario/%s/Colision"]\nposition = Vector2(%.1f, %.1f)\nshape = SubResource("%s")\n\n' % ("" if k == 0 else str(k + 1), nombre, f[0], f[1], formas[tam])
    primera_sub = texto.index("[sub_resource")
    texto = texto[:primera_sub] + externos + "\n" + subs + texto[primera_sub:]
    texto = texto.rstrip("\n") + "\n\n" + nodos
    pasos = len(re.findall(r"^\[ext_resource", texto, re.M)) + len(re.findall(r"^\[sub_resource", texto, re.M)) + 1
    texto = re.sub(r"load_steps=\d+", "load_steps=%d" % pasos, texto, count=1)
    open(ESCENA, "w", encoding="utf-8").write(texto.rstrip("\n") + "\n")


if __name__ == "__main__":
    viejo = Image.open(sys.argv[1]).convert("RGBA")
    fondo(viejo).save(MAPAS + "granja.png")
    valla().save(OBJETOS + "valla.png")
    gallinero().save(OBJETOS + "gallinero.png")
    invernadero().save(OBJETOS + "invernadero.png")
    colmena().save(OBJETOS + "colmena.png")
    carretilla().save(OBJETOS + "carretilla.png")
    lena().save(OBJETOS + "lena.png")
    girasoles().save(OBJETOS + "girasoles.png")
    mover_escena()
    print("listo")
