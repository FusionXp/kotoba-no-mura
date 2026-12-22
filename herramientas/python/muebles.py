# Muebles y adornos nuevos para los interiores.
# Uso: python muebles.py  (desde esta carpeta)
import os
from PIL import Image, ImageDraw

SALIDA = "../../assets/sprites/interiores/"


def hexa(h, a=255):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def oscuro(c, f=0.7):
    return (int(c[0] * f), int(c[1] * f), int(c[2] * f), c[3])


def claro(c, f=0.25):
    return (int(c[0] + (255 - c[0]) * f), int(c[1] + (255 - c[1]) * f), int(c[2] + (255 - c[2]) * f), c[3])


class Dibujo:
    def __init__(self, w, h):
        self.img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.img)
        self.w = w
        self.h = h

    def caja(self, x0, y0, x1, y1, c, borde=True, luz=True):
        self.d.rectangle((x0, y0, x1, y1), fill=c)
        if luz:
            self.d.line((x0, y0, x1, y0), fill=claro(c, 0.3))
            self.d.line((x0, y1, x1, y1), fill=oscuro(c, 0.75))
            self.d.line((x1, y0, x1, y1), fill=oscuro(c, 0.85))
        if borde:
            self.d.rectangle((x0 - 1, y0 - 1, x1 + 1, y1 + 1), outline=oscuro(c, 0.4))
            self.d.rectangle((x0, y0, x1, y1), outline=None)

    def rect(self, x0, y0, x1, y1, c):
        self.d.rectangle((x0, y0, x1, y1), fill=c)

    def linea(self, x0, y0, x1, y1, c):
        self.d.line((x0, y0, x1, y1), fill=c)

    def px(self, x, y, c):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.img.putpixel((x, y), c)

    def elipse(self, x0, y0, x1, y1, c, borde=None):
        self.d.ellipse((x0, y0, x1, y1), fill=c, outline=borde)

    def sombra_piso(self, x0, x1, y):
        for x in range(x0, x1 + 1):
            self.px(x, y, (0, 0, 0, 50))

    def guardar(self, nombre):
        self.img.save(SALIDA + nombre + ".png")


MADERA = hexa("#9a6a40")
MADERA_OSC = hexa("#6a4428")
MADERA_CLARA = hexa("#c8945a")
NEGRO = hexa("#2a2024")
BLANCO = hexa("#f4f0e8")
PAPEL = hexa("#f8f2e0")


# ---------------- adornos de pared ----------------

def reloj_pared():
    d = Dibujo(16, 16)
    d.elipse(1, 1, 14, 14, MADERA_OSC)
    d.elipse(3, 3, 12, 12, BLANCO)
    d.linea(8, 8, 8, 4, NEGRO)
    d.linea(8, 8, 11, 8, NEGRO)
    for x, y in [(8, 4), (12, 8), (8, 12), (4, 8)]:
        d.px(x, y, oscuro(BLANCO, 0.6))
    d.px(8, 8, hexa("#c83a3a"))
    d.guardar("reloj_pared")


def calendario():
    d = Dibujo(16, 20)
    d.caja(1, 2, 14, 18, PAPEL)
    d.rect(1, 2, 14, 6, hexa("#c83a3a"))
    d.px(5, 1, NEGRO)
    d.px(10, 1, NEGRO)
    for fila in range(4):
        for col in range(5):
            c = hexa("#c83a3a") if col == 0 else oscuro(PAPEL, 0.55)
            d.px(3 + col * 2, 9 + fila * 2, c)
    d.rect(3 + 2 * 2, 9 + 2 * 2, 4 + 2 * 2, 10 + 2 * 2, hexa("#3a7ac8"))
    d.guardar("calendario")


def pergamino(kanji_color="#2a2024"):
    d = Dibujo(14, 34)
    d.rect(1, 0, 12, 1, MADERA_OSC)
    d.caja(2, 2, 11, 30, hexa("#e8dcc0"))
    d.rect(3, 4, 10, 28, PAPEL)
    tinta = hexa(kanji_color)
    for y, x0, x1 in [(7, 5, 8), (9, 6, 6), (10, 4, 9), (12, 6, 7), (15, 5, 8), (17, 5, 5), (17, 8, 8), (19, 4, 9), (22, 6, 7), (24, 5, 8)]:
        d.linea(x0, y, x1, y, tinta)
    d.px(9, 26, hexa("#c83a3a"))
    d.px(9, 27, hexa("#c83a3a"))
    d.rect(0, 31, 13, 32, MADERA_OSC)
    d.px(0, 33, MADERA_OSC)
    d.px(13, 33, MADERA_OSC)
    d.guardar("pergamino")


def foto_familia():
    d = Dibujo(16, 14)
    d.caja(1, 1, 14, 12, MADERA_OSC)
    d.rect(3, 3, 12, 10, hexa("#c8dce8"))
    d.rect(3, 8, 12, 10, hexa("#7aa860"))
    for x, c in [(5, "#f2c9a0"), (8, "#e8b990"), (11, "#f2c9a0")]:
        d.px(x, 5, hexa("#3a2a2a"))
        d.px(x, 6, hexa(c))
        d.px(x, 7, hexa("#3a5a8a"))
    d.guardar("foto_familia")


def poster(nombre, fondo, figura):
    d = Dibujo(22, 28)
    d.caja(1, 1, 20, 26, hexa(fondo))
    if figura == "beisbol":
        d.elipse(6, 6, 15, 15, BLANCO, oscuro(BLANCO, 0.6))
        d.linea(8, 8, 9, 13, hexa("#c83a3a"))
        d.linea(13, 8, 12, 13, hexa("#c83a3a"))
        d.rect(4, 19, 17, 22, hexa("#f4d040"))
        d.linea(5, 20, 16, 20, oscuro(hexa("#f4d040"), 0.5))
    if figura == "ramen":
        d.elipse(4, 9, 17, 18, hexa("#f4e8d0"))
        d.rect(4, 13, 17, 17, hexa("#c83a3a"))
        d.linea(6, 11, 15, 11, hexa("#e8c060"))
        d.linea(13, 3, 9, 12, MADERA_OSC)
        d.linea(15, 3, 11, 12, MADERA_OSC)
        d.rect(4, 21, 17, 23, hexa("#2a2024"))
    if figura == "idol":
        d.elipse(7, 5, 14, 12, hexa("#f2d0b0"))
        d.rect(6, 4, 15, 7, hexa("#e85a8a"))
        d.rect(5, 13, 16, 22, hexa("#e85a8a"))
        for x, y in [(3, 4), (18, 8), (4, 18), (17, 20)]:
            d.px(x, y, hexa("#fff6a0"))
    if figura == "montana":
        d.d.polygon([(2, 22), (10, 8), (19, 22)], fill=hexa("#5a6a8a"))
        d.d.polygon([(8, 11), (10, 8), (12, 11)], fill=BLANCO)
        d.elipse(14, 4, 18, 8, hexa("#e85a3a"))
    d.guardar(nombre)


