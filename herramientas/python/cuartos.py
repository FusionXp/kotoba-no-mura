# Fondos de cuartos: arregla paredes (Aoba, Yuki, escuela) y dibuja los cuartos nuevos de la escuela.
# Uso: python cuartos.py  (desde esta carpeta)
from PIL import Image, ImageDraw, ImageFont

CARPETA = "../../assets/sprites/interiores/"
LETRA = ImageFont.truetype("/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc", 9, index=0)
LETRA_GRANDE = ImageFont.truetype("/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc", 10, index=0)

YESO = (240, 236, 224, 255)
YESO_SOMBRA = (226, 220, 204, 255)
MADERA = (138, 96, 62, 255)
MADERA_OSC = (90, 58, 36, 255)
MADERA_CLARA = (176, 132, 90, 255)
ZOCALO = (168, 132, 94, 255)
NEGRO = (42, 32, 36, 255)


def abrir(nombre):
    return Image.open(CARPETA + nombre + ".png").convert("RGBA")


def texto(d, x, y, t, c, grande=False):
    d.fontmode = "1"
    d.text((x, y), t, font=LETRA_GRANDE if grande else LETRA, fill=c)


def ancho_texto(t, grande=False):
    caja = (LETRA_GRANDE if grande else LETRA).getbbox(t)
    return caja[2] - caja[0]


