# Dibuja el tren local que llega al pueblo y los niños de la escuela.
# Uso: python tren.py  (desde esta carpeta)
import numpy as np
from PIL import Image, ImageDraw

OBJETOS = "../../assets/sprites/objetos/"
PERSONAJES = "../../assets/sprites/personajes/"


def c(h):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255)


def vagon(d, x0, frente_izq, frente_der):
    crema = c("#f2ead8")
    crema2 = c("#d8ceb8")
    borde = c("#4a4640")
    vidrio = c("#3a4a62")
    brillo = c("#8aa6c4")
    verde = c("#2f8a5a")
    naranja = c("#e07a2a")
    gris = c("#b8bcc6")
    oscuro = c("#2a2a30")
    ancho = 96
    x1 = x0 + ancho - 1
    # techo
    d.rectangle([x0 + 2, 4, x1 - 2, 9], fill=gris, outline=borde)
    d.rectangle([x0 + 36, 1, x0 + 58, 4], fill=c("#9aa0ac"), outline=borde)
    # cuerpo
    d.rectangle([x0, 9, x1, 33], fill=crema, outline=borde)
    d.line([(x0 + 1, 31), (x1 - 1, 31)], fill=crema2)
    d.rectangle([x0 + 1, 22, x1 - 1, 25], fill=verde)
    d.line([(x0 + 1, 26), (x1 - 1, 26)], fill=naranja)
    # puertas
    for px in [x0 + 14, x0 + 74]:
        d.rectangle([px, 11, px + 9, 32], fill=c("#e6dcc4"), outline=borde)
        d.line([(px + 4, 11), (px + 4, 32)], fill=borde)
        d.rectangle([px + 1, 13, px + 3, 18], fill=vidrio)
        d.rectangle([px + 5, 13, px + 8, 18], fill=vidrio)
    # ventanas
    for wx in [x0 + 27, x0 + 38, x0 + 49, x0 + 60]:
        d.rectangle([wx, 12, wx + 8, 19], fill=vidrio, outline=borde)
        d.line([(wx + 1, 13), (wx + 3, 13)], fill=brillo)
    # frentes con luces
    if frente_izq:
        d.rectangle([x0, 9, x0 + 9, 33], fill=crema, outline=borde)
        d.rectangle([x0 + 2, 12, x0 + 8, 19], fill=vidrio, outline=borde)
        d.rectangle([x0 + 1, 22, x0 + 9, 25], fill=verde)
        d.rectangle([x0 + 2, 28, x0 + 3, 29], fill=c("#fff2a0"))
    if frente_der:
        d.rectangle([x1 - 9, 9, x1, 33], fill=crema, outline=borde)
        d.rectangle([x1 - 8, 12, x1 - 2, 19], fill=vidrio, outline=borde)
        d.rectangle([x1 - 9, 22, x1 - 1, 25], fill=verde)
        d.rectangle([x1 - 3, 28, x1 - 2, 29], fill=c("#d84a3a"))
    # bajos y ruedas
    d.rectangle([x0 + 4, 34, x1 - 4, 36], fill=oscuro)
    for rx in [x0 + 12, x0 + 22, x1 - 22, x1 - 12]:
        d.ellipse([rx - 3, 33, rx + 3, 39], fill=c("#3a3a42"), outline=oscuro)
        d.point([(rx, 36)], fill=c("#8a8a96"))


def tren():
    im = Image.new("RGBA", (194, 40))
    d = ImageDraw.Draw(im)
    vagon(d, 0, True, False)
    vagon(d, 98, False, True)
    d.rectangle([95, 20, 99, 28], fill=c("#3a3a42"))
    return im


def teñir(nombre, color):
    a = np.array(Image.open(PERSONAJES + nombre + ".png").convert("RGBA")).astype(float)
    col = [int(color[i:i + 2], 16) for i in (1, 3, 5)]
    a[..., :3] *= np.array(col) / 255.0
    return Image.fromarray(a.astype(np.uint8))


FILAS = list(range(1, 16)) + [16, 18, 20, 22, 23, 25, 27, 29, 30]


def nino(piel, pelo, peinado, ropa, estilo, pantalon):
    capas = [("jugador_piel", piel), ("jugador_base", "#ffffff")]
    if estilo in (0, 1, 5):
        capas.append(("jugador_pantalon", pantalon))
    capas.append(("jugador_ropa_" + str(estilo), ropa))
    capas.append(("jugador_pelo_" + str(peinado), pelo))
    junto = Image.new("RGBA", (80, 128))
    for nombre, color in capas:
        junto.alpha_composite(teñir(nombre, color))
    a = np.array(junto)
    salida = np.zeros((96, 80, 4), np.uint8)
    for fila in range(4):
        for i, y in enumerate(FILAS):
            salida[fila * 24 + i] = a[fila * 32 + y]
    return Image.fromarray(salida, "RGBA")


if __name__ == "__main__":
    tren().save(OBJETOS + "tren_local.png")
    nino("#f6d8c0", "#3a2820", 5, "#d84a5a", 3, "#3d4a6b").save(PERSONAJES + "nino_1.png")
    nino("#e8b990", "#1e1a1a", 0, "#4a9a5a", 0, "#2a3a5a").save(PERSONAJES + "nino_2.png")
    nino("#f2c9a0", "#5a3a24", 6, "#e8c04a", 1, "#3d4a6b").save(PERSONAJES + "nino_3.png")
    nino("#d8a478", "#2a2224", 4, "#e07a3a", 0, "#2a2a32").save(PERSONAJES + "nino_4.png")
    print("listo")
