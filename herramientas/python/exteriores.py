# Detalles para las calles del pueblo: banderines, macetas, ropa tendida, jardineras y basureros.
# Dibuja los objetos y los agrega a pueblo.tscn (solo los que todavia no estan).
# Uso: python exteriores.py  (desde esta carpeta)
import re
from PIL import Image, ImageDraw, ImageFont

OBJETOS = "../../assets/sprites/objetos/"
ESCENA = "../../escenas/mapas/pueblo.tscn"
LETRA = ImageFont.truetype("/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc", 9, index=0)


def c(h, a=255):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def nobori(tela, letras, color_letra="#ffffff"):
    img = Image.new("RGBA", (14, 46))
    d = ImageDraw.Draw(img)
    d.rectangle((1, 0, 2, 45), fill=c("#8a8e96"))
    d.rectangle((3, 2, 13, 3), fill=c("#8a8e96"))
    d.rectangle((3, 4, 13, 38), fill=c(tela))
    d.line((13, 4, 13, 38), fill=tuple(int(v * 0.75) for v in c(tela)[:3]) + (255,))
    for y in range(6, 38, 4):
        d.point((3, y), fill=c("#f4f4f0"))
    d.fontmode = "1"
    for i, ch in enumerate(letras):
        d.text((4, 3 + i * 11), ch, font=LETRA, fill=c(color_letra))
    d.rectangle((0, 43, 4, 45), fill=c("#5a5a60"))
    return img


def macetas_puerta():
    img = Image.new("RGBA", (24, 16))
    d = ImageDraw.Draw(img)
    for x, flor in [(1, "#e85a8a"), (13, "#f4e060")]:
        d.polygon([(x, 8), (x + 9, 8), (x + 8, 15), (x + 1, 15)], fill=c("#b8643a"))
        d.line((x, 8, x + 9, 8), fill=c("#8a4a2a"))
        d.ellipse((x, 1, x + 9, 9), fill=c("#4e9a46"))
        for dx, dy in [(2, 3), (6, 2), (4, 5)]:
            d.point((x + dx, dy), fill=c(flor))
    return img


def tendedero():
    img = Image.new("RGBA", (44, 36))
    d = ImageDraw.Draw(img)
    for x in [2, 40]:
        d.rectangle((x, 4, x + 1, 35), fill=c("#8a8e96"))
    d.line((2, 6, 41, 6), fill=c("#c8c8d0"))
    ropa = [("#f4f4f0", 6, 12), ("#5a8ac8", 13, 16), ("#e85a6a", 21, 10), ("#f4e060", 27, 12), ("#7ac06a", 33, 10)]
    for col, x, largo in ropa:
        d.rectangle((x, 7, x + 5, 7 + largo), fill=c(col))
        d.line((x + 5, 7, x + 5, 7 + largo), fill=tuple(int(v * 0.8) for v in c(col)[:3]) + (255,))
        d.point((x + 1, 6), fill=c("#d8a040"))
        d.point((x + 4, 6), fill=c("#d8a040"))
    return img