def red_pesca():
    d = Dibujo(34, 22)
    cuerda = hexa("#8a7a5a")
    for i in range(0, 34, 4):
        d.linea(i, 1, i + 6, 20, cuerda)
        d.linea(i + 6, 1, i, 20, cuerda)
    d.linea(0, 1, 33, 1, oscuro(cuerda, 0.7))
    for x, c in [(6, "#e86a3a"), (17, "#f4f4f4"), (28, "#e86a3a")]:
        d.elipse(x - 2, 9, x + 2, 13, hexa(c), oscuro(hexa(c), 0.5))
    d.guardar("red_pesca")


def tablon_avisos():
    d = Dibujo(36, 24)
    d.caja(1, 1, 34, 22, hexa("#b8865a"))
    d.rect(3, 3, 32, 20, hexa("#c89a6a"))
    for x, y, c in [(5, 5, "#f8f2e0"), (14, 4, "#f4e070"), (23, 6, "#a8d0f0"), (6, 13, "#f8c0c8"), (16, 12, "#f8f2e0"), (25, 13, "#c8f0a8")]:
        d.rect(x, y, x + 6, y + 5, hexa(c))
        d.linea(x + 1, y + 2, x + 5, y + 2, oscuro(hexa(c), 0.6))
        d.px(x + 3, y, hexa("#c83a3a"))
    d.guardar("tablon_avisos")


def horario_clases():
    d = Dibujo(26, 30)
    d.caja(1, 1, 24, 28, PAPEL)
    d.rect(2, 2, 23, 5, hexa("#3a7ac8"))
    colores = ["#f8c0c0", "#c0e0f8", "#c8f0c0", "#f8e8a0", "#e0c8f0"]
    for fila in range(5):
        for col in range(4):
            d.rect(3 + col * 5, 8 + fila * 4, 6 + col * 5, 10 + fila * 4, hexa(colores[(fila + col) % 5]))
    d.guardar("horario_clases")


def dibujos_ninos():
    d = Dibujo(40, 16)
    d.linea(0, 1, 39, 1, hexa("#8a6a4a"))
    for i, fondo in enumerate(["#f8f2e0", "#f8f8f8", "#fff4d8", "#f8f2e0"]):
        x = 1 + i * 10
        d.caja(x, 3, x + 7, 13, hexa(fondo))
        d.px(x + 3, 2, hexa("#c83a3a"))
    d.elipse(3, 5, 6, 8, hexa("#f4c040"))
    d.linea(12, 11, 17, 11, hexa("#5aa040"))
    d.d.polygon([(12, 11), (14, 6), (17, 11)], fill=hexa("#c83a3a"))
    d.elipse(23, 6, 26, 9, hexa("#f2c9a0"))
    d.linea(24, 10, 24, 12, hexa("#3a7ac8"))
    d.linea(32, 8, 37, 8, hexa("#3a9ae8"))
    d.linea(32, 11, 37, 11, hexa("#3a9ae8"))
    d.guardar("dibujos_ninos")


def noren(nombre, c, letra_c="#f4f0e8"):
    d = Dibujo(32, 22)
    d.rect(0, 0, 31, 1, MADERA_OSC)
    tela = hexa(c)
    for i in range(3):
        x = 1 + i * 10
        d.caja(x, 2, x + 8, 20, tela, luz=False)
        d.linea(x + 8, 2, x + 8, 20, oscuro(tela, 0.8))
    d.elipse(12, 7, 19, 14, hexa(letra_c))
    d.elipse(14, 9, 17, 12, tela)
    d.guardar(nombre)


def estante_pared(nombre, cosas):
    d = Dibujo(34, 16)
    d.caja(1, 12, 32, 13, MADERA)
    d.rect(3, 14, 4, 15, MADERA_OSC)
    d.rect(29, 14, 30, 15, MADERA_OSC)
    x = 3
    for cosa in cosas:
        if cosa == "taza":
            d.caja(x, 8, x + 3, 11, hexa("#e8e0d0"))
            x += 6
        elif cosa == "tetera":
            d.elipse(x, 5, x + 6, 11, hexa("#5a4a3a"), NEGRO)
            d.px(x + 7, 7, NEGRO)
            x += 9
        elif cosa == "daruma":
            d.elipse(x, 4, x + 6, 11, hexa("#d83a3a"), oscuro(hexa("#d83a3a"), 0.5))
            d.rect(x + 2, 6, x + 4, 8, hexa("#f8f2e0"))
            d.px(x + 3, 7, NEGRO)
            x += 9
        elif cosa == "libro":
            for i, c in enumerate(["#8a3a3a", "#3a5a8a", "#c49a3a"]):
                d.rect(x + i * 2, 4 + i % 2, x + i * 2 + 1, 11, hexa(c))
            x += 8
        elif cosa == "maneki":
            d.elipse(x, 4, x + 6, 11, BLANCO, oscuro(BLANCO, 0.5))
            d.px(x + 2, 6, NEGRO)
            d.px(x + 4, 6, NEGRO)
            d.px(x + 7, 3, BLANCO)
            d.px(x + 3, 9, hexa("#e8c040"))
            x += 9
        elif cosa == "trofeo":
            d.rect(x + 1, 4, x + 5, 7, hexa("#e8c040"))
            d.rect(x + 2, 8, x + 4, 9, hexa("#c8a030"))
            d.rect(x + 1, 10, x + 5, 11, MADERA_OSC)
            x += 8
        elif cosa == "planta":
            d.rect(x + 1, 8, x + 4, 11, hexa("#c86a3a"))
            d.elipse(x, 3, x + 5, 8, hexa("#5aa040"))
            x += 8
        elif cosa == "bote":
            d.caja(x, 5, x + 3, 11, hexa("#c8e8f0"))
            d.rect(x, 4, x + 3, 4, hexa("#c83a3a"))
            x += 6
    d.guardar(nombre)


