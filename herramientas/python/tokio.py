# Genera el mapa de Tokio (Harajuku): suelo, edificios, cosas de la calle y la escena.
# Uso: python tokio.py  (desde esta carpeta)
import numpy as np
from PIL import Image, ImageDraw, ImageFont

MAPAS = "../../assets/sprites/mapas/"
OBJETOS = "../../assets/sprites/objetos/"
AN, AL = 720, 480
LETRA = ImageFont.truetype("/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc", 10, index=0)
LETRA_CHICA = ImageFont.truetype("/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc", 9, index=0)
rng = np.random.default_rng(3)

ACERA_Y = 176
CALLE_Y = 240
CALLE_FIN = 320
PLAZA_Y = 356
CRUCES = [150, 470]
ANCHO_CRUCE = 46


def c(h, a=255):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def oscuro(col, f=0.7):
    return (int(col[0] * f), int(col[1] * f), int(col[2] * f), col[3])


def claro(col, f=0.25):
    return (int(col[0] + (255 - col[0]) * f), int(col[1] + (255 - col[1]) * f), int(col[2] + (255 - col[2]) * f), col[3])


def texto(d, x, y, t, col, chica=False):
    d.fontmode = "1"
    d.text((x, y), t, font=LETRA_CHICA if chica else LETRA, fill=col)


def ancho_texto(t, chica=False):
    caja = (LETRA_CHICA if chica else LETRA).getbbox(t)
    return caja[2] - caja[0]


# ---------------- suelo ----------------