def pared(d, x0, x1, y0=0, y1=35, c=YESO):
    d.rectangle((x0, y0, x1, y1), fill=c)
    for x in range(x0, x1 + 1, 7):
        for y in range(y0 + 3, y1, 9):
            d.point((x + (y // 9) % 3, y), fill=YESO_SOMBRA if c == YESO else c)


def zocalo(d, x0, x1, y0=36, y1=47):
    d.rectangle((x0, y0, x1, y1), fill=ZOCALO)
    d.line((x0, y0, x1, y0), fill=(189, 162, 134, 255))
    d.line((x0, y1, x1, y1), fill=MADERA_OSC)


def pilar(d, x, y0=0, y1=47):
    d.rectangle((x, y0, x + 3, y1), fill=MADERA)
    d.line((x, y0, x, y1), fill=MADERA_CLARA)
    d.line((x + 3, y0, x + 3, y1), fill=MADERA_OSC)


def ventana(d, x0, y0, x1, y1):
    d.rectangle((x0, y0, x1, y1), fill=MADERA_OSC)
    d.rectangle((x0 + 2, y0 + 2, x1 - 2, y1 - 2), fill=(150, 200, 236, 255))
    alto = y1 - y0
    for i in range(alto // 2):
        d.line((x0 + 2, y0 + 2 + i, x1 - 2, y0 + 2 + i), fill=(150 + i * 3, 200 + i, 236, 255))
    d.polygon([(x0 + 2, y1 - 6), (x0 + (x1 - x0) // 3, y1 - 12), (x0 + (x1 - x0) * 2 // 3, y1 - 8), (x1 - 2, y1 - 13), (x1 - 2, y1 - 2), (x0 + 2, y1 - 2)], fill=(122, 138, 184, 255))
    d.rectangle((x0 + 2, y1 - 5, x1 - 2, y1 - 2), fill=(92, 130, 92, 255))
    medio = (x0 + x1) // 2
    d.line((medio, y0, medio, y1), fill=MADERA_OSC)
    d.line((x0 + 3, y0 + 3, x0 + 6, y0 + 3), fill=(230, 244, 255, 255))


def puerta_corrediza(d, x0, x1, cartel="", c=(196, 160, 112, 255), vidrio=True):
    d.rectangle((x0 - 2, 3, x1 + 2, 47), fill=MADERA_OSC)
    medio = (x0 + x1) // 2
    for a, b in [(x0, medio - 1), (medio, x1)]:
        d.rectangle((a, 5, b, 47), fill=c)
        d.line((a, 5, a, 47), fill=tuple(min(255, int(v * 1.12)) for v in c[:3]) + (255,))
        d.line((b, 5, b, 47), fill=tuple(int(v * 0.75) for v in c[:3]) + (255,))
        if vidrio:
            d.rectangle((a + 3, 9, b - 3, 24), fill=(170, 206, 226, 255))
            d.line((a + 3, 9, b - 3, 9), fill=(120, 150, 170, 255))
            d.line((a + 4, 11, a + 6, 11), fill=(230, 244, 255, 255))
        d.rectangle((a + 3, 32, b - 3, 33), fill=tuple(int(v * 0.8) for v in c[:3]) + (255,))
    d.rectangle((medio - 3, 26, medio - 2, 30), fill=NEGRO)
    if cartel != "":
        w = ancho_texto(cartel) + 6
        cx = medio - w // 2
        d.rectangle((cx, 0, cx + w, 11), fill=(248, 244, 232, 255), outline=MADERA_OSC)
        texto(d, cx + 3, -1, cartel, NEGRO)


def puerta_departamento(d, x0, x1, numero, nombre):
    d.rectangle((x0 - 2, 6, x1 + 2, 47), fill=MADERA_OSC)
    c = (168, 114, 70, 255)
    d.rectangle((x0, 8, x1, 47), fill=c)
    d.line((x0, 8, x0, 47), fill=(196, 140, 92, 255))
    d.rectangle((x0 + 3, 12, x1 - 3, 26), outline=(140, 92, 56, 255))
    d.rectangle((x0 + 3, 30, x1 - 3, 44), outline=(140, 92, 56, 255))
    d.rectangle((x1 - 5, 27, x1 - 3, 29), fill=(232, 192, 64, 255))
    d.rectangle(((x0 + x1) // 2 - 1, 34, (x0 + x1) // 2 + 1, 36), fill=(232, 192, 64, 255))
    w = ancho_texto(nombre) + 4
    cx = (x0 + x1) // 2 - w // 2
    d.rectangle((cx, 14, cx + w, 24), fill=(248, 244, 232, 255))
    texto(d, cx + 2, 13, nombre, NEGRO)


def piso_de(base, otro):
    img = base.copy()
    img.paste(otro.crop((0, 48, 320, 192)), (0, 48))
    return img


# ---------------- Aoba: pared nueva ----------------

def aoba():
    img = abrir("aoba")
    d = ImageDraw.Draw(img)
    pared(d, 8, 311, 3, 35)
    zocalo(d, 8, 311)
    d.rectangle((0, 0, 319, 2), fill=MADERA_OSC)
    for x in [8, 100, 196, 308]:
        pilar(d, x)
    ventana(d, 20, 8, 88, 32)
    d.rectangle((110, 7, 186, 33), fill=(176, 132, 90, 255), outline=MADERA_OSC)
    d.rectangle((113, 10, 183, 30), fill=(200, 160, 110, 255))
    w = ancho_texto("おしらせ", True)
    texto(d, 148 - w // 2, 9, "おしらせ", (40, 80, 160, 255), True)
    for x, y, c in [(116, 22, (248, 242, 224, 255)), (138, 21, (244, 224, 112, 255)), (158, 23, (168, 208, 240, 255))]:
        d.rectangle((x, y, x + 16, y + 6), fill=c)
        d.point((x + 8, y), fill=(200, 58, 58, 255))
    puerta_departamento(d, 206, 230, "101", "れい")
    puerta_departamento(d, 242, 266, "102", "りょう")
    puerta_departamento(d, 278, 302, "103", "しおり")
    img.save(CARPETA + "aoba.png")


# ---------------- Yuki: el cartel de dango entre dos pilares ----------------

def yuki():
    img = abrir("casa_yuki")
    yeso = img.getpixel((180, 40))
    columna = img.crop((128, 4, 132, 47))
    d = ImageDraw.Draw(img)
    d.rectangle((132, 4, 240, 46), fill=yeso)
    img.paste(columna, (192, 4))
    d = ImageDraw.Draw(img)
    rosa = (246, 196, 208, 255)
    d.line((138, 5, 186, 5), fill=MADERA_OSC)
    for x in [140, 156, 172]:
        d.rectangle((x, 6, x + 13, 30), fill=rosa)
        d.line((x + 13, 6, x + 13, 30), fill=(214, 150, 170, 255))
        d.line((x, 30, x + 13, 30), fill=(214, 150, 170, 255))
    for i, ch in enumerate(["だ", "ん", "ご"]):
        texto(d, 142 + i * 16, 10, ch, (160, 50, 80, 255), True)
    img.save(CARPETA + "casa_yuki.png")


# ---------------- escuela: puerta al pasillo ----------------

def escuela():
    img = abrir("escuela")
    d = ImageDraw.Draw(img)
    pared(d, 258, 311, 0, 35)
    zocalo(d, 258, 311)
    puerta_corrediza(d, 268, 302, "ろうか")
    img.save(CARPETA + "escuela.png")


def pasillo():
    img = abrir("escuela")
    d = ImageDraw.Draw(img)
    pared(d, 8, 311, 0, 35)
    zocalo(d, 8, 311)
    for x in [8, 108, 210, 308]:
        pilar(d, x, 0, 47)
    puerta_corrediza(d, 38, 78, "おんがくしつ")
    puerta_corrediza(d, 140, 180, "びじゅつしつ")
    puerta_corrediza(d, 242, 282, "ほけんしつ", (220, 220, 214, 255))
    for x0 in [86, 188, 290]:
        d.rectangle((x0, 8, x0 + 14, 22), fill=MADERA_OSC)
        d.rectangle((x0 + 2, 10, x0 + 12, 20), fill=(150, 200, 236, 255))
    img.save(CARPETA + "escuela_pasillo.png")


def musica():
    img = abrir("escuela")
    d = ImageDraw.Draw(img)
    pared(d, 68, 256, 0, 35)
    d.rectangle((92, 4, 248, 33), fill=(58, 90, 72, 255), outline=(106, 74, 48, 255))
    for fila in [9, 21]:
        for i in range(5):
            d.line((98, fila + i * 2, 242, fila + i * 2), fill=(200, 220, 206, 255))
    for x, y in [(110, 12), (124, 10), (138, 14), (156, 11), (176, 24), (192, 22), (210, 26), (226, 23)]:
        d.ellipse((x, y, x + 3, y + 2), fill=(240, 240, 230, 255))
        d.line((x + 3, y - 6, x + 3, y + 1), fill=(240, 240, 230, 255))
    texto(d, 98, 2, "♪", (240, 220, 120, 255))
    img.save(CARPETA + "salon_musica.png")


def arte():
    img = abrir("escuela")
    d = ImageDraw.Draw(img)
    pared(d, 68, 256, 0, 35)
    d.rectangle((96, 6, 244, 32), fill=(176, 132, 90, 255), outline=MADERA_OSC)
    d.rectangle((99, 9, 241, 29), fill=(200, 160, 110, 255))
    colores = [(248, 200, 200, 255), (200, 228, 248, 255), (248, 240, 180, 255), (210, 240, 200, 255), (232, 210, 248, 255), (248, 242, 224, 255)]
    for i in range(8):
        x = 103 + i * 17
        c = colores[i % len(colores)]
        d.rectangle((x, 11 + (i % 2) * 2, x + 13, 26 + (i % 2) * 2), fill=c)
        d.point((x + 6, 11 + (i % 2) * 2), fill=(200, 58, 58, 255))
        if i % 3 == 0:
            d.ellipse((x + 3, 15, x + 9, 21), fill=(244, 176, 64, 255))
        elif i % 3 == 1:
            d.polygon([(x + 2, 25), (x + 7, 15), (x + 12, 25)], fill=(106, 160, 90, 255))
        else:
            d.rectangle((x + 3, 17, x + 10, 24), fill=(200, 80, 80, 255))
            d.polygon([(x + 2, 17), (x + 6, 13), (x + 11, 17)], fill=(120, 80, 60, 255))
    piso = ImageDraw.Draw(img)
    for x, y, c in [(60, 120, (232, 90, 90, 255)), (210, 150, (90, 150, 232, 255)), (140, 170, (244, 208, 64, 255)), (250, 100, (106, 192, 90, 255))]:
        piso.ellipse((x, y, x + 3, y + 2), fill=c)
    img.save(CARPETA + "salon_arte.png")


def enfermeria():
    base = abrir("escuela")
    img = piso_de(base, abrir("konbini"))
    d = ImageDraw.Draw(img)
    pared(d, 8, 311, 0, 35, (236, 240, 240, 255))
    d.rectangle((8, 36, 311, 47), fill=(200, 214, 220, 255))
    d.line((8, 36, 311, 36), fill=(220, 230, 234, 255))
    d.line((8, 47, 311, 47), fill=(140, 160, 170, 255))
    ventana(d, 24, 6, 92, 31)
    ventana(d, 228, 6, 296, 31)
    d.rectangle((140, 8, 180, 30), fill=(248, 248, 248, 255), outline=(140, 160, 170, 255))
    d.rectangle((157, 12, 163, 26), fill=(216, 58, 58, 255))
    d.rectangle((150, 16, 170, 22), fill=(216, 58, 58, 255))
    img.save(CARPETA + "enfermeria.png")


# ---------------- casa del jugador: pared libre para el armario y la escalera ----------------

def tapar_con_pared(img, x0, x1, columna_x):
    columna = img.crop((columna_x, 0, columna_x + 4, 47))
    for x in range(x0, x1, 4):
        ancho = min(4, x1 - x)
        img.paste(columna.crop((0, 0, ancho, 47)), (x, 0))


def casa_jugador():
    for nombre in ["casa_0", "casa_1", "casa_2"]:
        img = abrir(nombre)
        tapar_con_pared(img, 241, 312, 180 if nombre == "casa_0" else 166)
        if nombre != "casa_0":
            tapar_con_pared(img, 172, 236, 166)
        if nombre == "casa_2":
            tapar_con_pared(img, 4, 76, 166)
        img.save(CARPETA + nombre + ".png")


def ishida():
    img = abrir("casa_ishida")
    tatami = img.crop((30, 164, 114, 187))
    img.paste(tatami, (118, 164))
    img.save(CARPETA + "casa_ishida.png")


if __name__ == "__main__":
    aoba()
    yuki()
    escuela()
    pasillo()
    musica()
    arte()
    enfermeria()
    casa_jugador()
    ishida()
    print("listo")