def kamidana():
    d = Dibujo(32, 18)
    d.caja(1, 13, 30, 14, hexa("#d8c090"))
    d.d.polygon([(8, 4), (16, 0), (24, 4)], fill=hexa("#5a4a3a"))
    d.caja(10, 5, 22, 12, hexa("#e8d4a0"))
    d.rect(14, 7, 18, 12, hexa("#c89a5a"))
    d.px(16, 9, hexa("#e8c040"))
    for x in [4, 27]:
        d.rect(x, 8, x + 1, 12, hexa("#4a8a4a"))
        d.px(x, 7, hexa("#6aaa5a"))
    d.linea(2, 3, 29, 3, hexa("#e8dcc0"))
    for x in range(4, 29, 5):
        d.px(x, 4, BLANCO)
    d.guardar("kamidana")


def cuadro(nombre, cielo, tierra):
    d = Dibujo(28, 20)
    d.caja(1, 1, 26, 18, hexa("#c8a060"))
    d.rect(3, 3, 24, 16, hexa(cielo))
    d.d.polygon([(3, 16), (10, 7), (16, 12), (20, 9), (24, 16)], fill=hexa(tierra))
    d.elipse(18, 4, 21, 7, hexa("#f8e8a0"))
    d.guardar(nombre)


def espejo_pared():
    d = Dibujo(16, 24)
    d.caja(1, 1, 14, 22, hexa("#c8a060"))
    d.rect(3, 3, 12, 20, hexa("#c8e0e8"))
    d.linea(5, 5, 9, 9, hexa("#f0f8ff"))
    d.linea(5, 8, 7, 10, hexa("#f0f8ff"))
    d.guardar("espejo_pared")


def mapa_mundo():
    d = Dibujo(34, 22)
    d.caja(1, 1, 32, 20, hexa("#a8d0f0"))
    for x0, y0, x1, y1 in [(4, 4, 10, 10), (6, 11, 9, 17), (13, 4, 19, 9), (14, 10, 18, 16), (20, 4, 29, 11), (25, 13, 28, 16)]:
        d.elipse(x0, y0, x1, y1, hexa("#8ac070"))
    d.px(28, 8, hexa("#c83a3a"))
    d.guardar("mapa_mundo")


def partituras():
    d = Dibujo(28, 18)
    d.caja(1, 1, 26, 16, PAPEL)
    for y in [4, 9]:
        for i in range(4):
            d.linea(3, y + i, 24, y + i, oscuro(PAPEL, 0.75))
    for x, y in [(5, 5), (9, 4), (13, 6), (18, 5), (7, 10), (12, 11), (20, 10)]:
        d.px(x, y, NEGRO)
        d.px(x + 1, y, NEGRO)
        d.linea(x + 1, y - 3, x + 1, y, NEGRO)
    d.guardar("partituras")



# ---------------- alfombras (van en el piso) ----------------