def baldosas(d, x0, y0, x1, y1, base, linea, tam=16):
    d.rectangle((x0, y0, x1, y1), fill=base)
    for y in range(y0, y1 + 1, tam):
        d.line((x0, y, x1, y), fill=linea)
    for y in range(y0, y1, tam):
        desfase = (y // tam % 2) * (tam // 2)
        for x in range(x0 + desfase, x1 + 1, tam):
            d.line((x, y, x, min(y1, y + tam - 1)), fill=linea)


def fondo():
    img = Image.new("RGBA", (AN, AL), c("#5a5a66"))
    d = ImageDraw.Draw(img)
    for y in range(0, 70):
        t = y / 70
        d.line((0, y, AN, y), fill=(int(150 + 60 * t), int(190 + 30 * t), int(230 + 10 * t), 255))
    for x0 in range(0, AN, 34):
        alto = int(rng.integers(40, 110))
        col = c("#8a96b0") if (x0 // 34) % 2 else c("#7a86a2")
        d.rectangle((x0, 70 - alto // 2, x0 + 30, ACERA_Y), fill=col)
        for wy in range(70 - alto // 2 + 4, ACERA_Y, 7):
            for wx in range(x0 + 3, x0 + 28, 6):
                if rng.random() < 0.3:
                    d.rectangle((wx, wy, wx + 2, wy + 2), fill=c("#c8d4e8"))
    d.line((546, 4, 546, 60), fill=c("#d84a3a"))
    d.polygon([(538, 60), (546, 6), (554, 60)], outline=c("#d84a3a"))
    for y in range(14, 60, 8):
        d.line((546 - (y - 6) // 7, y, 546 + (y - 6) // 7, y), fill=c("#f4f0e8"))
    d.rectangle((0, 150, AN, ACERA_Y), fill=c("#4a4a54"))

    baldosas(d, 0, ACERA_Y, AN - 1, CALLE_Y - 5, c("#c8c4bc"), c("#b0aca4"))
    for x in range(0, AN, 4):
        if not any(cx - 2 <= x <= cx + ANCHO_CRUCE + 2 for cx in CRUCES):
            d.rectangle((x, CALLE_Y - 12, x + 1, CALLE_Y - 11), fill=c("#e8c840"))
    for cx in CRUCES:
        for y in range(CALLE_Y - 16, CALLE_Y - 6, 4):
            for x in range(cx + 4, cx + ANCHO_CRUCE - 4, 4):
                d.point((x, y), fill=c("#e8c840"))
    d.rectangle((0, CALLE_Y - 4, AN, CALLE_Y - 1), fill=c("#8a8a90"))
    d.line((0, CALLE_Y - 4, AN, CALLE_Y - 4), fill=c("#a8a8b0"))

    asfalto = c("#4a4a52")
    d.rectangle((0, CALLE_Y, AN, CALLE_FIN), fill=asfalto)
    for i in range(1800):
        x, y = int(rng.integers(0, AN)), int(rng.integers(CALLE_Y, CALLE_FIN))
        d.point((x, y), fill=c("#55555e") if i % 2 else c("#42424a"))
    medio = (CALLE_Y + CALLE_FIN) // 2
    for x in range(0, AN, 28):
        if any(cx - 10 <= x + 16 and x <= cx + ANCHO_CRUCE + 10 for cx in CRUCES):
            continue
        d.rectangle((x, medio - 1, x + 15, medio), fill=c("#f4f0e8"))
    for y in [CALLE_Y + 3, CALLE_FIN - 4]:
        for x in range(0, AN):
            if not any(cx - 6 <= x <= cx + ANCHO_CRUCE + 6 for cx in CRUCES):
                d.point((x, y), fill=c("#d8d8d8"))
    for cx in CRUCES:
        for y in range(CALLE_Y + 6, CALLE_FIN - 6, 9):
            d.rectangle((cx, y, cx + ANCHO_CRUCE - 1, y + 4), fill=c("#f4f4f0"))
        for x in [cx - 8, cx + ANCHO_CRUCE + 6]:
            d.rectangle((x, CALLE_Y + 6, x + 1, CALLE_FIN - 7), fill=c("#f4f4f0"))

    d.rectangle((0, CALLE_FIN, AN, CALLE_FIN + 3), fill=c("#8a8a90"))
    d.line((0, CALLE_FIN + 3, AN, CALLE_FIN + 3), fill=c("#6a6a70"))
    baldosas(d, 0, CALLE_FIN + 4, AN - 1, PLAZA_Y - 1, c("#c8c4bc"), c("#b0aca4"))
    for x in range(0, AN, 4):
        if not any(cx - 2 <= x <= cx + ANCHO_CRUCE + 2 for cx in CRUCES):
            d.rectangle((x, CALLE_FIN + 9, x + 1, CALLE_FIN + 10), fill=c("#e8c840"))

    ladrillo = c("#c89a7a")
    d.rectangle((0, PLAZA_Y, AN, AL), fill=ladrillo)
    for y in range(PLAZA_Y, AL, 6):
        d.line((0, y, AN, y), fill=c("#b08468"))
        desfase = (y // 6 % 2) * 6
        for x in range(desfase, AN, 12):
            d.line((x, y, x, y + 5), fill=c("#b08468"))
    d.ellipse((260, 372, 460, 472), fill=c("#d8b494"))
    d.ellipse((268, 377, 452, 467), fill=c("#e0c0a0"))
    for x0, y0, x1, y1 in [(10, 368, 150, 470), (570, 368, 710, 470)]:
        d.rounded_rectangle((x0, y0, x1, y1), 10, fill=c("#6a9a4a"), outline=c("#8a8a90"), width=2)
        for i in range(140):
            x, y = int(rng.integers(x0 + 4, x1 - 4)), int(rng.integers(y0 + 4, y1 - 4))
            d.point((x, y), fill=c("#7eb05a") if i % 2 else c("#5a8a3e"))
    for x, y in [(30, 380), (60, 455), (120, 392), (590, 450), (640, 385), (700, 440)]:
        for dx, dy, col in [(0, 0, "#e85a8a"), (2, 1, "#f4e060"), (-2, 1, "#f8f8f8")]:
            d.point((x + dx, y + dy), fill=c(col))
    return img


# ---------------- edificios ----------------

def ventanas(d, x0, y0, x1, y1, marco, vidrio, prob_luz=0.35, paso_x=10, paso_y=12, w=6, h=7):
    for y in range(y0, y1 - h, paso_y):
        for x in range(x0, x1 - w, paso_x):
            d.rectangle((x - 1, y - 1, x + w, y + h), fill=marco)
            col = c("#f8e08a") if rng.random() < prob_luz else vidrio
            d.rectangle((x, y, x + w - 1, y + h - 1), fill=col)
            d.line((x, y, x + 1, y), fill=claro(col, 0.5))
            d.line((x, y + h // 2, x + w - 1, y + h // 2), fill=oscuro(col, 0.85))


def techo(d, w, col):
    d.rectangle((0, 0, w - 1, 5), fill=oscuro(col, 0.8))
    d.line((0, 0, w - 1, 0), fill=claro(col, 0.3))
    for x in range(2, w - 2, 5):
        d.line((x, -1, x, 1), fill=c("#3a3a44"))


def toldo(d, x0, x1, y, col1, col2, alto=7):
    for x in range(x0, x1):
        col = col1 if (x - x0) // 5 % 2 == 0 else col2
        d.line((x, y, x, y + alto - 2), fill=col)
        if (x - x0) % 5 in (1, 2, 3):
            d.point((x, y + alto - 1), fill=col)
    d.line((x0, y, x1 - 1, y), fill=oscuro(col1, 0.7))


def puerta_vidrio(d, x, y, w=16, h=18):
    d.rectangle((x - 1, y - 1, x + w, y + h), fill=c("#3a3a44"))
    d.rectangle((x, y, x + w - 1, y + h - 1), fill=c("#a8d4ec"))
    d.line((x + w // 2, y, x + w // 2, y + h - 1), fill=c("#3a3a44"))
    d.line((x + 2, y + 2, x + 4, y + 2), fill=c("#e8f6ff"))
    d.line((x + 2, y + 3, x + 2, y + 6), fill=c("#e8f6ff"))


def letrero(d, cx, y, t, fondo_c, letra_c="#ffffff", chica=False):
    w = ancho_texto(t, chica) + 8
    x = cx - w // 2
    d.rectangle((x - 1, y - 1, x + w, y + 13), fill=oscuro(fondo_c, 0.5))
    d.rectangle((x, y, x + w - 1, y + 12), fill=fondo_c)
    d.line((x, y, x + w - 1, y), fill=claro(fondo_c, 0.4))
    texto(d, x + 4, y - 2, t, c(letra_c), chica)


def neon_vertical(d, x, y, letras, col):
    d.rectangle((x - 1, y - 1, x + 12, y + len(letras) * 12 + 1), fill=c("#1a1a24"))
    for i, ch in enumerate(letras):
        texto(d, x + 1, y - 3 + i * 12, ch, col, True)


def edificio_moda():
    w, h = 96, 150
    img = Image.new("RGBA", (w, h + 16))
    d = ImageDraw.Draw(img)
    base = c("#e8d8e0")
    d.rectangle((0, 16, w - 1, h + 15), fill=base)
    d.rectangle((0, 16, 3, h + 15), fill=claro(base, 0.3))
    d.rectangle((w - 4, 16, w - 1, h + 15), fill=oscuro(base, 0.85))
    d.rectangle((0, 16, w - 1, 21), fill=oscuro(base, 0.8))
    d.rectangle((6, 6, 18, 16), fill=c("#d8d8dc"))
    d.ellipse((6, 3, 18, 9), fill=c("#e8e8ec"))
    ventanas(d, 8, 28, w - 14, h - 26, c("#b8a8b0"), c("#8aa8c8"), 0.25, 12, 14, 7, 8)
    neon_vertical(d, w - 14, 30, ["ふ", "く", "や"], c("#ff8ac8"))
    toldo(d, 4, w - 4, h - 22, c("#e8508a"), c("#f8f0f4"), 8)
    d.rectangle((6, h - 13, 34, h + 13), fill=c("#3a3a44"))
    d.rectangle((7, h - 12, 33, h + 12), fill=c("#c8e4f4"))
    for x, col in [(13, "#e8508a"), (25, "#50a0e8")]:
        d.ellipse((x - 2, h - 10, x + 2, h - 6), fill=c("#f2d0b0"))
        d.polygon([(x - 4, h + 8), (x, h - 6), (x + 4, h + 8)], fill=c(col))
    d.rectangle((62, h - 13, w - 7, h + 13), fill=c("#3a3a44"))
    d.rectangle((63, h - 12, w - 8, h + 12), fill=c("#c8e4f4"))
    for x in range(66, w - 10, 5):
        d.rectangle((x, h - 6, x + 3, h + 6), fill=c(["#f8c040", "#a8e070", "#e870a0", "#70a0f0"][(x // 5) % 4]))
    puerta_vidrio(d, 40, h - 4, 16, 18)
    letrero(d, 48, h - 38, "ふくや", c("#e8508a"))
    return img


def edificio_cafe():
    w, h = 96, 124
    img = Image.new("RGBA", (w, h + 16))
    d = ImageDraw.Draw(img)
    base = c("#c8a888")
    d.rectangle((0, 16, w - 1, h + 15), fill=base)
    for y in range(20, h, 4):
        d.line((0, y, w - 1, y), fill=oscuro(base, 0.92))
        for x in range((y // 4 % 2) * 6, w, 12):
            d.line((x, y, x, y + 3), fill=oscuro(base, 0.92))
    d.rectangle((0, 16, w - 1, 21), fill=c("#5a4a3a"))
    d.rectangle((w - 4, 16, w - 1, h + 15), fill=oscuro(base, 0.85))
    for x in [8, 36, 64]:
        d.rectangle((x, 30, x + 22, 52), fill=c("#3a2a22"))
        d.rectangle((x + 2, 32, x + 20, 50), fill=c("#f8e08a") if x != 36 else c("#8aa8c8"))
        d.line((x + 11, 32, x + 11, 50), fill=c("#3a2a22"))
        d.rectangle((x - 1, 52, x + 23, 55), fill=c("#4a7a4a"))
        for fx in range(x + 1, x + 23, 3):
            d.point((fx, 51), fill=c("#e85a6a"))
    ventanas(d, 10, 66, w - 8, h - 30, c("#5a4a3a"), c("#8aa8c8"), 0.5, 14, 14, 9, 8)
    toldo(d, 2, w - 2, h - 22, c("#3a8a5a"), c("#f4f0e0"), 9)
    d.rectangle((6, h - 12, 36, h + 13), fill=c("#3a2a22"))
    d.rectangle((7, h - 11, 35, h + 12), fill=c("#f8e0b0"))
    d.rectangle((60, h - 12, w - 7, h + 13), fill=c("#3a2a22"))
    d.rectangle((61, h - 11, w - 8, h + 12), fill=c("#f8e0b0"))
    for x in [14, 26, 68, 80]:
        d.rectangle((x, h + 2, x + 3, h + 6), fill=c("#f4f4f0"))
        d.point((x + 1, h), fill=c("#c8a888"))
    puerta_vidrio(d, 40, h - 4, 16, 18)
    letrero(d, 48, h - 40, "カフェ", c("#3a8a5a"))
    d.rectangle((86, h - 4, 94, h + 12), fill=c("#2a2a2a"))
    texto(d, 87, h - 4, "♨", c("#f4f4f0"), True)
    return img


def edificio_juegos():
    w, h = 100, 160
    img = Image.new("RGBA", (w, h + 16))
    d = ImageDraw.Draw(img)
    base = c("#5a4a7a")
    d.rectangle((0, 16, w - 1, h + 15), fill=base)
    d.rectangle((w - 4, 16, w - 1, h + 15), fill=oscuro(base, 0.8))
    d.rectangle((0, 16, w - 1, 21), fill=oscuro(base, 0.7))
    d.rectangle((w - 26, 4, w - 8, 16), fill=c("#b8bcc4"))
    for x in range(w - 24, w - 9, 3):
        d.line((x, 6, x, 15), fill=c("#8a8e96"))
    ventanas(d, 8, 30, w - 22, h - 30, c("#3a2a5a"), c("#6a8ab8"), 0.45, 11, 13, 7, 8)
    neon_vertical(d, w - 18, 26, ["ゲ", "ー", "ム"], c("#80f8ff"))
    d.rectangle((2, h - 34, w - 3, h - 22), fill=c("#2a2238"))
    for x in range(4, w - 4, 6):
        d.ellipse((x, h - 32, x + 3, h - 29), fill=c(["#ff5a8a", "#ffe05a", "#5af0ff", "#8aff6a"][(x // 6) % 4]))
        d.ellipse((x + 3, h - 27, x + 6, h - 24), fill=c(["#5af0ff", "#8aff6a", "#ff5a8a", "#ffe05a"][(x // 6) % 4]))
    d.rectangle((4, h - 18, w - 5, h + 13), fill=c("#1e1a2a"))
    for x in range(8, 36, 9):
        d.rectangle((x, h - 14, x + 6, h + 10), fill=c("#3a3a5a"))
        d.rectangle((x + 1, h - 13, x + 5, h - 6), fill=c(["#5af0ff", "#ff5a8a", "#ffe05a"][(x // 9) % 3]))
        d.rectangle((x + 2, h - 3, x + 4, h - 2), fill=c("#ff5a5a"))
    for x in range(64, w - 8, 9):
        d.rectangle((x, h - 14, x + 6, h + 10), fill=c("#e8508a"))
        d.rectangle((x + 1, h - 13, x + 5, h - 5), fill=c("#c8e4f4"))
        d.ellipse((x + 2, h - 10, x + 4, h - 8), fill=c("#f8e060"))
    puerta_vidrio(d, 42, h - 4, 16, 18)
    letrero(d, 50, h - 48, "ゲームセンター", c("#2a2238"), "#ffe05a", True)
    return img


def edificio_ramen():
    w, h = 82, 96
    img = Image.new("RGBA", (w, h + 16))
    d = ImageDraw.Draw(img)
    madera = c("#8a5a3a")
    d.polygon([(0, 30), (w // 2, 14), (w - 1, 30)], fill=c("#3a3a4a"))
    d.rectangle((0, 30, w - 1, 34), fill=c("#2a2a36"))
    d.rectangle((2, 34, w - 3, h + 15), fill=madera)
    for x in range(4, w - 3, 6):
        d.line((x, 36, x, h + 14), fill=oscuro(madera, 0.85))
    d.rectangle((10, 42, 34, 60), fill=c("#2a1a12"))
    d.rectangle((12, 44, 32, 58), fill=c("#f8e0a0"))
    for x in range(14, 32, 4):
        d.line((x, 44, x, 58), fill=c("#8a5a3a"))
    d.rectangle((48, 42, 72, 60), fill=c("#2a1a12"))
    d.rectangle((50, 44, 70, 58), fill=c("#f8e0a0"))
    for x in range(52, 70, 4):
        d.line((x, 44, x, 58), fill=c("#8a5a3a"))
    letrero(d, w // 2, 66, "ラーメン", c("#c83a32"), "#fff4d0")
    d.rectangle((2, h - 14, w - 3, h - 12), fill=c("#2a1a12"))
    for i, x in enumerate(range(18, 64, 12)):
        d.rectangle((x, h - 12, x + 10, h + 2), fill=c("#1e2a4a"))
        texto(d, x + 1, h - 13, ["ら", "ー", "め", "ん"][i], c("#f4f0e8"), True)
    d.rectangle((18, h + 2, 63, h + 13), fill=c("#3a2a1a"))
    d.rectangle((20, h + 3, 61, h + 12), fill=c("#f8d890"))
    for x in [6, 72]:
        d.ellipse((x - 4, h - 10, x + 4, h + 2), fill=c("#d83a32"))
        d.line((x - 4, h - 4, x + 4, h - 4), fill=c("#8a1a1a"))
        d.line((x, h - 13, x, h - 10), fill=c("#2a2a2a"))
    return img


def edificio_oficina():
    w, h = 96, 176
    img = Image.new("RGBA", (w, h + 16))
    d = ImageDraw.Draw(img)
    base = c("#6a8aa8")
    d.rectangle((0, 16, w - 1, h + 15), fill=c("#4a5a6a"))
    for y in range(22, h - 22, 8):
        d.rectangle((3, y, w - 4, y + 5), fill=base)
        d.line((3, y, w - 4, y), fill=claro(base, 0.3))
        for x in range(3, w - 4, 12):
            d.line((x, y, x, y + 5), fill=c("#4a5a6a"))
        if rng.random() < 0.5:
            x = int(rng.integers(0, 7)) * 12 + 4
            d.rectangle((x, y + 1, x + 10, y + 4), fill=c("#f8e08a"))
    d.polygon([(10, 24), (30, 24), (6, 90)], fill=(255, 255, 255, 40))
    d.rectangle((0, 16, w - 1, 20), fill=c("#3a4a5a"))
    d.rectangle((40, 4, 56, 16), fill=c("#8a8e96"))
    d.line((48, 0, 48, 4), fill=c("#8a8e96"))
    d.point((48, 3), fill=c("#ff3a3a"))
    d.rectangle((0, h - 22, w - 1, h + 15), fill=c("#3a4250"))
    d.rectangle((6, h - 16, w - 7, h + 13), fill=c("#a8c8dc"))
    for x in range(6, w - 6, 14):
        d.line((x, h - 16, x, h + 13), fill=c("#3a4250"))
    puerta_vidrio(d, 40, h - 4, 16, 18)
    letrero(d, 48, h - 34, "オフィス", c("#3a4250"), "#e8f0f8", True)
    return img


def estacion_tokio():
    w, h = 176, 130
    img = Image.new("RGBA", (w, h + 16))
    d = ImageDraw.Draw(img)
    ladrillo = c("#b8583a")
    d.rectangle((0, 40, w - 1, h + 15), fill=ladrillo)
    for y in range(42, h + 14, 4):
        d.line((0, y, w - 1, y), fill=oscuro(ladrillo, 0.88))
        for x in range((y // 4 % 2) * 4, w, 8):
            d.line((x, y, x, y + 3), fill=oscuro(ladrillo, 0.88))
    for y in [40, 70, 100]:
        d.rectangle((0, y, w - 1, y + 3), fill=c("#f0e8d8"))
    for x0, x1 in [(4, 50), (126, 172)]:
        d.polygon([(x0, 40), ((x0 + x1) // 2, 26), (x1, 40)], fill=c("#4a5a5a"))
        d.line((x0, 40, (x0 + x1) // 2, 26), fill=c("#6a7a7a"))
    d.ellipse((62, 8, 114, 52), fill=c("#4a6a6a"))
    d.rectangle((62, 30, 114, 44), fill=c("#4a6a6a"))
    d.line((88, 4, 88, 10), fill=c("#d8b040"))
    d.ellipse((86, 2, 90, 6), fill=c("#d8b040"))
    for x in range(66, 112, 6):
        d.line((x, 30, x + 2, 14), fill=c("#5a7a7a"))
    for fila_y in [48, 78]:
        for x in range(8, w - 8, 14):
            if 70 <= x <= 102:
                continue
            d.rectangle((x, fila_y, x + 8, fila_y + 14), fill=c("#f0e8d8"))
            d.rectangle((x + 1, fila_y + 1, x + 7, fila_y + 13), fill=c("#f8e08a") if rng.random() < 0.4 else c("#7a98b8"))
            d.line((x + 4, fila_y + 1, x + 4, fila_y + 13), fill=c("#f0e8d8"))
    d.ellipse((78, 50, 98, 70), fill=c("#f4f0e8"), outline=c("#3a3a3a"))
    d.line((88, 60, 88, 53), fill=c("#2a2a2a"))
    d.line((88, 60, 93, 60), fill=c("#2a2a2a"))
    d.rectangle((60, h - 30, 116, h + 15), fill=c("#f0e8d8"))
    d.rectangle((66, h - 24, 110, h + 15), fill=c("#3a3a44"))
    d.pieslice((66, h - 34, 110, h - 14), 180, 360, fill=c("#3a3a44"))
    puerta_vidrio(d, 72, h - 4, 32, 19)
    letrero(d, 88, h - 46, "とうきょうえき", c("#2a4a8a"), "#ffffff", True)
    d.rectangle((6, h - 6, 52, h + 13), fill=c("#3a3a44"))
    d.rectangle((7, h - 5, 51, h + 12), fill=c("#c8e4f4"))
    d.rectangle((124, h - 6, 170, h + 13), fill=c("#3a3a44"))
    d.rectangle((125, h - 5, 169, h + 12), fill=c("#c8e4f4"))
    texto(d, 128, h - 6, "JR", c("#3a9a4a"))
    return img


# ---------------- cosas de la calle ----------------

def arbol_ciudad():
    img = Image.new("RGBA", (30, 44))
    d = ImageDraw.Draw(img)
    d.rectangle((9, 36, 20, 42), fill=c("#6a6a70"))
    d.rectangle((10, 37, 19, 41), fill=c("#4a3a2a"))
    d.rectangle((13, 24, 16, 38), fill=c("#6a4a2a"))
    for x0, y0, x1, y1 in [(2, 8, 18, 24), (11, 4, 28, 22), (4, 0, 22, 16), (8, 14, 26, 30)]:
        d.ellipse((x0, y0, x1, y1), fill=c("#3a7a3a"))
        d.ellipse((x0 + 2, y0 + 1, x1 - 3, y1 - 4), fill=c("#4e9a46"))
        d.point((x0 + 5, y0 + 4), fill=c("#7ac06a"))
    return img


def fuente():
    img = Image.new("RGBA", (72, 52))
    d = ImageDraw.Draw(img)
    d.ellipse((0, 20, 71, 51), fill=c("#9a9aa4"))
    d.ellipse((3, 22, 68, 47), fill=c("#4a9ad8"))
    d.ellipse((10, 26, 61, 43), fill=c("#6ab4e8"))
    d.rectangle((32, 14, 39, 34), fill=c("#b8b8c0"))
    d.ellipse((24, 10, 47, 20), fill=c("#9a9aa4"))
    d.ellipse((27, 11, 44, 18), fill=c("#6ab4e8"))
    for x, y in [(35, 2), (30, 5), (41, 5), (25, 9), (46, 9)]:
        d.rectangle((x, y, x + 1, y + 3), fill=c("#d8f0ff"))
    for x, y in [(16, 32), (52, 36), (30, 40)]:
        d.line((x, y, x + 4, y), fill=c("#d8f0ff"))
    return img


def parada_bus():
    img = Image.new("RGBA", (20, 40))
    d = ImageDraw.Draw(img)
    d.rectangle((9, 12, 10, 38), fill=c("#8a8e96"))
    d.ellipse((2, 0, 17, 15), fill=c("#2a7ac8"), outline=c("#1a4a8a"))
    texto(d, 4, -1, "バ", c("#ffffff"), True)
    d.rectangle((5, 18, 14, 28), fill=c("#f4f4f0"), outline=c("#5a5a60"))
    for y in [20, 23, 26]:
        d.line((7, y, 12, y), fill=c("#8a8a90"))
    d.rectangle((5, 37, 14, 39), fill=c("#5a5a60"))
    return img


def mesa_terraza():
    img = Image.new("RGBA", (30, 40))
    d = ImageDraw.Draw(img)
    d.polygon([(1, 14), (15, 2), (29, 14)], fill=c("#3a8a5a"))
    for x in range(3, 28, 6):
        d.line((x, 14, 15, 2), fill=c("#f4f0e0"))
    d.line((1, 14, 29, 14), fill=c("#2a6a4a"))
    d.rectangle((14, 14, 15, 30), fill=c("#5a5a60"))
    d.ellipse((5, 28, 24, 34), fill=c("#f4f0e8"), outline=c("#8a8a90"))
    d.rectangle((9, 27, 11, 29), fill=c("#c87a4a"))
    for x in [2, 24]:
        d.rectangle((x, 30, x + 4, 33), fill=c("#3a3a44"))
        d.rectangle((x, 34, x + 1, 39), fill=c("#3a3a44"))
        d.rectangle((x + 3, 34, x + 4, 39), fill=c("#3a3a44"))
    return img


def letrero_calle(t):
    w = ancho_texto(t, True) + 8
    img = Image.new("RGBA", (max(w, 12), 34))
    d = ImageDraw.Draw(img)
    cx = img.width // 2
    d.rectangle((cx - 1, 12, cx, 33), fill=c("#8a8e96"))
    d.rectangle((0, 0, img.width - 1, 12), fill=c("#2a5aa8"), outline=c("#f4f4f0"))
    texto(d, 4, -1, t, c("#ffffff"), True)
    return img


def maceta_flores():
    img = Image.new("RGBA", (26, 18))
    d = ImageDraw.Draw(img)
    d.rectangle((1, 8, 24, 16), fill=c("#8a8a90"))
    d.rectangle((2, 9, 23, 15), fill=c("#a8a8b0"))
    for x in range(3, 23, 3):
        d.ellipse((x - 2, 2 + (x % 2) * 2, x + 2, 8), fill=c("#4e9a46"))
        d.point((x, 4 + (x % 2) * 2), fill=c(["#e85a8a", "#f4e060", "#f8f8f8", "#a85ae8"][(x // 3) % 4]))
    return img


def bolardos():
    img = Image.new("RGBA", (8, 14))
    d = ImageDraw.Draw(img)
    d.rectangle((2, 2, 5, 13), fill=c("#d8d8dc"))
    d.rectangle((2, 5, 5, 6), fill=c("#e8c840"))
    d.ellipse((1, 0, 6, 4), fill=c("#e8e8ec"))
    return img


# ---------------- la escena ----------------
# [textura, x, y, colisiones [[cx, cy, ancho, alto], ...]]

def col_edificio(w):
    return [[0, -6, w - 4, 12]]


ESCENA = [
    ["tokio_moda", 54, 178, col_edificio(96)],
    ["tokio_cafe", 160, 178, col_edificio(96)],
    ["tokio_juegos", 268, 178, col_edificio(100)],
    ["tokio_ramen", 368, 178, col_edificio(82)],
    ["tokio_oficina", 466, 178, col_edificio(96)],
    ["tokio_estacion", 620, 178, col_edificio(176)],
    ["fuente", 360, 432, [[0, -10, 64, 20]]],
    ["mesa_terraza", 124, 200, [[0, -3, 20, 6]]],
    ["mesa_terraza", 196, 200, [[0, -3, 20, 6]]],
    ["expendedora", 213, 190, [[0, -2, 12, 4]]],
    ["expendedora", 323, 190, [[0, -2, 12, 4]]],
    ["expendedora", 422, 190, [[0, -2, 12, 4]]],
    ["parada_bus", 690, 232, [[0, -1, 4, 2]]],
    ["letrero_harajuku", 108, 232, [[0, -1, 4, 2]]],
    ["bicicleta", 330, 226, []],
    ["bicicleta", 344, 226, []],
    ["banca", 296, 402, [[0, -2, 40, 4]]],
    ["banca", 424, 402, [[0, -2, 40, 4]]],
    ["banca", 296, 470, [[0, -2, 40, 4]]],
    ["banca", 424, 470, [[0, -2, 40, 4]]],
    ["yatai_fruta", 220, 410, [[0, -4, 40, 8]]],
    ["yatai_dango", 520, 410, [[0, -4, 40, 8]]],
    ["maceta_ciudad", 250, 372, [[0, -2, 22, 4]]],
    ["maceta_ciudad", 470, 372, [[0, -2, 22, 4]]],
]
for cx in CRUCES:
    ESCENA.append(["semaforo", cx - 12, CALLE_Y - 4, [[0, -2, 4, 3]]])
    ESCENA.append(["semaforo", cx + ANCHO_CRUCE + 12, CALLE_FIN + 14, [[0, -2, 4, 3]]])
    for x in [cx - 20, cx + ANCHO_CRUCE + 20]:
        ESCENA.append(["bolardo", x, CALLE_Y - 6, [[0, -1, 4, 2]]])
for x in [24, 236, 404, 548]:
    ESCENA.append(["farola", x, CALLE_Y - 6, [[0, -2, 4, 3]]])
for x in [84, 420, 640]:
    ESCENA.append(["farola", x, CALLE_FIN + 30, [[0, -2, 4, 3]]])
for x in [56, 360, 600]:
    ESCENA.append(["arbol_ciudad", x, CALLE_Y - 8, [[0, -3, 10, 6]]])
for x in [30, 240, 520, 690]:
    ESCENA.append(["arbol_ciudad", x, CALLE_FIN + 32, [[0, -3, 10, 6]]])
for x, y in [(40, 420), (110, 460), (80, 384), (600, 400), (680, 420), (630, 464)]:
    ESCENA.append(["sakura", x, y, [[0, -3, 8, 6]]])


def escena():
    texturas = []
    for o in ESCENA:
        if o[0] not in texturas:
            texturas.append(o[0])
    formas = []
    for o in ESCENA:
        for f in o[3]:
            if (f[2], f[3]) not in formas:
                formas.append((f[2], f[3]))
    lineas = ["[gd_scene load_steps=%d format=3]" % (2 + len(texturas) + len(formas) + 1), ""]
    lineas.append('[ext_resource type="Script" path="res://scripts/tokio.gd" id="1_r"]')
    lineas.append('[ext_resource type="Texture2D" path="res://assets/sprites/mapas/tokio.png" id="2_r"]')
    for i, t in enumerate(texturas):
        lineas.append('[ext_resource type="Texture2D" path="res://assets/sprites/objetos/%s.png" id="%d_r"]' % (t, i + 3))
    lineas.append("")
    for i, f in enumerate(formas):
        lineas.append('[sub_resource type="RectangleShape2D" id="RectangleShape2D_%d"]' % (i + 1))
        lineas.append("size = Vector2(%.1f, %.1f)" % f)
        lineas.append("")
    lineas += ['[node name="Tokio" type="Node2D"]', 'script = ExtResource("1_r")', "y_sort_enabled = true", ""]
    lineas += ['[node name="Suelo" type="Sprite2D" parent="."]', "z_index = -2", 'texture = ExtResource("2_r")', "centered = false", ""]
    lineas += ['[node name="Escenario" type="Node2D" parent="."]', "y_sort_enabled = true", ""]
    for o in ESCENA:
        t, x, y, cols = o
        alto = Image.open(OBJETOS + t + ".png").height
        nombre = "%s_%d_%d" % (t, x, y)
        lineas.append('[node name="%s" type="Sprite2D" parent="Escenario"]' % nombre)
        lineas.append("position = Vector2(%.1f, %.1f)" % (x, y))
        lineas.append('texture = ExtResource("%d_r")' % (texturas.index(t) + 3))
        lineas.append("offset = Vector2(0.0, %.1f)" % (-alto / 2 + 2))
        lineas.append("")
        if len(cols) > 0:
            lineas.append('[node name="Colision" type="StaticBody2D" parent="Escenario/%s"]' % nombre)
            lineas.append("")
        for k, f in enumerate(cols):
            lineas.append('[node name="Forma%s" type="CollisionShape2D" parent="Escenario/%s/Colision"]' % ("" if k == 0 else str(k + 1), nombre))
            lineas.append("position = Vector2(%.1f, %.1f)" % (f[0], f[1]))
            lineas.append('shape = SubResource("RectangleShape2D_%d")' % (formas.index((f[2], f[3])) + 1))
            lineas.append("")
    open("../../escenas/mapas/tokio.tscn", "w").write("\n".join(lineas))


if __name__ == "__main__":
    fondo().save(MAPAS + "tokio.png")
    edificio_moda().save(OBJETOS + "tokio_moda.png")
    edificio_cafe().save(OBJETOS + "tokio_cafe.png")
    edificio_juegos().save(OBJETOS + "tokio_juegos.png")
    edificio_ramen().save(OBJETOS + "tokio_ramen.png")
    edificio_oficina().save(OBJETOS + "tokio_oficina.png")
    estacion_tokio().save(OBJETOS + "tokio_estacion.png")
    arbol_ciudad().save(OBJETOS + "arbol_ciudad.png")
    fuente().save(OBJETOS + "fuente.png")
    parada_bus().save(OBJETOS + "parada_bus.png")
    mesa_terraza().save(OBJETOS + "mesa_terraza.png")
    letrero_calle("はらじゅく").save(OBJETOS + "letrero_harajuku.png")
    maceta_flores().save(OBJETOS + "maceta_ciudad.png")
    bolardos().save(OBJETOS + "bolardo.png")
    escena()
    print("listo")
