# Genera el mapa de la montaña nevada (yukiyama) y sus objetos.
# Uso: python montana.py  (desde esta carpeta)
import numpy as np
from PIL import Image, ImageDraw
import math

MAPAS = "../../assets/sprites/mapas/"
OBJETOS = "../../assets/sprites/objetos/"
AN, AL = 640, 560
rng = np.random.default_rng(12)


def c(h):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))


def mezcla(a, b, t):
    return tuple(int(a[i] * (1 - t) + b[i] * t) for i in range(3))


# ---------------- fondo del mapa ----------------

def suelo_nieve(img):
    a = np.zeros((AL, AN, 3), float)
    base = np.array(c("#eef3f8"))
    a[:, :] = base
    # manchas suaves de sombra azulada
    for i in range(90):
        x, y = rng.integers(0, AN), rng.integers(150, AL)
        r = rng.integers(12, 40)
        yy, xx = np.ogrid[0:AL, 0:AN]
        d = ((xx - x) ** 2 + ((yy - y) * 1.8) ** 2) / (r * r)
        a -= np.clip(1 - d, 0, 1)[..., None] * np.array([10, 7, 3]) * 0.6
    # cuantizar a pocos tonos para que se vea pixel art
    tonos = [np.array(c(h)) for h in ["#dfe8f1", "#e7eef5", "#eef3f8", "#f6f9fc"]]
    lum = a.mean(axis=2)
    salida = np.zeros_like(a)
    cortes = [229, 236, 241]
    for i, t in enumerate(tonos):
        if i == 0:
            m = lum < cortes[0]
        elif i == len(tonos) - 1:
            m = lum >= cortes[-1]
        else:
            m = (lum >= cortes[i - 1]) & (lum < cortes[i])
        salida[m] = t
    salida = salida.astype(np.uint8)
    # brillitos
    for i in range(700):
        x, y = rng.integers(0, AN), rng.integers(150, AL)
        salida[y, x] = (255, 255, 255) if i % 3 else c("#cfdcea")
    img.paste(Image.fromarray(salida), (0, 0))