def alfombra(nombre, w, h, c, borde_c, redonda=False):
    d = Dibujo(w, h)
    if redonda:
        d.elipse(0, 0, w - 1, h - 1, hexa(borde_c))
        d.elipse(2, 2, w - 3, h - 3, hexa(c))
        d.elipse(w // 4, h // 4, w - w // 4, h - h // 4, claro(hexa(c), 0.15))
    else:
        d.rect(0, 0, w - 1, h - 1, hexa(borde_c))
        d.rect(2, 2, w - 3, h - 3, hexa(c))
        for x in range(4, w - 4, 4):
            d.px(x, 3, hexa(borde_c))
            d.px(x, h - 4, hexa(borde_c))
        d.rect(w // 2 - 4, h // 2 - 2, w // 2 + 3, h // 2 + 1, hexa(borde_c))
    d.guardar(nombre)


# ---------------- muebles ----------------

def zabuton(nombre, c):
    d = Dibujo(18, 12)
    tela = hexa(c)
    d.rect(1, 2, 16, 9, oscuro(tela, 0.5))
    d.rect(2, 3, 15, 8, tela)
    d.linea(2, 3, 15, 3, claro(tela, 0.3))
    d.linea(2, 8, 15, 8, oscuro(tela, 0.8))
    d.px(8, 5, oscuro(tela, 0.6))
    d.px(9, 5, oscuro(tela, 0.6))
    for x, y in [(1, 2), (16, 2), (1, 9), (16, 9)]:
        d.px(x, y + (-1 if y == 2 else 1), oscuro(tela, 0.5))
    d.sombra_piso(2, 15, 10)
    d.guardar(nombre)


def chabudai():
    d = Dibujo(40, 22)
    d.elipse(1, 1, 38, 13, MADERA_OSC)
    d.elipse(2, 1, 37, 11, MADERA)
    d.elipse(6, 2, 33, 8, claro(MADERA, 0.15))
    d.rect(5, 12, 7, 19, MADERA_OSC)
    d.rect(32, 12, 34, 19, MADERA_OSC)
    d.elipse(13, 1, 20, 7, hexa("#5a4a3a"), NEGRO)
    d.px(21, 3, NEGRO)
    for x in [24, 29]:
        d.caja(x, 4, x + 2, 6, hexa("#e8e0d0"))
    d.sombra_piso(4, 35, 20)
    d.sombra_piso(6, 33, 21)
    d.guardar("chabudai_te")


def kotatsu(nombre, manta):
    d = Dibujo(46, 32)
    tela = hexa(manta)
    d.d.polygon([(2, 12), (43, 12), (45, 28), (0, 28)], fill=tela)
    d.d.polygon([(2, 12), (43, 12), (45, 28), (0, 28)], outline=oscuro(tela, 0.5))
    for x in range(4, 42, 6):
        d.linea(x, 14, x - 1, 27, oscuro(tela, 0.85))
    d.caja(4, 6, 41, 12, MADERA)
    d.rect(5, 7, 40, 8, claro(MADERA, 0.2))
    for x in [12, 17, 22]:
        d.elipse(x, 3, x + 4, 7, hexa("#f08a2a"), oscuro(hexa("#f08a2a"), 0.6))
        d.px(x + 2, 3, hexa("#4a8a3a"))
    d.caja(30, 4, 33, 7, hexa("#e8e0d0"))
    d.sombra_piso(1, 44, 29)
    d.sombra_piso(2, 43, 30)
    d.guardar(nombre)


def estanteria(nombre, w, h, c_madera, filas, cosas="libros"):
    import random
    rnd = random.Random(nombre)
    d = Dibujo(w, h)
    m = hexa(c_madera)
    d.caja(1, 1, w - 2, h - 3, m)
    alto = (h - 6) // filas
    for i in range(filas):
        y0 = 3 + i * alto
        d.rect(3, y0, w - 4, y0 + alto - 2, oscuro(m, 0.55))
        x = 3
        while x < w - 5:
            if cosas == "libros":
                bw = rnd.randint(1, 3)
                bh = rnd.randint(alto - 5, alto - 2)
                c = hexa(rnd.choice(["#8a3a3a", "#3a5a8a", "#c49a3a", "#4a7a4a", "#6a4a7a", "#d8d0c0", "#2a4a6a"]))
                d.rect(x, y0 + alto - 2 - bh, x + bw - 1, y0 + alto - 3, c)
                d.px(x, y0 + alto - 2 - bh, claro(c, 0.3))
                x += bw + (1 if rnd.random() < 0.2 else 0)
            elif cosas == "frascos":
                c = hexa(rnd.choice(["#e8b040", "#c84a3a", "#8ac05a", "#f4f0e8", "#a87a4a"]))
                d.rect(x, y0 + 2, x + 3, y0 + alto - 3, c)
                d.rect(x, y0 + 1, x + 3, y0 + 1, oscuro(c, 0.6))
                d.px(x, y0 + 3, claro(c, 0.5))
                x += 5
            elif cosas == "sake":
                c = hexa(rnd.choice(["#3a6a3a", "#5a3a2a", "#e8e0d0", "#2a4a6a"]))
                d.rect(x + 1, y0 + 1, x + 1, y0 + 2, c)
                d.rect(x, y0 + 3, x + 2, y0 + alto - 3, c)
                d.px(x, y0 + 4, claro(c, 0.4))
                x += 4
            elif cosas == "juguetes":
                c = hexa(rnd.choice(["#e85a5a", "#5a9ae8", "#f4d040", "#6ac05a", "#e88ac0"]))
                if rnd.random() < 0.5:
                    d.elipse(x, y0 + alto - 7, x + 4, y0 + alto - 3, c)
                else:
                    d.rect(x, y0 + alto - 6, x + 3, y0 + alto - 3, c)
                x += 6
            elif cosas == "ropa":
                c = hexa(rnd.choice(["#e8a0a0", "#a0c0e8", "#f4e0a0", "#c0e0b0", "#f4f0e8", "#c0a0d8"]))
                d.rect(x, y0 + alto - 5, x + 5, y0 + alto - 3, c)
                d.rect(x, y0 + alto - 7, x + 5, y0 + alto - 6, oscuro(c, 0.85))
                x += 7
        d.rect(3, y0 + alto - 2, w - 4, y0 + alto - 1, m)
    d.sombra_piso(1, w - 2, h - 2)
    d.sombra_piso(2, w - 3, h - 1)
    d.guardar(nombre)


def florero():
    d = Dibujo(14, 22)
    d.d.polygon([(4, 12), (9, 12), (11, 20), (2, 20)], fill=hexa("#3a6aa8"))
    d.linea(4, 13, 3, 19, claro(hexa("#3a6aa8"), 0.3))
    for x, y, c in [(3, 4, "#e85a6a"), (8, 2, "#f4e060"), (10, 6, "#e85a6a"), (6, 7, "#f8f8f8")]:
        d.linea(x + 1, y + 2, 6, 12, hexa("#4a8a3a"))
        d.elipse(x, y, x + 2, y + 2, hexa(c))
    d.sombra_piso(2, 11, 21)
    d.guardar("florero")


def maceta(nombre, c_hoja):
    d = Dibujo(20, 32)
    d.d.polygon([(5, 22), (14, 22), (13, 30), (6, 30)], fill=hexa("#c8743a"))
    d.linea(5, 22, 14, 22, oscuro(hexa("#c8743a"), 0.6))
    hoja = hexa(c_hoja)
    for x0, y0, x1, y1 in [(2, 8, 10, 16), (9, 4, 17, 13), (4, 1, 12, 10), (8, 12, 16, 20), (1, 14, 8, 21)]:
        d.elipse(x0, y0, x1, y1, oscuro(hoja, 0.6))
        d.elipse(x0 + 1, y0 + 1, x1 - 1, y1 - 1, hoja)
        d.px(x0 + 3, y0 + 2, claro(hoja, 0.4))
    d.linea(9, 14, 9, 22, hexa("#5a4a2a"))
    d.sombra_piso(4, 15, 31)
    d.guardar(nombre)


def lampara_pie():
    d = Dibujo(14, 36)
    d.d.polygon([(2, 12), (4, 2), (9, 2), (11, 12)], fill=hexa("#f4e4b0"))
    d.linea(2, 12, 11, 12, oscuro(hexa("#f4e4b0"), 0.7))
    d.linea(4, 2, 9, 2, oscuro(hexa("#f4e4b0"), 0.7))
    d.rect(6, 13, 7, 31, MADERA_OSC)
    d.rect(3, 32, 10, 33, MADERA_OSC)
    d.sombra_piso(2, 11, 34)
    d.guardar("lampara_pie")


def guitarra():
    d = Dibujo(14, 34)
    cuerpo = hexa("#c87a3a")
    d.elipse(1, 18, 12, 31, oscuro(cuerpo, 0.5))
    d.elipse(2, 19, 11, 30, cuerpo)
    d.elipse(3, 12, 10, 21, oscuro(cuerpo, 0.5))
    d.elipse(4, 13, 9, 20, cuerpo)
    d.elipse(5, 21, 8, 24, hexa("#2a1a10"))
    d.rect(6, 1, 7, 18, hexa("#3a2a1a"))
    d.rect(5, 0, 8, 3, hexa("#2a1a10"))
    d.linea(6, 4, 6, 27, hexa("#e8e0d0"))
    d.sombra_piso(2, 11, 32)
    d.sombra_piso(3, 10, 33)
    d.guardar("guitarra")


def nevera_portatil():
    d = Dibujo(22, 16)
    d.caja(1, 4, 20, 14, hexa("#3a8ac8"))
    d.rect(1, 3, 20, 5, BLANCO)
    d.linea(7, 1, 14, 1, hexa("#2a2a2a"))
    d.px(6, 2, hexa("#2a2a2a"))
    d.px(15, 2, hexa("#2a2a2a"))
    d.sombra_piso(1, 20, 15)
    d.guardar("nevera_portatil")


def botas():
    d = Dibujo(16, 16)
    for x in [1, 8]:
        d.caja(x + 1, 2, x + 5, 11, hexa("#e8c030"))
        d.caja(x + 1, 11, x + 6, 13, hexa("#e8c030"))
    d.sombra_piso(1, 15, 15)
    d.guardar("botas")


def caja_aparejos():
    d = Dibujo(22, 14)
    d.caja(1, 4, 20, 12, hexa("#4a8a5a"))
    d.linea(1, 7, 20, 7, oscuro(hexa("#4a8a5a"), 0.6))
    d.rect(8, 1, 13, 2, hexa("#2a2a2a"))
    d.px(8, 3, hexa("#2a2a2a"))
    d.px(13, 3, hexa("#2a2a2a"))
    d.rect(10, 6, 11, 8, hexa("#e8c040"))
    d.sombra_piso(1, 20, 13)
    d.guardar("caja_aparejos")


def maquina_coser():
    d = Dibujo(30, 26)
    d.caja(2, 14, 27, 17, MADERA)
    d.rect(4, 18, 5, 24, MADERA_OSC)
    d.rect(24, 18, 25, 24, MADERA_OSC)
    negro = hexa("#2a2a30")
    d.caja(6, 4, 22, 7, negro)
    d.caja(19, 7, 22, 13, negro)
    d.caja(5, 10, 22, 13, negro)
    d.rect(7, 8, 8, 10, negro)
    d.linea(8, 5, 16, 5, hexa("#e8c040"))
    d.elipse(22, 3, 26, 8, hexa("#8a8a8a"))
    d.rect(10, 15, 16, 16, hexa("#e85a8a"))
    d.sombra_piso(2, 27, 25)
    d.guardar("maquina_coser")


def kimono_percha():
    d = Dibujo(32, 42)
    d.rect(1, 2, 30, 3, MADERA_OSC)
    d.rect(2, 4, 3, 39, MADERA_OSC)
    d.rect(28, 4, 29, 39, MADERA_OSC)
    tela = hexa("#d84a6a")
    d.d.polygon([(5, 4), (26, 4), (24, 36), (7, 36)], fill=tela)
    d.d.polygon([(5, 4), (26, 4), (24, 36), (7, 36)], outline=oscuro(tela, 0.5))
    d.linea(12, 4, 17, 14, BLANCO)
    d.linea(19, 4, 15, 12, BLANCO)
    d.rect(8, 17, 23, 21, hexa("#e8c060"))
    for x, y in [(9, 25), (19, 28), (13, 31), (21, 8), (9, 9)]:
        d.px(x, y, hexa("#f8f0f0"))
        d.px(x + 1, y, hexa("#f8c0d0"))
    d.rect(0, 39, 31, 40, MADERA_OSC)
    d.sombra_piso(1, 30, 41)
    d.guardar("kimono_percha")


def olla_ramen():
    d = Dibujo(22, 20)
    d.caja(2, 6, 19, 17, hexa("#a8a8b0"))
    d.rect(3, 7, 18, 8, hexa("#d8d8e0"))
    d.rect(0, 8, 1, 10, hexa("#5a5a60"))
    d.rect(20, 8, 21, 10, hexa("#5a5a60"))
    d.linea(4, 5, 17, 5, hexa("#5a5a60"))
    for x in [7, 11, 15]:
        d.px(x, 3, (240, 240, 240, 140))
        d.px(x - 1, 1, (240, 240, 240, 100))
    d.sombra_piso(2, 19, 19)
    d.guardar("olla_ramen")


def caja_cervezas():
    d = Dibujo(24, 18)
    d.caja(1, 7, 22, 16, hexa("#c8a040"))
    for x in range(3, 21, 4):
        d.rect(x, 2, x + 2, 7, hexa("#6a3a1a"))
        d.px(x + 1, 1, hexa("#e8c040"))
    d.linea(2, 11, 21, 11, oscuro(hexa("#c8a040"), 0.6))
    d.sombra_piso(1, 22, 17)
    d.guardar("caja_cervezas")


def katanakake():
    d = Dibujo(34, 20)
    d.caja(2, 15, 31, 17, hexa("#3a2a2a"))
    d.rect(4, 6, 6, 15, hexa("#3a2a2a"))
    d.rect(27, 6, 29, 15, hexa("#3a2a2a"))
    for y, c in [(7, "#1a1a1a"), (11, "#4a2a2a")]:
        d.linea(2, y, 31, y - 1, hexa(c))
        d.linea(2, y + 1, 31, y, hexa(c))
        d.rect(6, y - 1, 7, y + 2, hexa("#c8a040"))
    d.sombra_piso(2, 31, 19)
    d.guardar("katanakake")


def jarron():
    d = Dibujo(16, 26)
    azul = hexa("#2a4a8a")
    d.elipse(2, 8, 13, 23, BLANCO, oscuro(BLANCO, 0.55))
    d.rect(5, 3, 10, 9, BLANCO)
    d.rect(4, 2, 11, 3, oscuro(BLANCO, 0.55))
    for x, y in [(5, 12), (9, 14), (6, 17), (10, 19), (7, 10)]:
        d.px(x, y, azul)
        d.px(x + 1, y, azul)
    d.linea(3, 15, 12, 15, azul)
    d.sombra_piso(3, 12, 25)
    d.guardar("jarron")


def escritorio_profe():
    d = Dibujo(46, 32)
    d.caja(2, 14, 43, 18, MADERA)
    d.caja(4, 19, 14, 29, oscuro(MADERA, 0.85))
    d.rect(37, 19, 39, 29, MADERA_OSC)
    d.linea(6, 23, 12, 23, MADERA_OSC)
    d.caja(16, 9, 27, 13, PAPEL)
    d.linea(18, 11, 25, 11, hexa("#c83a3a"))
    d.caja(20, 7, 30, 11, hexa("#f8f8f8"))
    d.rect(34, 2, 35, 13, NEGRO)
    d.d.polygon([(31, 2), (38, 2), (39, 6), (30, 6)], fill=hexa("#3a8a5a"))
    d.caja(5, 9, 9, 13, hexa("#e8d0a0"))
    d.rect(6, 6, 6, 9, hexa("#e8c040"))
    d.rect(8, 5, 8, 9, hexa("#3a7ac8"))
    d.sombra_piso(2, 43, 30)
    d.guardar("escritorio_profe")


def consola_tv():
    d = Dibujo(40, 36)
    d.caja(2, 22, 37, 32, hexa("#3a3a44"))
    d.linea(3, 27, 36, 27, hexa("#2a2a30"))
    d.caja(6, 2, 33, 18, hexa("#1a1a20"))
    d.rect(8, 4, 31, 16, hexa("#3a5aa8"))
    for x, y, c in [(10, 13, "#5ac05a"), (14, 10, "#e85a5a"), (22, 8, "#f4d040"), (27, 12, "#5ac0e8")]:
        d.rect(x, y, x + 2, y + 2, hexa(c))
    d.rect(18, 19, 21, 21, hexa("#1a1a20"))
    d.caja(8, 24, 15, 25, hexa("#f4f4f4"))
    d.rect(24, 29, 29, 30, hexa("#c83a3a"))
    d.sombra_piso(2, 37, 34)
    d.sombra_piso(3, 36, 35)
    d.guardar("consola_tv")


def puf(nombre, c):
    d = Dibujo(20, 16)
    tela = hexa(c)
    d.elipse(1, 1, 18, 13, oscuro(tela, 0.5))
    d.elipse(2, 2, 17, 12, tela)
    d.elipse(5, 3, 12, 7, claro(tela, 0.25))
    d.sombra_piso(3, 16, 14)
    d.guardar(nombre)



def tambor_taiko():
    d = Dibujo(26, 28)
    d.rect(3, 22, 22, 25, MADERA_OSC)
    d.rect(5, 15, 6, 22, MADERA_OSC)
    d.rect(19, 15, 20, 22, MADERA_OSC)
    d.elipse(2, 2, 23, 20, hexa("#8a3a2a"))
    d.elipse(5, 4, 20, 18, hexa("#e8d8b8"))
    d.elipse(8, 7, 17, 15, claro(hexa("#e8d8b8"), 0.2))
    for x, y in [(4, 11), (21, 11), (12, 3), (12, 19)]:
        d.px(x, y, hexa("#2a2a2a"))
    d.sombra_piso(3, 22, 26)
    d.guardar("taiko")


def xilofono():
    d = Dibujo(32, 18)
    d.rect(2, 12, 29, 13, MADERA_OSC)
    colores = ["#e85a5a", "#f08a3a", "#f4d040", "#6ac05a", "#5a9ae8", "#8a6ae8", "#e88ac0"]
    for i, c in enumerate(colores):
        x = 3 + i * 4
        d.caja(x, 3 + i // 2, x + 2, 11, hexa(c))
    d.rect(4, 14, 5, 16, MADERA_OSC)
    d.rect(26, 14, 27, 16, MADERA_OSC)
    d.sombra_piso(2, 29, 17)
    d.guardar("xilofono")


def atril():
    d = Dibujo(16, 30)
    d.d.polygon([(1, 2), (14, 2), (13, 12), (2, 12)], fill=hexa("#2a2a30"))
    d.rect(3, 3, 12, 10, PAPEL)
    for y in [5, 8]:
        d.linea(4, y, 11, y, oscuro(PAPEL, 0.6))
    d.rect(7, 12, 8, 26, hexa("#3a3a40"))
    d.linea(3, 28, 7, 26, hexa("#3a3a40"))
    d.linea(12, 28, 8, 26, hexa("#3a3a40"))
    d.sombra_piso(3, 12, 29)
    d.guardar("atril")


def caballete():
    d = Dibujo(22, 36)
    d.linea(4, 34, 10, 2, MADERA_OSC)
    d.linea(17, 34, 11, 2, MADERA_OSC)
    d.linea(10, 20, 10, 34, MADERA_OSC)
    d.caja(3, 5, 18, 20, PAPEL)
    d.rect(4, 13, 17, 19, hexa("#8ac070"))
    d.elipse(12, 7, 15, 10, hexa("#f4a040"))
    d.d.polygon([(5, 14), (8, 9), (11, 14)], fill=hexa("#6a8ab0"))
    d.rect(2, 21, 19, 22, MADERA)
    d.sombra_piso(3, 18, 35)
    d.guardar("caballete")


def mesa_arte():
    d = Dibujo(48, 26)
    d.caja(2, 8, 45, 13, hexa("#d8c8a8"))
    for x, y, c in [(6, 9, "#e85a5a"), (10, 10, "#5a9ae8"), (14, 9, "#f4d040"), (30, 10, "#6ac05a")]:
        d.rect(x, y, x + 2, y + 1, hexa(c))
    d.caja(20, 5, 28, 9, PAPEL)
    d.linea(34, 6, 40, 10, hexa("#c8a040"))
    d.px(34, 6, hexa("#e85a5a"))
    d.rect(4, 14, 6, 23, MADERA_OSC)
    d.rect(41, 14, 43, 23, MADERA_OSC)
    d.sombra_piso(2, 45, 24)
    d.sombra_piso(3, 44, 25)
    d.guardar("mesa_arte")


def getabako():
    d = Dibujo(60, 40)
    m = hexa("#b88a5a")
    d.caja(1, 1, 58, 37, m)
    for fila in range(4):
        for col in range(6):
            x = 3 + col * 9
            y = 3 + fila * 8
            d.rect(x, y, x + 7, y + 6, oscuro(m, 0.5))
            if (fila + col * 2) % 3 != 0:
                c = hexa(["#f4f4f4", "#e8e0d0", "#c8d8e8"][(fila + col) % 3])
                d.rect(x + 1, y + 3, x + 6, y + 5, c)
                d.linea(x + 1, y + 3, x + 6, y + 3, hexa("#3a7ac8") if col % 2 else hexa("#c83a3a"))
    d.sombra_piso(1, 58, 38)
    d.sombra_piso(2, 57, 39)
    d.guardar("getabako")


def bebedero_escuela():
    d = Dibujo(36, 30)
    metal = hexa("#c8ccd4")
    d.caja(2, 8, 33, 13, metal)
    d.rect(4, 9, 31, 11, oscuro(metal, 0.7))
    for x in [8, 17, 26]:
        d.rect(x, 5, x + 1, 8, hexa("#8a8e96"))
        d.px(x + 2, 5, hexa("#8a8e96"))
    d.rect(5, 14, 7, 27, oscuro(metal, 0.75))
    d.rect(28, 14, 30, 27, oscuro(metal, 0.75))
    d.rect(8, 14, 27, 16, oscuro(metal, 0.85))
    d.sombra_piso(2, 33, 28)
    d.sombra_piso(3, 32, 29)
    d.guardar("lavamanos")


def vitrina_trofeos():
    d = Dibujo(36, 40)
    d.caja(1, 1, 34, 37, MADERA)
    d.rect(3, 3, 32, 34, hexa("#a8c8d8"))
    d.rect(3, 17, 32, 18, MADERA)
    for x, y in [(6, 7), (16, 5), (25, 8), (8, 22), (20, 21)]:
        d.rect(x, y, x + 4, y + 4, hexa("#e8c040"))
        d.rect(x + 1, y + 5, x + 3, y + 6, hexa("#c8a030"))
        d.rect(x, y + 7, x + 4, y + 8, MADERA_OSC)
    d.linea(5, 4, 9, 14, (255, 255, 255, 120))
    d.sombra_piso(1, 34, 38)
    d.sombra_piso(2, 33, 39)
    d.guardar("vitrina_trofeos")


def camilla():
    d = Dibujo(48, 26)
    d.caja(2, 6, 45, 12, BLANCO)
    d.rect(3, 7, 12, 11, hexa("#e8eef8"))
    d.rect(14, 6, 45, 12, hexa("#c8e0f0"))
    d.linea(14, 9, 45, 9, oscuro(hexa("#c8e0f0"), 0.8))
    d.rect(4, 13, 5, 23, hexa("#8a8e96"))
    d.rect(42, 13, 43, 23, hexa("#8a8e96"))
    d.sombra_piso(2, 45, 24)
    d.sombra_piso(3, 44, 25)
    d.guardar("camilla")


def botiquin():
    d = Dibujo(18, 16)
    d.caja(1, 1, 16, 14, BLANCO)
    d.rect(7, 4, 10, 11, hexa("#d83a3a"))
    d.rect(4, 6, 13, 9, hexa("#d83a3a"))
    d.guardar("botiquin")






def silla_simple():
    d = Dibujo(16, 24)
    d.caja(2, 1, 13, 9, MADERA)
    d.caja(2, 11, 13, 14, MADERA_CLARA)
    d.rect(3, 15, 4, 22, MADERA_OSC)
    d.rect(11, 15, 12, 22, MADERA_OSC)
    d.sombra_piso(2, 13, 23)
    d.guardar("silla_simple")



def hornillo():
    d = Dibujo(30, 26)
    d.caja(2, 8, 27, 23, hexa("#d8d8dc"))
    d.rect(4, 9, 25, 11, hexa("#3a3a40"))
    for x in [7, 18]:
        d.elipse(x, 9, x + 5, 11, hexa("#1a1a20"))
    d.rect(4, 14, 25, 21, hexa("#5a5a60"))
    d.rect(6, 16, 23, 19, hexa("#2a2a30"))
    d.elipse(16, 2, 25, 9, hexa("#8a8a90"), hexa("#4a4a50"))
    d.linea(14, 5, 16, 5, hexa("#4a4a50"))
    d.sombra_piso(2, 27, 24)
    d.sombra_piso(3, 26, 25)
    d.guardar("hornillo")


def colgador_ropa():
    d = Dibujo(30, 36)
    d.rect(2, 3, 27, 4, hexa("#8a8e96"))
    d.rect(3, 5, 4, 32, hexa("#8a8e96"))
    d.rect(25, 5, 26, 32, hexa("#8a8e96"))
    d.rect(1, 33, 6, 34, hexa("#5a5e66"))
    d.rect(23, 33, 28, 34, hexa("#5a5e66"))
    for i, c in enumerate(["#e8a0b0", "#a0c8e8", "#f4e0a0", "#c0a8e0"]):
        x = 6 + i * 5
        d.px(x + 2, 5, hexa("#5a5e66"))
        d.d.polygon([(x, 7), (x + 5, 7), (x + 5, 24 - i % 2 * 3), (x, 24 - i % 2 * 3)], fill=hexa(c))
        d.linea(x, 7, x, 24 - i % 2 * 3, oscuro(hexa(c), 0.7))
    d.sombra_piso(1, 28, 35)
    d.guardar("colgador_ropa")


def mesa_redonda_cafe():
    d = Dibujo(30, 24)
    d.elipse(1, 1, 28, 11, hexa("#f4f0e8"), oscuro(hexa("#f4f0e8"), 0.55))
    d.rect(13, 11, 16, 20, hexa("#5a5a60"))
    d.rect(8, 20, 21, 21, hexa("#5a5a60"))
    d.caja(9, 3, 12, 6, hexa("#e8e0d0"))
    d.elipse(17, 3, 22, 7, hexa("#e8c8a0"))
    d.sombra_piso(4, 25, 22)
    d.guardar("mesa_cafe")



def maletas():
    d = Dibujo(26, 26)
    d.caja(2, 10, 15, 24, hexa("#3a5a8a"))
    d.rect(6, 7, 11, 9, hexa("#2a2a30"))
    d.caja(14, 4, 23, 24, hexa("#c84a3a"))
    d.rect(17, 1, 20, 3, hexa("#2a2a30"))
    d.linea(14, 14, 23, 14, oscuro(hexa("#c84a3a"), 0.6))
    d.sombra_piso(2, 24, 25)
    d.guardar("maletas")


def escalera_subida():
    d = Dibujo(40, 64)
    m = hexa("#a8744a")
    d.rect(0, 0, 39, 63, (0, 0, 0, 0))
    for i in range(9):
        y = 6 + i * 6
        d.rect(4, y, 35, y + 1, claro(m, 0.15))
        d.rect(4, y + 2, 35, y + 5, oscuro(m, 0.7))
        d.linea(4, y + 5, 35, y + 5, oscuro(m, 0.5))
    d.rect(1, 2, 3, 62, MADERA_OSC)
    d.rect(36, 2, 38, 62, MADERA_OSC)
    d.rect(1, 0, 3, 2, claro(MADERA_OSC, 0.2))
    d.rect(36, 0, 38, 2, claro(MADERA_OSC, 0.2))
    d.rect(4, 0, 35, 4, (30, 20, 16, 255))
    d.sombra_piso(1, 38, 63)
    d.guardar("escalera_subida")


def escalera_bajada():
    d = Dibujo(44, 40)
    d.rect(0, 0, 43, 39, MADERA_OSC)
    d.rect(3, 3, 40, 36, (24, 16, 12, 255))
    m = hexa("#a8744a")
    for i in range(5):
        y = 4 + i * 6
        tono = oscuro(m, 0.55 + i * 0.09)
        d.rect(5, y, 38, y + 4, tono)
        d.linea(5, y, 38, y, claro(tono, 0.2))
    d.rect(0, 0, 2, 39, hexa("#7a4e2e"))
    d.rect(41, 0, 43, 39, hexa("#7a4e2e"))
    for x in range(0, 44, 6):
        d.rect(x, 0, x + 1, 2, hexa("#7a4e2e"))
    d.linea(0, 0, 43, 0, claro(hexa("#7a4e2e"), 0.3))
    d.guardar("escalera_bajada")



if __name__ == "__main__":
    os.makedirs(SALIDA, exist_ok=True)
    reloj_pared()
    calendario()
    pergamino()
    foto_familia()
    poster("poster_beisbol", "#3a6aa8", "beisbol")
    poster("poster_ramen", "#f4d040", "ramen")
    poster("poster_idol", "#f8d0e0", "idol")
    poster("poster_montana", "#c8e0f0", "montana")
    red_pesca()
    tablon_avisos()
    horario_clases()
    dibujos_ninos()
    noren("noren_cocina", "#2a4a8a")
    noren("noren_rojo", "#b83a3a")
    estante_pared("repisa_tazas", ["taza", "taza", "tetera", "taza", "planta"])
    estante_pared("repisa_daruma", ["daruma", "libro", "maneki"])
    estante_pared("repisa_trofeos", ["trofeo", "trofeo", "planta", "libro"])
    estante_pared("repisa_frascos", ["bote", "bote", "bote", "planta", "bote"])
    kamidana()
    cuadro("cuadro_mar", "#a8d8f0", "#3a7ac8")
    cuadro("cuadro_campo", "#c8e8f8", "#6aa84a")
    espejo_pared()
    mapa_mundo()
    partituras()
    alfombra("alfombra_redonda", 52, 30, "#d8c8a0", "#a88a5a", True)
    alfombra("alfombra_roja", 64, 36, "#b84a4a", "#7a2a2a")
    alfombra("alfombra_azul", 60, 34, "#4a6a9a", "#2a3a5a")
    alfombra("alfombra_verde", 56, 32, "#6a9a5a", "#3a5a3a", True)
    alfombra("alfombra_rosa", 54, 30, "#e8a8b8", "#b8788a", True)
    zabuton("zabuton_rojo", "#c84a4a")
    zabuton("zabuton_azul", "#3a5a9a")
    zabuton("zabuton_verde", "#4a8a5a")
    zabuton("zabuton_naranja", "#e08a3a")
    zabuton("zabuton_morado", "#7a5a9a")
    chabudai()
    kotatsu("kotatsu_naranja", "#e08a3a")
    kotatsu("kotatsu_azul", "#4a6aa8")
    estanteria("estante_libros_alto", 32, 46, "#8a5a34", 4)
    estanteria("estante_libros_bajo", 40, 30, "#a87a4a", 2)
    estanteria("estante_frascos", 36, 40, "#8a6040", 3, "frascos")
    estanteria("estante_sake", 34, 38, "#5a3a24", 3, "sake")
    estanteria("estante_juguetes", 40, 30, "#c8945a", 2, "juguetes")
    estanteria("estante_ropa", 40, 40, "#c8a87a", 3, "ropa")
    florero()
    maceta("ficus", "#4a9a4a")
    maceta("maceta_flores", "#6ab05a")
    lampara_pie()
    guitarra()
    nevera_portatil()
    botas()
    caja_aparejos()
    maquina_coser()
    kimono_percha()
    olla_ramen()
    caja_cervezas()
    katanakake()
    jarron()
    escritorio_profe()
    consola_tv()
    puf("puf_morado", "#7a5aa8")
    puf("puf_amarillo", "#e8c040")
    tambor_taiko()
    xilofono()
    atril()
    caballete()
    mesa_arte()
    getabako()
    bebedero_escuela()
    vitrina_trofeos()
    camilla()
    botiquin()
    silla_simple()
    hornillo()
    colgador_ropa()
    mesa_redonda_cafe()
    maletas()
    escalera_subida()
    escalera_bajada()
    print("listo")
