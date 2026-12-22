# Dibuja a Hige en el mapa (2 cuadros de 16x16, mueve la cola) y el icono del juego.
# Uso: python hige.py  (desde esta carpeta)
import numpy as np
from PIL import Image, ImageDraw

PERSONAJES = "../../assets/sprites/personajes/"
ASSETS = "../../assets/"

COLORES = {
    "k": (42, 34, 38), "g": (138, 140, 152), "d": (106, 108, 122), "l": (170, 172, 182),
    "w": (244, 240, 232), "s": (212, 206, 198), "e": (98, 178, 74), "p": (232, 160, 168),
    "n": (216, 122, 138), "r": (200, 58, 58), "y": (232, 192, 64),
}

HIGE_A = [
    "................",
    "...k......k.....",
    "..kpk....kpk....",
    "..kggkkkkggk....",
    ".kgdgdddgdggk...",
    ".kggggggggggk...",
    ".kgekgggkekgk...",
    ".kglwwnnwwlgk...",
    "..kwwwkkwwwk....",
    "..krrryrrrrk....",
    ".kggwwwwwwggk...",
    ".kggwwwwwwggk.k.",
    ".kgggwwwwgggkkgk",
    ".kgggggggggggkgk",
    ".kgwwgggggwwgkk.",
    "..kkkkkkkkkkkk..",
]
HIGE_B = [
    "................",
    "...k......k.....",
    "..kpk....kpk....",
    "..kggkkkkggk....",
    ".kgdgdddgdggk...",
    ".kggggggggggk...",
    ".kgekgggkekgk...",
    ".kglwwnnwwlgk...",
    "..kwwwkkwwwk....",
    "..krrryrrrrk....",
    ".kggwwwwwwggk...",
    ".kggwwwwwwggk...",
    ".kgggwwwwgggk...",
    ".kgggggggggggkkk",
    ".kgwwgggggwwgkgk",
    "..kkkkkkkkkkkkk.",
]


def pintar(filas):
    a = np.zeros((16, 16, 4), np.uint8)
    for y, fila in enumerate(filas):
        assert len(fila) == 16, (y, fila)
        for x, ch in enumerate(fila):
            if ch in COLORES:
                a[y, x] = list(COLORES[ch]) + [255]
    return Image.fromarray(a, "RGBA")


def hige_mapa():
    h = Image.new("RGBA", (32, 16))
    h.alpha_composite(pintar(HIGE_A), (0, 0))
    h.alpha_composite(pintar(HIGE_B), (16, 0))
    return h


# ---------------- icono ----------------