def jardinera():
    img = Image.new("RGBA", (40, 16))
    d = ImageDraw.Draw(img)
    d.rectangle((1, 8, 38, 15), fill=c("#9a6a40"))
    d.line((1, 8, 38, 8), fill=c("#c8945a"))
    d.line((1, 15, 38, 15), fill=c("#6a4428"))
    for x in range(3, 37, 4):
        d.ellipse((x - 2, 3 + (x % 3), x + 2, 9), fill=c("#4e9a46"))
        d.point((x, 4 + (x % 3)), fill=c(["#e85a8a", "#f4e060", "#f8f8f8", "#a85ae8", "#f08a3a"][(x // 4) % 5]))
    return img


def basureros():
    img = Image.new("RGBA", (26, 20))
    d = ImageDraw.Draw(img)
    for x, col in [(1, "#3a8a4a"), (9, "#3a6ac8"), (17, "#e8c040")]:
        d.rectangle((x, 5, x + 7, 18), fill=c(col))
        d.rectangle((x - 1, 3, x + 8, 5), fill=tuple(int(v * 0.7) for v in c(col)[:3]) + (255,))
        d.rectangle((x + 2, 9, x + 5, 10), fill=c("#f4f4f0"))
    return img


def regadera_y_cubo():
    img = Image.new("RGBA", (22, 14))
    d = ImageDraw.Draw(img)
    d.rectangle((2, 5, 10, 13), fill=c("#5a9ac8"))
    d.line((10, 7, 15, 3), fill=c("#5a9ac8"))
    d.arc((3, 1, 9, 9), 180, 360, fill=c("#3a6a98"))
    d.polygon([(13, 6), (20, 6), (19, 13), (14, 13)], fill=c("#c8c8d0"))
    d.line((13, 6, 20, 6), fill=c("#8a8a90"))
    return img


# [textura, x, y, colisiones [[cx, cy, ancho, alto], ...]]
COSAS = [
    ["nobori_konbini", 162, 260, [[0, -2, 4, 4]]],
    ["basureros", 344, 262, [[0, -3, 22, 6]]],
    ["regadera", 448, 264, []],
    ["jardinera", 130, 92, [[0, -3, 36, 6]]],
    ["jardinera", 320, 92, [[0, -3, 36, 6]]],
    ["nobori_ropa", 662, 262, [[0, -2, 4, 4]]],
    ["macetas_puerta", 760, 264, [[0, -3, 22, 6]]],
    ["macetas_puerta", 436, 724, [[0, -3, 22, 6]]],
    ["macetas_puerta", 500, 724, [[0, -3, 22, 6]]],
    ["jardinera", 636, 756, [[0, -3, 36, 6]]],
    ["nobori_matsuri", 120, 474, [[0, -2, 4, 4]]],
    ["nobori_matsuri", 414, 474, [[0, -2, 4, 4]]],
    ["basureros", 410, 590, [[0, -3, 22, 6]]],
    ["tendedero", 720, 334, [[-18, -2, 4, 4], [20, -2, 4, 4]]],
]


def agregar():
    texto = open(ESCENA, encoding="utf-8").read()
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
    for t, x, y, cols in COSAS:
        nombre = "%s_%d_%d" % (t, x, y)
        if ('name="' + nombre + '"') in texto:
            continue
        if t not in texturas:
            texturas[t] = str(siguiente) + "_r"
            siguiente += 1
            externos += '[ext_resource type="Texture2D" path="res://assets/sprites/objetos/%s.png" id="%s"]\n' % (t, texturas[t])
        alto = Image.open(OBJETOS + t + ".png").height
        nodos += '[node name="%s" type="Sprite2D" parent="Objetos"]\nposition = Vector2(%.1f, %.1f)\ntexture = ExtResource("%s")\noffset = Vector2(0.0, %.1f)\n\n' % (nombre, x, y, texturas[t], -alto / 2 + 2)
        if cols:
            nodos += '[node name="Colision" type="StaticBody2D" parent="Objetos/%s"]\n\n' % nombre
        for k, f in enumerate(cols):
            tam = (float(f[2]), float(f[3]))
            if tam not in formas:
                formas[tam] = "RectangleShape2D_%d" % numero_forma
                numero_forma += 1
                subs += '[sub_resource type="RectangleShape2D" id="%s"]\nsize = Vector2(%.1f, %.1f)\n\n' % (formas[tam], tam[0], tam[1])
            nodos += '[node name="Forma%s" type="CollisionShape2D" parent="Objetos/%s/Colision"]\nposition = Vector2(%.1f, %.1f)\nshape = SubResource("%s")\n\n' % ("" if k == 0 else str(k + 1), nombre, f[0], f[1], formas[tam])
    if nodos == "":
        print("ya estaban todos")
        return
    primera_sub = texto.index("[sub_resource")
    texto = texto[:primera_sub] + externos + "\n" + subs + texto[primera_sub:]
    fin_objetos = buscar_fin_objetos(texto)
    texto = texto[:fin_objetos] + nodos + texto[fin_objetos:]
    pasos = len(re.findall(r"^\[ext_resource", texto, re.M)) + len(re.findall(r"^\[sub_resource", texto, re.M)) + 1
    texto = re.sub(r"load_steps=\d+", "load_steps=%d" % pasos, texto, count=1)
    open(ESCENA, "w", encoding="utf-8").write(texto)
    print("listo")


def buscar_fin_objetos(texto):
    # despues del ultimo nodo que cuelga de Objetos
    ultimo = 0
    for m in re.finditer(r'^\[node [^\n]*parent="Objetos[/"]', texto, re.M):
        ultimo = m.start()
    siguiente = texto.find("\n[node", ultimo + 1)
    while siguiente != -1 and 'parent="Objetos' in texto[siguiente:texto.find("\n", siguiente + 1)]:
        siguiente = texto.find("\n[node", siguiente + 1)
    if siguiente == -1:
        return len(texto)
    return siguiente + 1


if __name__ == "__main__":
    nobori("#d83a3a", ["セ", "ー", "ル"]).save(OBJETOS + "nobori_konbini.png")
    nobori("#3a6ac8", ["ふ", "く", "や"]).save(OBJETOS + "nobori_ropa.png")
    nobori("#f4f0e8", ["ま", "つ", "り"], "#c83a32").save(OBJETOS + "nobori_matsuri.png")
    macetas_puerta().save(OBJETOS + "macetas_puerta.png")
    tendedero().save(OBJETOS + "tendedero.png")
    jardinera().save(OBJETOS + "jardinera.png")
    basureros().save(OBJETOS + "basureros.png")
    regadera_y_cubo().save(OBJETOS + "regadera.png")
    agregar()