def panorama(img, d):
    # cielo
    for y in range(0, 130):
        d.line([(0, y), (AN, y)], fill=mezcla(c("#9fc3e4"), c("#dde9f4"), y / 130))
    # montañas lejanas
    def cordillera(base_y, alto, color_m, color_s, semilla, picos):
        r = np.random.default_rng(semilla)
        puntos = [(0, base_y)]
        x = 0
        cumbres = []
        while x < AN:
            ancho = r.integers(70, 130)
            alto_p = r.integers(alto // 2, alto)
            cumbres.append((x + ancho // 2, base_y - alto_p))
            puntos.append((x + ancho // 2, base_y - alto_p))
            x += ancho
            puntos.append((x, base_y - r.integers(5, alto // 3)))
        puntos += [(AN, base_y), (AN, 176), (0, 176)]
        d.polygon(puntos, fill=color_m)
        # sombra del lado derecho de cada cumbre
        for i in range(1, len(puntos) - 4, 2):
            p = puntos[i]
            q = puntos[i + 1]
            d.polygon([p, q, (q[0], base_y), (p[0], base_y)], fill=mezcla(color_m, (40, 50, 80), 0.18))
        # nieve en las puntas
        for i in range(1, len(puntos) - 4, 2):
            p = puntos[i]
            izq = puntos[i - 1]
            der = puntos[i + 1]
            t = 0.42
            a1 = (p[0] + (izq[0] - p[0]) * t, p[1] + (izq[1] - p[1]) * t)
            a2 = (p[0] + (der[0] - p[0]) * t, p[1] + (der[1] - p[1]) * t)
            dientes = [a1]
            n = 5
            for k in range(1, n):
                x_k = a1[0] + (a2[0] - a1[0]) * k / n
                y_k = a1[1] + (a2[1] - a1[1]) * k / n + (6 if k % 2 else -1)
                dientes.append((x_k, y_k))
            dientes.append(a2)
            d.polygon([p] + dientes[::-1], fill=color_s)
            d.polygon([p, a2] + [dientes[-2]], fill=mezcla(color_s, (120, 140, 180), 0.25))

    cordillera(118, 90, c("#93a9c7"), c("#f4f8fc"), 3, 6)
    cordillera(140, 60, c("#6f88a8"), c("#eaf1f8"), 8, 7)
    # bosque de pinos nevados al fondo
    for fila_y in [150, 160, 172]:
        x = -10
        while x < AN + 10:
            w = int(rng.integers(14, 22))
            h = int(rng.integers(26, 40))
            pino_silueta(d, x, fila_y + int(rng.integers(-4, 5)), w, h)
            x += int(w * 0.7)


def pino_silueta(d, x, y, w, h):
    verde = c("#2f5a4c")
    verde2 = c("#24493e")
    nieve = c("#f2f7fb")
    d.rectangle([x - 1, y - 4, x + 1, y], fill=c("#4a3426"))
    for k in range(3):
        top = y - h + k * h // 4
        bot = y - 4 - (2 - k) * h // 8
        ancho = w // 2 - (2 - k) * 2 + k
        d.polygon([(x, top), (x - ancho, bot), (x + ancho, bot)], fill=verde)
        d.polygon([(x, top), (x + ancho, bot), (x + 1, bot)], fill=verde2)
        d.polygon([(x, top), (x - ancho // 2, top + (bot - top) // 2), (x + ancho // 2, top + (bot - top) // 2)], fill=nieve)


def camino(d, puntos, ancho=18):
    claro = c("#d3dde8")
    for i in range(len(puntos) - 1):
        d.line([puntos[i], puntos[i + 1]], fill=claro, width=ancho)
    for p in puntos:
        d.ellipse([p[0] - ancho // 2, p[1] - ancho // 2, p[0] + ancho // 2, p[1] + ancho // 2], fill=claro)


def huellas(d, puntos):
    oscuro = c("#bccad9")
    for i in range(len(puntos) - 1):
        x0, y0 = puntos[i]
        x1, y1 = puntos[i + 1]
        largo = math.hypot(x1 - x0, y1 - y0)
        pasos = int(largo / 9)
        nx, ny = -(y1 - y0) / max(largo, 1), (x1 - x0) / max(largo, 1)
        for k in range(pasos):
            t = k / max(pasos, 1)
            lado = 3 if k % 2 else -3
            px = x0 + (x1 - x0) * t + nx * lado
            py = y0 + (y1 - y0) * t + ny * lado
            d.rectangle([px - 1, py - 1, px + 1, py], fill=oscuro)


def lago(d):
    cx, cy, rx, ry = 150, 330, 98, 58
    d.ellipse([cx - rx - 4, cy - ry - 3, cx + rx + 4, cy + ry + 5], fill=c("#c9d8e6"))
    d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=c("#9fcbe2"))
    d.ellipse([cx - rx + 6, cy - ry + 5, cx + rx - 6, cy + ry - 4], fill=c("#b8dcee"))
    # vetas del hielo
    for i in range(9):
        x = cx - rx + 20 + i * 18
        y = cy - 30 + (i * 13) % 50
        d.line([(x, y), (x + 14, y - 5)], fill=c("#e6f4fb"), width=1)
        d.line([(x + 3, y + 6), (x + 10, y + 3)], fill=c("#d4ecf7"), width=1)
    # grietas
    d.line([(cx - 40, cy + 10), (cx - 20, cy + 4), (cx - 6, cy + 14), (cx + 18, cy + 6)], fill=c("#86b6d2"), width=1)
    d.line([(cx + 30, cy - 22), (cx + 44, cy - 10), (cx + 60, cy - 14)], fill=c("#86b6d2"), width=1)
    # agujero para pescar
    d.ellipse([cx - 6, cy + 32, cx + 6, cy + 40], fill=c("#e8f1f8"))
    d.ellipse([cx - 4, cy + 33, cx + 4, cy + 39], fill=c("#2d5f86"))
    d.line([(cx - 3, cy + 35), (cx + 1, cy + 35)], fill=c("#4a86b0"))


def onsen(d):
    cx, cy = 520, 300
    puntos = []
    for i in range(24):
        ang = i / 24 * math.tau
        r = 1 + 0.08 * math.sin(ang * 3)
        puntos.append((cx + math.cos(ang) * 66 * r, cy + math.sin(ang) * 36 * r))
    d.polygon(puntos, fill=c("#5aaeb4"))
    puntos2 = [(cx + (x - cx) * 0.8, cy + (y - cy) * 0.75) for x, y in puntos]
    d.polygon(puntos2, fill=c("#6ec6c8"))
    puntos3 = [(cx + (x - cx) * 0.45, cy + (y - cy) * 0.4 - 3) for x, y in puntos]
    d.polygon(puntos3, fill=c("#86d6d4"))
    for i in range(6):
        x = cx - 40 + i * 15
        d.line([(x, cy - 6 + (i % 3) * 6), (x + 8, cy - 6 + (i % 3) * 6)], fill=c("#b4ece6"))
    # piedras alrededor
    for i in range(22):
        ang = i / 22 * math.tau
        r = 1 + 0.08 * math.sin(ang * 3)
        x = cx + math.cos(ang) * 70 * r
        y = cy + math.sin(ang) * 40 * r
        tam = 7 + (i * 5) % 4
        d.ellipse([x - tam, y - tam * 0.7, x + tam, y + tam * 0.7], fill=c("#7d8290"), outline=c("#545866"))
        d.ellipse([x - tam + 2, y - tam * 0.7, x + tam - 2, y - tam * 0.1], fill=c("#f2f6fa"))


def escalones(d):
    for i in range(6):
        y = 206 + i * 5
        d.rectangle([298, y, 342, y + 4], fill=c("#9aa2ae"))
        d.line([(298, y), (342, y)], fill=c("#f2f6fa"), width=2)
        d.line([(298, y + 4), (342, y + 4)], fill=c("#6f7784"))


def fondo():
    img = Image.new("RGB", (AN, AL))
    suelo_nieve(img)
    d = ImageDraw.Draw(img)
    panorama(img, d)
    # sombra del bosque sobre la nieve
    for y in range(175, 195):
        t = (195 - y) / 20 * 0.25
        for x in range(AN):
            p = img.getpixel((x, y))
            img.putpixel((x, y), mezcla(p, c("#b8c8dc"), t))
    principal = [(320, 560), (318, 500), (326, 440), (320, 380), (318, 300), (320, 236)]
    al_lago = [(318, 400), (270, 398), (210, 404), (160, 398)]
    al_onsen = [(320, 360), (380, 352), (440, 350), (500, 348)]
    a_cabana = [(326, 450), (390, 462), (450, 470), (500, 474)]
    for ruta in [principal, al_lago, al_onsen, a_cabana]:
        camino(d, ruta)
    for ruta in [principal, al_lago, al_onsen, a_cabana]:
        huellas(d, ruta)
    lago(d)
    onsen(d)
    escalones(d)
    return img


# ---------------- objetos ----------------

def a_img(a):
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")


def pino(ancho=34, alto=52):
    im = Image.new("RGBA", (ancho, alto))
    d = ImageDraw.Draw(im)
    x = ancho // 2
    d.rectangle([x - 2, alto - 9, x + 1, alto - 1], fill=c("#5a3c28"), outline=c("#3a2418"))
    verde = c("#2f6150")
    verde2 = c("#22493c")
    borde = c("#173329")
    nieve = c("#f4f8fb")
    nieve2 = c("#cfdcea")
    pisos = [(4, 22, 14), (14, 34, 16), (24, 46, 17)]
    for top, bot, mitad in pisos:
        d.polygon([(x, top), (x - mitad, bot), (x + mitad - 1, bot)], fill=verde, outline=borde)
        d.polygon([(x, top + 2), (x + mitad - 3, bot - 1), (x + 1, bot - 1)], fill=verde2)
        # nieve en cada piso
        alto_n = (bot - top) // 2
        d.polygon([(x, top), (x - mitad // 2 - 1, top + alto_n), (x - 2, top + alto_n - 2), (x + 2, top + alto_n),
                   (x + mitad // 2, top + alto_n - 1)], fill=nieve)
        d.line([(x - mitad + 2, bot - 1), (x - mitad // 2, bot - 3)], fill=nieve)
        d.line([(x + mitad // 2, top + alto_n), (x + mitad // 2 - 2, top + alto_n + 1)], fill=nieve2)
    d.polygon([(x, 0), (x - 3, 6), (x + 3, 6)], fill=nieve)
    return im


def roca():
    im = Image.new("RGBA", (24, 16))
    d = ImageDraw.Draw(im)
    d.ellipse([1, 3, 22, 15], fill=c("#80858f"), outline=c("#4e525c"))
    d.ellipse([4, 9, 20, 14], fill=c("#6a6f7a"))
    d.ellipse([3, 2, 20, 9], fill=c("#f4f8fb"), outline=c("#c4d2e2"))
    return im


def poner_nieve(im, grosor=2):
    # agrega nieve encima de todas las superficies de arriba
    a = np.array(im.convert("RGBA")).astype(int)
    alto, ancho = a.shape[:2]
    nueva = a.copy()
    for x in range(ancho):
        for y in range(alto):
            if a[y, x, 3] > 0 and (y == 0 or a[y - 1, x, 3] == 0):
                for k in range(grosor):
                    if y + k < alto and a[y + k, x, 3] > 0:
                        nueva[y + k, x] = list(c("#f4f8fb")) + [255]
                if y + grosor < alto and a[y + grosor, x, 3] > 0:
                    nueva[y + grosor, x, :3] = c("#cfdcea")
                break
    return a_img(nueva)


def nieve_en_bordes(im):
    # nieve en cada borde de arriba (no solo el primero de la columna)
    a = np.array(im.convert("RGBA")).astype(int)
    alto, ancho = a.shape[:2]
    nueva = a.copy()
    for x in range(ancho):
        for y in range(1, alto):
            if a[y, x, 3] > 0 and a[y - 1, x, 3] == 0:
                nueva[y, x, :3] = c("#f4f8fb")
                if y + 1 < alto and a[y + 1, x, 3] > 0:
                    nueva[y + 1, x, :3] = c("#dfe8f1")
    return a_img(nueva)


def casa_nevada():
    im = Image.open(OBJETOS + "minka_0.png").convert("RGBA")
    a = np.array(im).astype(int)
    alto, ancho = a.shape[:2]
    techo_fin = 0
    for y in range(alto):
        for x in range(ancho):
            r, g, b, al = a[y, x]
            if al == 0:
                continue
            lum = (r + g + b) / 3
            if y < alto * 0.62 and b >= r and lum < 120:
                techo_fin = max(techo_fin, y)
                if lum < 45:
                    a[y, x, :3] = c("#9fb2c8")
                elif lum < 70:
                    a[y, x, :3] = c("#dfe8f1")
                else:
                    a[y, x, :3] = c("#f4f8fb")
    # carámbanos bajo el alero
    for x in range(6, ancho - 6, 4):
        largo = 2 + (x * 7) % 4
        for k in range(largo):
            if techo_fin + 1 + k < alto:
                a[techo_fin + 1 + k, x] = list(c("#cfe6f4")) + [255]
    return poner_nieve(a_img(a), 2)


def jizo_con_sombrero():
    im = Image.open(OBJETOS + "jizo.png").convert("RGBA")
    base = Image.new("RGBA", (im.width, im.height + 4))
    base.alpha_composite(im, (0, 4))
    d = ImageDraw.Draw(base)
    paja = c("#c8a05a")
    d.polygon([(8, 0), (1, 7), (15, 7)], fill=paja, outline=c("#7a5a2a"))
    d.line([(4, 5), (12, 5)], fill=c("#a8823e"))
    d.polygon([(8, 0), (4, 4), (12, 4)], fill=c("#f4f8fb"))
    return base


def munieco():
    im = Image.new("RGBA", (18, 24))
    d = ImageDraw.Draw(im)
    d.ellipse([1, 9, 16, 23], fill=c("#f4f8fb"), outline=c("#9fb2c8"))
    d.ellipse([3, 1, 14, 12], fill=c("#f8fbfd"), outline=c("#9fb2c8"))
    d.ellipse([10, 13, 15, 21], fill=c("#dfe8f1"))
    d.point([(6, 5), (10, 5)], fill=c("#2a2a32"))
    d.line([(8, 7), (11, 8)], fill=c("#e07a2a"))
    d.line([(3, 11), (14, 11)], fill=c("#c83a3a"), width=2)
    d.line([(12, 12), (13, 15)], fill=c("#c83a3a"), width=2)
    d.rectangle([4, 0, 12, 2], fill=c("#c83a3a"))
    d.point([(8, 15), (8, 18)], fill=c("#2a2a32"))
    return im


def zorro():
    # 3 cuadros de 20x16: caminar 1, caminar 2, sentado. Mira a la derecha.
    hoja = Image.new("RGBA", (60, 16))
    naranja = c("#d8742e")
    naranja2 = c("#b85a20")
    blanco = c("#f8f4ee")
    negro = c("#2a1e1a")
    borde = c("#5a2e14")
    for i in range(2):
        im = Image.new("RGBA", (20, 16))
        d = ImageDraw.Draw(im)
        d.polygon([(0, 6), (5, 4), (7, 8), (3, 11)], fill=naranja, outline=borde)
        d.polygon([(0, 6), (2, 6), (3, 9), (1, 9)], fill=blanco)
        d.ellipse([4, 6, 14, 12], fill=naranja, outline=borde)
        d.ellipse([6, 9, 13, 12], fill=blanco)
        d.polygon([(12, 4), (18, 6), (17, 9), (12, 9)], fill=naranja, outline=borde)
        d.polygon([(12, 1), (14, 4), (12, 5)], fill=naranja, outline=borde)
        d.polygon([(15, 2), (16, 5), (14, 5)], fill=naranja, outline=borde)
        d.polygon([(15, 7), (18, 7), (17, 9), (14, 9)], fill=blanco)
        d.point([(18, 6)], fill=negro)
        d.point([(15, 6)], fill=negro)
        piernas = [(6, 12), (8, 12), (11, 12), (13, 12)] if i == 0 else [(5, 12), (9, 12), (10, 12), (14, 12)]
        for x, y in piernas:
            d.line([(x, y), (x, 15)], fill=negro)
        hoja.alpha_composite(im, (i * 20, 0))
    im = Image.new("RGBA", (20, 16))
    d = ImageDraw.Draw(im)
    d.polygon([(2, 15), (4, 9), (9, 12), (8, 15)], fill=naranja, outline=borde)
    d.polygon([(2, 15), (3, 13), (5, 15)], fill=blanco)
    d.ellipse([6, 5, 14, 15], fill=naranja, outline=borde)
    d.ellipse([9, 8, 13, 14], fill=blanco)
    d.polygon([(10, 1), (17, 3), (16, 7), (10, 7)], fill=naranja, outline=borde)
    d.polygon([(10, 0), (12, 2), (10, 3)], fill=naranja2)
    d.polygon([(14, 0), (15, 2), (13, 2)], fill=naranja2)
    d.polygon([(14, 5), (17, 4), (16, 7), (13, 7)], fill=blanco)
    d.point([(17, 3), (14, 3)], fill=negro)
    hoja.alpha_composite(im, (40, 0))
    return hoja


def hokora():
    im = Image.new("RGBA", (44, 46))
    d = ImageDraw.Draw(im)
    d.rectangle([6, 36, 37, 45], fill=c("#9aa2ae"), outline=c("#5e6672"))
    d.rectangle([10, 18, 33, 37], fill=c("#8a4a2a"), outline=c("#4a2414"))
    d.rectangle([15, 22, 28, 35], fill=c("#3a1e12"))
    d.rectangle([17, 24, 26, 33], fill=c("#d8b04a"))
    d.line([(21, 24), (21, 33)], fill=c("#a07a2a"))
    d.polygon([(2, 20), (22, 6), (42, 20), (38, 22), (6, 22)], fill=c("#3a3e4a"), outline=c("#22242c"))
    d.line([(20, 22), (20, 30)], fill=c("#e8e0d0"))
    for y in [24, 27]:
        d.polygon([(18, y), (20, y + 2), (18, y + 3)], fill=c("#f4f0e6"))
    d.line([(10, 22), (33, 22)], fill=c("#c83a3a"), width=2)
    return poner_nieve(im, 3)


def letrero_montana():
    return poner_nieve(Image.open(OBJETOS + "letrero.png").convert("RGBA"), 2)


def camino_colina():
    # abre un sendero de tierra en la colina que sube a la montaña
    im = Image.open(MAPAS + "colina.png").convert("RGBA")
    d = ImageDraw.Draw(im)
    tierra = (180, 140, 92, 255)
    borde = (138, 106, 64, 255)
    d.rectangle([163, 0, 180, 92], fill=borde)
    d.rectangle([163, 82, 201, 92], fill=borde)
    d.rectangle([164, 0, 179, 91], fill=tierra)
    d.rectangle([164, 83, 201, 91], fill=tierra)
    r = np.random.default_rng(5)
    for i in range(40):
        x, y = int(r.integers(165, 179)), int(r.integers(0, 90))
        im.putpixel((x, y), (160, 122, 78, 255))
    im.save(MAPAS + "colina.png")


# ---------------- cosas nuevas de la montaña ----------------

def kamakura():
    im = Image.new("RGBA", (44, 32))
    d = ImageDraw.Draw(im)
    d.pieslice([1, 2, 42, 58], 180, 360, fill=c("#f4f8fb"), outline=c("#b8c8dc"))
    d.rectangle([1, 29, 42, 31], fill=c("#dfe8f1"))
    d.pieslice([14, 12, 30, 44], 180, 360, fill=c("#2a2a3a"))
    d.rectangle([14, 28, 30, 31], fill=c("#2a2a3a"))
    d.ellipse([19, 22, 25, 27], fill=c("#f8c860"))
    d.arc([5, 6, 38, 50], 200, 260, fill=c("#ffffff"))
    for x, y in [(8, 20), (34, 18), (12, 12)]:
        d.point((x, y), fill=c("#cfdcea"))
    return im


def trineo():
    im = Image.new("RGBA", (30, 14))
    d = ImageDraw.Draw(im)
    d.rectangle([4, 3, 25, 7], fill=c("#c8443a"), outline=c("#7a2a22"))
    d.line([(4, 3), (25, 3)], fill=c("#f4f8fb"))
    d.line([(2, 11), (26, 11)], fill=c("#5a5a64"))
    d.line([(26, 11), (29, 8)], fill=c("#5a5a64"))
    d.line([(7, 8), (7, 11)], fill=c("#5a5a64"))
    d.line([(22, 8), (22, 11)], fill=c("#5a5a64"))
    d.line([(29, 8), (29, 4)], fill=c("#8a6a44"))
    return im


def conejo_nieve():
    im = Image.new("RGBA", (16, 12))
    d = ImageDraw.Draw(im)
    d.ellipse([1, 3, 14, 11], fill=c("#f4f8fb"), outline=c("#b8c8dc"))
    d.point((5, 6), fill=c("#d83a3a"))
    d.point((9, 6), fill=c("#d83a3a"))
    for x in [4, 9]:
        d.ellipse([x, 0, x + 3, 4], fill=c("#4e9a46"))
    return im


def ema():
    im = Image.new("RGBA", (34, 30))
    d = ImageDraw.Draw(im)
    d.rectangle([2, 4, 4, 29], fill=c("#6a4a2a"))
    d.rectangle([29, 4, 31, 29], fill=c("#6a4a2a"))
    d.rectangle([0, 2, 33, 5], fill=c("#8a5a34"))
    d.rectangle([0, 1, 33, 2], fill=c("#f4f8fb"))
    d.line([(4, 10), (29, 10)], fill=c("#5a3a22"))
    d.line([(4, 18), (29, 18)], fill=c("#5a3a22"))
    for fila, y in enumerate([11, 19]):
        for x in range(6, 28, 6):
            d.polygon([(x, y + 1), (x + 2, y), (x + 4, y + 1), (x + 4, y + 5), (x, y + 5)], fill=c("#e8c890"))
            d.point((x + 2, y + 3), fill=c("#c83a3a") if (x + fila) % 3 == 0 else c("#3a3a3a"))
    return im


def puesto_amazake():
    im = Image.new("RGBA", (40, 46))
    d = ImageDraw.Draw(im)
    d.line([(20, 10), (20, 40)], fill=c("#6a4a2a"))
    d.pieslice([2, 0, 38, 24], 180, 360, fill=c("#c8343a"))
    d.line([(2, 12), (38, 12)], fill=c("#8a1e22"))
    for x in range(6, 36, 6):
        d.line([(20, 1), (x, 12)], fill=c("#a8282e"))
    d.arc([2, 0, 38, 24], 180, 360, fill=c("#f4f8fb"))
    d.rectangle([2, 30, 37, 34], fill=c("#c8343a"))
    d.rectangle([2, 30, 37, 30], fill=c("#f4f8fb"))
    d.rectangle([4, 35, 6, 44], fill=c("#5a3a22"))
    d.rectangle([33, 35, 35, 44], fill=c("#5a3a22"))
    d.ellipse([8, 24, 18, 31], fill=c("#5a5a64"))
    d.rectangle([8, 26, 18, 30], fill=c("#5a5a64"))
    for x in [11, 14]:
        d.point((x, 21), fill=c("#ffffff"))
        d.point((x + 1, 19), fill=c("#ffffff"))
    d.rectangle([24, 27, 27, 30], fill=c("#f4f0e8"))
    d.rectangle([29, 27, 32, 30], fill=c("#f4f0e8"))
    return im


def cubo_pesca():
    im = Image.new("RGBA", (14, 14))
    d = ImageDraw.Draw(im)
    d.polygon([(2, 4), (11, 4), (10, 13), (3, 13)], fill=c("#3a7ac8"), outline=c("#1e4a8a"))
    d.arc([2, 0, 11, 8], 180, 360, fill=c("#5a5a64"))
    d.line([(3, 5), (10, 5)], fill=c("#8ab8e8"))
    d.point((6, 3), fill=c("#c8d0d8"))
    return im


def nevar(nombre):
    return poner_nieve(Image.open(OBJETOS + nombre + ".png"), 2)


# objetos del mapa: [textura, x, y, colisiones [[cx, cy, ancho, alto], ...]]
PINO = [[0, -3, 8, 6]]
PINO_CHICO = [[0, -3, 6, 5]]
ROCA = [[0, -4, 20, 8]]
ESCENA = [
    ["hokora_nieve", 320, 204, [[0, -5, 34, 10]]],
    ["torii_nieve", 320, 292, [[-25, -3, 12, 6], [25, -3, 12, 6]]],
    ["toro_nieve", 294, 238, [[0, -2, 8, 4]]],
    ["toro_nieve", 346, 238, [[0, -2, 8, 4]]],
    ["jizo_nieve", 210, 236, [[0, -2, 10, 4]]],
    ["jizo_nieve", 226, 236, [[0, -2, 10, 4]]],
    ["jizo_nieve", 242, 236, [[0, -2, 10, 4]]],
    ["cabana_nieve", 540, 468, [[0, -15, 96, 30]]],
    ["letrero_nieve", 300, 532, [[0, -1, 4, 2]]],
    ["munieco_nieve", 110, 466, []],
]
for x, y in [(24, 214), (64, 230), (160, 212), (258, 214), (398, 216), (604, 212), (628, 252), (616, 404), (628, 470),
             (586, 546), (22, 446), (30, 524), (84, 552), (252, 526), (424, 546)]:
    ESCENA.append(["pino_nieve", x, y, PINO])
for x, y in [(112, 222), (204, 226), (446, 228), (560, 226), (252, 466), (196, 512), (136, 528), (624, 330), (30, 360),
             (472, 416), (380, 504), (40, 274)]:
    ESCENA.append(["pino_nieve_chico", x, y, PINO_CHICO])
for x, y in [(96, 430), (258, 302), (384, 284), (604, 372), (456, 524), (166, 470)]:
    ESCENA.append(["roca_nieve", x, y, ROCA])
for y in [350, 410, 470]:
    ESCENA.append(["toro_nieve", 296, y, [[0, -2, 8, 4]]])
    ESCENA.append(["toro_nieve", 346, y, [[0, -2, 8, 4]]])
ESCENA += [
    ["kamakura", 200, 432, [[0, -6, 40, 12]]],
    ["trineo", 236, 444, []],
    ["conejo_nieve", 368, 300, []],
    ["conejo_nieve", 384, 304, []],
    ["conejo_nieve", 168, 540, []],
    ["ema_nieve", 386, 236, [[0, -2, 30, 4]]],
    ["puesto_amazake", 450, 470, [[0, -3, 34, 6]]],
    ["banca_nieve", 446, 384, [[0, -2, 40, 4]]],
    ["banca_nieve", 214, 380, [[0, -2, 40, 4]]],
    ["expendedora_nieve", 376, 444, [[0, -2, 12, 4]]],
    ["lena_nieve", 604, 448, [[0, -3, 28, 6]]],
    ["cubo_pesca", 168, 374, []],
]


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
    lineas.append('[ext_resource type="Script" path="res://scripts/montana.gd" id="1_r"]')
    lineas.append('[ext_resource type="Texture2D" path="res://assets/sprites/mapas/montana.png" id="2_r"]')
    for i, t in enumerate(texturas):
        lineas.append('[ext_resource type="Texture2D" path="res://assets/sprites/objetos/%s.png" id="%d_r"]' % (t, i + 3))
    lineas.append("")
    for i, f in enumerate(formas):
        lineas.append('[sub_resource type="RectangleShape2D" id="RectangleShape2D_%d"]' % (i + 1))
        lineas.append("size = Vector2(%.1f, %.1f)" % f)
        lineas.append("")
    lineas += ['[node name="Montana" type="Node2D"]', 'script = ExtResource("1_r")', "y_sort_enabled = true", ""]
    lineas += ['[node name="Suelo" type="Sprite2D" parent="."]', "z_index = -2", 'texture = ExtResource("2_r")', "centered = false", ""]
    lineas += ['[node name="Escenario" type="Node2D" parent="."]', "y_sort_enabled = true", ""]
    usados = {}
    for o in ESCENA:
        t, x, y, cols = o
        alto = Image.open(OBJETOS + t + ".png").height
        nombre = "yukidaruma" if t == "munieco_nieve" else "%s_%d_%d" % (t, x, y)
        lineas.append('[node name="%s" type="Sprite2D" parent="Escenario"]' % nombre)
        if t == "munieco_nieve":
            lineas.append("visible = false")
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
    open("../../escenas/mapas/montana.tscn", "w").write("\n".join(lineas))


if __name__ == "__main__":
    camino_colina()
    fondo().save(MAPAS + "montana.png")
    pino().save(OBJETOS + "pino_nieve.png")
    pino(26, 40).save(OBJETOS + "pino_nieve_chico.png")
    roca().save(OBJETOS + "roca_nieve.png")
    casa_nevada().save(OBJETOS + "cabana_nieve.png")
    poner_nieve(Image.open(OBJETOS + "torii.png"), 3).save(OBJETOS + "torii_nieve.png")
    poner_nieve(Image.open(OBJETOS + "toro.png"), 2).save(OBJETOS + "toro_nieve.png")
    jizo_con_sombrero().save(OBJETOS + "jizo_nieve.png")
    munieco().save(OBJETOS + "munieco_nieve.png")
    zorro().save(OBJETOS + "kitsune.png")
    hokora().save(OBJETOS + "hokora_nieve.png")
    letrero_montana().save(OBJETOS + "letrero_nieve.png")
    kamakura().save(OBJETOS + "kamakura.png")
    trineo().save(OBJETOS + "trineo.png")
    conejo_nieve().save(OBJETOS + "conejo_nieve.png")
    poner_nieve(ema(), 2).save(OBJETOS + "ema_nieve.png")
    puesto_amazake().save(OBJETOS + "puesto_amazake.png")
    nevar("banca").save(OBJETOS + "banca_nieve.png")
    nevar("expendedora").save(OBJETOS + "expendedora_nieve.png")
    nevar("lena").save(OBJETOS + "lena_nieve.png")
    cubo_pesca().save(OBJETOS + "cubo_pesca.png")
    escena()
    print("listo")