def icono():
    T = 64
    im = Image.new("RGBA", (T, T))
    d = ImageDraw.Draw(im)
    # cielo del atardecer en bandas
    bandas = [(44, 36, 86), (74, 50, 110), (120, 66, 120), (176, 86, 112), (228, 124, 92), (246, 178, 96)]
    for i, c in enumerate(bandas):
        d.rectangle([0, i * 7, T, i * 7 + 7], fill=c + (255,))
    d.rectangle([0, 42, T, T], fill=(246, 178, 96, 255))
    # sol
    d.ellipse([34, 18, 54, 38], fill=(255, 226, 140, 255))
    d.ellipse([37, 21, 51, 35], fill=(255, 240, 186, 255))
    # montañas
    d.polygon([(0, 40), (14, 26), (24, 34), (34, 24), (48, 36), (64, 28), (64, 46), (0, 46)], fill=(92, 72, 120, 255))
    d.polygon([(0, 46), (10, 38), (22, 44), (36, 36), (52, 44), (64, 40), (64, 52), (0, 52)], fill=(64, 52, 96, 255))
    # torii pequeño
    rojo = (214, 70, 52, 255)
    d.rectangle([40, 30, 58, 31], fill=(42, 34, 38, 255))
    d.rectangle([41, 32, 57, 33], fill=rojo)
    d.rectangle([42, 36, 56, 36], fill=rojo)
    d.rectangle([43, 32, 44, 48], fill=rojo)
    d.rectangle([54, 32, 55, 48], fill=rojo)
    # suelo con pasto
    d.rectangle([0, 50, T, T], fill=(88, 150, 70, 255))
    for x in range(0, T, 3):
        d.point([(x, 50 + (x * 7) % 2)], fill=(120, 182, 88, 255))
    # Hige grande delante
    gato = Image.new("RGBA", (T, T))
    g = ImageDraw.Draw(gato)
    gris, oscuro, claro, blanco = (138, 140, 152, 255), (106, 108, 122, 255), (170, 172, 182, 255), (244, 240, 232, 255)
    # cuerpo
    g.ellipse([8, 38, 40, 66], fill=gris)
    g.ellipse([16, 42, 32, 66], fill=blanco)
    # orejas dentro de la cabeza (salen de la misma forma)
    g.polygon([(9, 26), (10, 10), (21, 20)], fill=gris)
    g.polygon([(39, 26), (38, 10), (27, 20)], fill=gris)
    g.polygon([(12, 22), (12, 15), (18, 20)], fill=(232, 160, 168, 255))
    g.polygon([(36, 22), (36, 15), (30, 20)], fill=(232, 160, 168, 255))
    # cabeza
    g.ellipse([6, 15, 42, 45], fill=gris)
    for x in [18, 24, 30]:
        g.line([(x, 17), (x, 23)], fill=oscuro, width=2)
    g.ellipse([14, 32, 34, 45], fill=blanco)
    # ojos
    for cx in [16, 32]:
        g.ellipse([cx - 4, 26, cx + 3, 33], fill=(98, 178, 74, 255))
        g.rectangle([cx - 1, 26, cx, 33], fill=(30, 26, 30, 255))
        g.point([(cx - 3, 27), (cx - 2, 27)], fill=(255, 255, 255, 255))
    # nariz y boca
    g.polygon([(22, 35), (26, 35), (24, 37)], fill=(216, 122, 138, 255))
    g.line([(24, 37), (24, 39)], fill=(42, 34, 38, 255))
    g.line([(21, 40), (24, 39), (27, 40)], fill=(42, 34, 38, 255))
    # collar y cascabel
    g.rectangle([12, 45, 36, 47], fill=(200, 58, 58, 255))
    g.ellipse([21, 46, 27, 52], fill=(232, 192, 64, 255))
    g.point([(24, 50)], fill=(120, 90, 30, 255))
    # contorno de todo el gato
    a = np.array(gato)
    al = a[..., 3] > 0
    borde = np.zeros_like(al)
    borde[1:, :] |= al[:-1, :]
    borde[:-1, :] |= al[1:, :]
    borde[:, 1:] |= al[:, :-1]
    borde[:, :-1] |= al[:, 1:]
    borde &= ~al
    a[borde] = [42, 34, 38, 255]
    gato = Image.fromarray(a)
    # bigotes (sobre el contorno)
    gb = ImageDraw.Draw(gato)
    for y0, y1 in [(36, 35), (39, 40)]:
        gb.line([(2, y1), (10, y0)], fill=(250, 248, 240, 255))
        gb.line([(38, y0), (46, y1)], fill=(250, 248, 240, 255))
    im.alpha_composite(gato, (4, 0))
    # esquinas redondeadas
    mascara = Image.new("L", (T, T), 0)
    ImageDraw.Draw(mascara).rounded_rectangle([0, 0, T - 1, T - 1], radius=10, fill=255)
    a = np.array(im)
    a[..., 3] = np.minimum(a[..., 3], np.array(mascara))
    im = Image.fromarray(a)
    # marco
    d2 = ImageDraw.Draw(im)
    d2.rounded_rectangle([0, 0, T - 1, T - 1], radius=10, outline=(42, 34, 38, 255), width=2)
    return im.resize((256, 256), Image.NEAREST)


if __name__ == "__main__":
    hige_mapa().save(PERSONAJES + "hige.png")
    ico = icono()
    ico.save(ASSETS + "icono.png")
    ico.save(ASSETS + "icono.ico", sizes=[(16, 16), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
    print("listo")
