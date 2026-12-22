# Genera los retratos de los dialogos: 72x72 por cuadro y 6 caras.
# Caras: 0 normal, 1 feliz, 2 triste, 3 sorprendido, 4 hablando, 5 ojos cerrados
# Uso: python retratos.py  (desde esta carpeta)
import math
import os
import numpy as np
from PIL import Image, ImageDraw

T = 72
CX = 36
CARAS = ["normal", "feliz", "triste", "sorprendido", "hablando", "parpadeo"]
SALIDA = "../../assets/sprites/retratos/"


def color(h, a=255):
    h = h.lstrip("#")
    return np.array([int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a])


def oscuro(c, f=0.7):
    r = c.copy()
    r[:3] = (r[:3] * f).astype(int)
    return r


def claro(c, f=0.25):
    r = c.copy()
    r[:3] = (r[:3] + (255 - r[:3]) * f).astype(int)
    return r


def mezcla(a, b, t):
    r = a.copy()
    r[:3] = (a[:3] * (1 - t) + b[:3] * t).astype(int)
    return r


def sombra_de(c, f=0.78):
    # sombra un poco mas calida, como en el pixel art
    r = oscuro(c, f)
    r[0] = min(255, int(r[0] * 1.06))
    r[2] = int(r[2] * 0.94)
    return r


class Capa:
    def __init__(self):
        self.m = np.zeros((T, T), bool)

    def elipse(self, cx, cy, rx, ry, quitar=False):
        y, x = np.mgrid[0:T, 0:T]
        dentro = ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 <= 1.0
        if quitar:
            self.m &= ~dentro
        else:
            self.m |= dentro

    def rect(self, x0, y0, x1, y1, quitar=False):
        x0, y0 = max(0, int(x0)), max(0, int(y0))
        if quitar:
            self.m[y0:int(y1) + 1, x0:int(x1) + 1] = False
        else:
            self.m[y0:int(y1) + 1, x0:int(x1) + 1] = True

    def poli(self, puntos, quitar=False):
        im = Image.new("L", (T, T), 0)
        ImageDraw.Draw(im).polygon(puntos, fill=1)
        dentro = np.array(im).astype(bool)
        if quitar:
            self.m &= ~dentro
        else:
            self.m |= dentro

    def px(self, x, y):
        if 0 <= x < T and 0 <= y < T:
            self.m[y, x] = True

    def copia(self):
        c = Capa()
        c.m = self.m.copy()
        return c


def mover(m, dx, dy):
    r = np.zeros_like(m)
    h, w = m.shape
    r[max(0, dy):h + min(0, dy), max(0, dx):w + min(0, dx)] = m[max(0, -dy):h - max(0, dy), max(0, -dx):w - max(0, dx)]
    return r


def contorno(m):
    b = np.zeros_like(m)
    b[1:, :] |= m[:-1, :]
    b[:-1, :] |= m[1:, :]
    b[:, 1:] |= m[:, :-1]
    b[:, :-1] |= m[:, 1:]
    return b & ~m


def pintar(img, capa, c, borde=None, luz=True):
    m = capa.m
    img[m] = c
    if luz:
        img[m & ~mover(m, -2, -2)] = sombra_de(c, 0.8)
        img[m & ~mover(m, 1, 1)] = claro(c, 0.25)
    if borde is not None:
        img[contorno(m)] = borde


def punto(img, x, y, c):
    x, y = int(x), int(y)
    if 0 <= x < T and 0 <= y < T:
        img[y, x] = c


def fila(img, x0, x1, y, c):
    for x in range(int(x0), int(x1) + 1):
        punto(img, x, y, c)


def col(img, x, y0, y1, c):
    for y in range(int(y0), int(y1) + 1):
        punto(img, x, y, c)


# ---------------- fondos ----------------

def fondo(img, f):
    arriba, abajo = color(f["arriba"]), color(f["abajo"])
    for y in range(T):
        img[y, :] = mezcla(arriba, abajo, y / (T - 1))
    tipo = f.get("tipo", "")
    rng = np.random.default_rng(7)
    if tipo == "puntos":
        for y in range(4, T, 8):
            for x in range(4 + (y // 8 % 2) * 4, T, 8):
                img[y, x] = claro(img[y, x], 0.5)
    if tipo == "estrellas":
        for i in range(22):
            x, y = rng.integers(0, T), rng.integers(0, 50)
            img[y, x] = color("#fff6d0")
        for x, y in [(10, 10), (58, 18)]:
            for dx, dy in [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)]:
                punto(img, x + dx, y + dy, color("#fff6d0"))
    if tipo == "rayas":
        for x in range(T):
            c = color("#d84a3a") if (x // 6) % 2 == 0 else color("#f4ecdc")
            img[0:9, x] = c
            punto(img, x, 9, oscuro(c, 0.7))
    if tipo == "pizarra":
        for y in range(T):
            img[y, :] = mezcla(color("#356450"), color("#284d3c"), y / T)
        img[0:3, :] = color("#8a5a34")
        img[3, :] = color("#5e3c22")
        fila(img, 6, 20, 12, color("#cfe0d6"))
        fila(img, 52, 64, 16, color("#cfe0d6"))
        fila(img, 8, 16, 18, color("#a8c4b4"))
    if tipo == "libros":
        for fila_y in [0, 24]:
            x = 0
            while x < T:
                w = int(rng.integers(3, 6))
                h = int(rng.integers(14, 20))
                c = [color("#8a3a3a"), color("#3a5a8a"), color("#c49a3a"), color("#4a7a4a"), color("#6a4a7a")][int(rng.integers(0, 5))]
                img[fila_y + 22 - h:fila_y + 22, x:x + w - 1] = c
                img[fila_y + 22 - h:fila_y + 22, x] = claro(c, 0.3)
                x += w
            img[fila_y + 22:fila_y + 24, :] = color("#6a4426")
    if tipo == "campo":
        for y in range(44, T):
            img[y, :] = mezcla(color("#7cb04a"), color("#4e8a34"), (y - 44) / 28)
        for x in range(0, T, 3):
            punto(img, x, 44 + (x * 7) % 3, color("#9ccc5a"))
    if tipo == "agua":
        for y in range(8, T, 9):
            for x in range((y * 3) % 7, T, 14):
                fila(img, x, x + 5, y, claro(img[y, x], 0.35))
    if tipo == "noren":
        img[0:14, :] = color("#2a3a5a")
        for x in range(0, T, 12):
            img[0:14, x] = color("#1a2640")
        fila(img, 0, T - 1, 14, color("#1a2640"))
    if tipo == "anden":
        img[0:6, :] = color("#7a8a9a")
        fila(img, 0, T - 1, 6, color("#4a5a6a"))
        img[8:18, 8:30] = color("#2a4a8a")
        fila(img, 10, 27, 12, color("#f4f4f4"))


# ---------------- forma de la cara ----------------
# cara: arriba, ancho (mitad), y_ancho (donde es mas ancha), barbilla (y), punta (mitad de la barbilla), cuadrada (1 = ovalada, 3 = cuadrada)

def ancho_cara(y, f):
    if y < f["arriba"] or y > f["barbilla"]:
        return -1
    if y <= f["y_ancho"]:
        t = (f["y_ancho"] - y) / (f["y_ancho"] - f["arriba"])
        return f["ancho"] * math.sqrt(max(0.0, 1 - t * t))
    t = (y - f["y_ancho"]) / (f["barbilla"] - f["y_ancho"])
    return f["punta"] + (f["ancho"] - f["punta"]) * (1 - t ** f["cuadrada"]) ** 0.8


def mascara_cara(f):
    cara = Capa()
    for y in range(T):
        a = ancho_cara(y + 0.5, f)
        if a > 0:
            cara.rect(round(CX - a), y, round(CX + a) - 1, y)
    return cara


def mascara_orejas(f, oy):
    orejas = Capa()
    a = ancho_cara(oy + 2, f)
    orejas.elipse(CX - a + 0.3, oy + 2.5, 2.2, 3.6)
    orejas.elipse(CX + a - 0.3, oy + 2.5, 2.2, 3.6)
    return orejas


# ---------------- cuerpo y cuello ----------------

def cuerpo(img, p):
    f = p["cara"]
    ropa = color(p["ropa"])
    borde = oscuro(ropa, 0.45)
    piel = color(p["piel"])
    s = p.get("hombros", 27)
    base = p.get("base_cuello", 60)
    nw = p.get("cuello", 4)

    cuello = Capa()
    cuello.rect(CX - nw, f["barbilla"] - 8, CX + nw - 1, T - 1)
    pintar(img, cuello, sombra_de(piel, 0.9), oscuro(piel, 0.5), luz=False)
    for y in range(f["barbilla"] - 8, T):
        punto(img, CX + nw - 1, y, sombra_de(piel, 0.8))

    hombros = Capa()
    hombros.poli([(CX - s - 6, T), (CX - s, base + 5), (CX - s + 7, base + 1), (CX - nw - 3, base - 1),
                  (CX + nw + 3, base - 1), (CX + s - 7, base + 1), (CX + s, base + 5), (CX + s + 6, T)])
    estilo = p.get("estilo_ropa", "camisa")
    abertura = Capa()
    if estilo in ("polera", "sudadera"):
        abertura.elipse(CX, base - 1, nw + 2.5, 4)
    elif estilo in ("kimono", "traje", "camisa", "uniforme", "chaqueta"):
        abertura.poli([(CX - nw - 2, base - 2), (CX, base + 7), (CX + nw + 2, base - 2)])
    elif estilo == "overol":
        abertura.elipse(CX, base - 1, nw + 2, 3.5)
    hombros.m &= ~abertura.m
    pintar(img, hombros, ropa, borde)
    for y in range(base + 6, T):
        punto(img, CX - s + 4 + (y - base - 6) // 3, y, sombra_de(ropa, 0.85))
        punto(img, CX + s - 4 - (y - base - 6) // 3, y, sombra_de(ropa, 0.8))

    dentro = color(p.get("dentro", "#f4f0e8"))
    if estilo == "polera":
        orilla = contorno(abertura.m) & hombros.m
        img[orilla] = oscuro(ropa, 0.72)
        img[mover(orilla, 0, 1) & hombros.m & ~orilla] = claro(ropa, 0.15)
        for x in range(CX - 9, CX + 10, 4):
            punto(img, x, T - 3, claro(ropa, 0.35))
    if estilo == "sudadera":
        capucha = Capa()
        capucha.elipse(CX, base, nw + 8, 5)
        capucha.m &= ~abertura.m
        capucha.m &= mover(abertura.m, 0, -3) | (np.mgrid[0:T, 0:T][0] >= base - 2)
        pintar(img, capucha, oscuro(ropa, 0.85), borde)
        col(img, CX - 3, base + 4, T - 2, color("#e8e0f0"))
        col(img, CX + 2, base + 4, T - 4, color("#e8e0f0"))
    if estilo in ("camisa", "uniforme"):
        for i in range(6):
            fila(img, CX - nw - 3 + i // 2, CX - nw - 2 + i, base - 2 + i, dentro)
            fila(img, CX + nw + 1 - i, CX + nw + 2 - i // 2, base - 2 + i, dentro)
        for i in range(6):
            punto(img, CX - nw - 4 + i // 2, base - 2 + i, oscuro(dentro, 0.6))
            punto(img, CX + nw + 3 - i // 2, base - 2 + i, oscuro(dentro, 0.6))
        col(img, CX, base + 8, T - 1, oscuro(ropa, 0.7))
        for y in range(base + 10, T, 4):
            punto(img, CX + 1, y, claro(ropa, 0.6))
    if estilo == "uniforme":
        fila(img, CX + 10, CX + 16, base + 6, color("#ffffff"))
        fila(img, CX + 10, CX + 16, base + 7, color("#c8c8c8"))
    if estilo == "kimono":
        for i in range(T - base + 2):
            y = base - 2 + i
            x_izq = CX - nw - 2 + i * 0.75
            x_der = CX + nw + 1 - i * 0.75
            if x_izq <= x_der + 2:
                fila(img, x_izq - 2, x_izq, y, dentro)
                punto(img, x_izq + 1, y, oscuro(ropa, 0.6))
            fila(img, x_der, x_der + 2, y, claro(dentro, 0.1))
            punto(img, x_der - 1, y, oscuro(dentro, 0.65))
    if estilo == "traje":
        camisa = Capa()
        camisa.poli([(CX - nw - 2, base - 2), (CX, T), (CX + nw + 2, base - 2)])
        camisa.m &= ~abertura.m | (np.mgrid[0:T, 0:T][0] >= base - 2)
        camisa.m &= ~Capa().m
        cam = Capa()
        cam.m = camisa.m & ~abertura.m
        cam.poli([(CX - nw - 2, base - 2), (CX - 1, base + 3), (CX, base + 2), (CX + 1, base + 3), (CX + nw + 2, base - 2), (CX + nw, base - 3), (CX - nw, base - 3)])
        pintar(img, cam, color("#f4f4f4"), None, luz=False)
        corbata = color(p.get("corbata", "#a02a2a"))
        fila(img, CX - 1, CX + 1, base + 2, oscuro(corbata, 0.7))
        for y in range(base + 3, T):
            a = 1 if y < base + 8 else 2
            fila(img, CX - a + 1, CX + a - 1, y, corbata)
            punto(img, CX + a - 1, y, oscuro(corbata, 0.75))
        for i in range(T - base):
            punto(img, CX - nw - 3 + i // 3 + 1, base - 1 + i, borde)
            punto(img, CX + nw + 2 - i // 3 - 1, base - 1 + i, borde)
            punto(img, CX - nw - 4 + i // 3 + 1, base - 1 + i, claro(ropa, 0.2))
    if estilo == "chaqueta":
        polo = color(p.get("dentro", "#2a2a32"))
        tela = Capa()
        tela.poli([(CX - nw - 3, base - 1), (CX - 6, T), (CX + 6, T), (CX + nw + 3, base - 1)])
        tela.m &= ~abertura.m
        pintar(img, tela, polo, None, luz=False)
        for y in range(base - 1, T):
            punto(img, CX - nw - 3 + (y - base) // 4, y, borde)
            punto(img, CX + nw + 2 - (y - base) // 4, y, borde)
        fila(img, CX - s + 8, CX - s + 12, base + 8, oscuro(ropa, 0.7))
    if estilo == "overol":
        camisa = Capa()
        camisa.m = hombros.m.copy()
        pintar(img, camisa, color("#f4f0e8"), oscuro(color("#f4f0e8"), 0.5))
        orilla = contorno(abertura.m) & hombros.m
        img[orilla] = color("#c8c0b0")
        peto = Capa()
        peto.rect(CX - 10, base + 6, CX + 9, T - 1)
        azul = color(p["ropa"]) if p["ropa"] != "#f4f0e8" else color("#3d6aa8")
        azul = color("#3d6aa8")
        pintar(img, peto, azul, oscuro(azul, 0.5))
        for x in [CX - 12, CX + 10]:
            for y in range(base, base + 7):
                punto(img, x, y, azul)
                punto(img, x + 1, y, oscuro(azul, 0.75))
        punto(img, CX - 8, base + 8, color("#e8c04a"))
        punto(img, CX + 7, base + 8, color("#e8c04a"))
        fila(img, CX - 4, CX + 3, base + 11, oscuro(azul, 0.7))
        col(img, CX - 4, base + 11, base + 15, oscuro(azul, 0.7))
        col(img, CX + 3, base + 11, base + 15, oscuro(azul, 0.7))

    sombra = Capa()
    a = ancho_cara(f["barbilla"] - 2, f)
    sombra.elipse(CX, f["barbilla"] + 0.5, max(a, nw + 1), 2.5)
    sombra.m &= cuello.m
    img[sombra.m] = sombra_de(piel, 0.7)


# ---------------- cabeza ----------------

def cabeza(img, p):
    f = p["cara"]
    piel = color(p["piel"])
    borde = oscuro(piel, 0.5)
    oy = p.get("ojos_y", 35)
    cara = mascara_cara(f)
    orejas = mascara_orejas(f, oy)
    todo = cara.m | orejas.m
    img[todo] = piel
    img[contorno(todo)] = borde
    img[orejas.m & ~cara.m] = sombra_de(piel, 0.9)
    for lado in [-1, 1]:
        a = ancho_cara(oy + 2, f)
        x = int(round(CX + lado * (a + 0.5))) - (1 if lado > 0 else 0)
        col(img, x + lado, oy + 1, oy + 3, sombra_de(piel, 0.72))
    for y in range(T):
        xs = np.nonzero(cara.m[y])[0]
        if len(xs) == 0:
            continue
        if y > f["y_ancho"] - 2:
            punto(img, xs[-1], y, sombra_de(piel, 0.85))
            punto(img, xs[-2], y, sombra_de(piel, 0.92))
        if y > f["barbilla"] - 3 and len(xs) > 4:
            fila(img, xs[0] + 1, xs[-1] - 1, y, sombra_de(piel, 0.93))
    return cara


def detalles_cara(img, p, cara_m):
    piel = color(p["piel"])
    oy = p.get("ojos_y", 35)
    edad = p.get("edad", "joven")
    if edad == "mayor":
        for lado in [-1, 1]:
            punto(img, CX + lado * 12, oy + 1, sombra_de(piel, 0.8))
            punto(img, CX + lado * 12, oy + 3, sombra_de(piel, 0.8))
            punto(img, CX + lado * 5, oy + 12, sombra_de(piel, 0.82))
            punto(img, CX + lado * 5, oy + 11, sombra_de(piel, 0.86))
            fila(img, CX + lado * 9 - 1, CX + lado * 9 + 1, oy + 6, sombra_de(piel, 0.86))
        fila(img, CX - 3, CX + 2, oy - 9, sombra_de(piel, 0.88))
    if p.get("barba_sombra"):
        f = p["cara"]
        for y in range(oy + 12, f["barbilla"] + 1):
            xs = np.nonzero(cara_m[y])[0]
            for x in xs[2:-2]:
                if abs(x - CX) > 4 or y > oy + 15:
                    punto(img, x, y, mezcla(img[y, x], color(p["pelo"]), 0.13))
    if p.get("pecas"):
        for x, yy in [(-10, 7), (-8, 8), (-11, 9), (9, 7), (7, 8), (10, 9)]:
            punto(img, CX + x, oy + yy, sombra_de(piel, 0.72))
    if p.get("lunar"):
        x, y = p["lunar"]
        punto(img, x, y, oscuro(piel, 0.45))
    if p.get("curita"):
        x, y = p["curita"]
        fila(img, x, x + 4, y, color("#f0d8b0"))
        fila(img, x, x + 4, y + 1, color("#e8c898"))
        punto(img, x + 2, y, color("#d8b080"))
        punto(img, x + 2, y + 1, color("#d8b080"))
    if p.get("cicatriz"):
        x, y = p["cicatriz"]
        for i in range(3):
            punto(img, x + i, y + i, sombra_de(piel, 0.7))


def ojo(img, cx, y, p, cara, derecho):
    linea = color(p.get("linea", "#2a1a1a"))
    iris = color(p.get("ojos", "#4a2e1e"))
    blanco = color("#fbf7f2")
    piel = color(p["piel"])
    forma = p.get("forma_ojos", "suave")
    mujer = p.get("mujer", False)
    paso = 1 if derecho else -1
    w = {"grande": 3, "suave": 2, "afilado": 3, "serio": 2, "cansado": 2, "caido": 3}[forma]
    h = {"grande": 7, "suave": 6, "afilado": 5, "serio": 5, "cansado": 5, "caido": 6}[forma]
    if cara == "feliz":
        if forma in ("cansado", "afilado"):
            fila(img, cx - w, cx + w, y + 3, linea)
            punto(img, cx - w - 1, y + 4, linea)
            punto(img, cx + w + 1, y + 4, linea)
        else:
            fila(img, cx - w + 1, cx + w - 1, y + 2, linea)
            punto(img, cx - w, y + 3, linea)
            punto(img, cx + w, y + 3, linea)
            punto(img, cx - w - 1, y + 4, linea)
            punto(img, cx + w + 1, y + 4, linea)
        if mujer:
            punto(img, cx + (w + 1) * paso, y + 2, linea)
        return
    if cara == "parpadeo":
        fila(img, cx - w, cx + w, y + h - 2, linea)
        punto(img, cx + (w + 1) * paso, y + h - 3, linea)
        fila(img, cx - w + 1, cx + w - 1, y + h - 1, sombra_de(piel, 0.85))
        if mujer:
            punto(img, cx + (w + 1) * paso, y + h - 4, linea)
        return
    if cara == "sorprendido":
        h += 1
        y -= 1
    for yy in range(y + 1, y + h):
        fila(img, cx - w, cx + w, yy, blanco)
    for i, yy in enumerate(range(y + 1, y + h)):
        t = i / max(1, h - 2)
        tono = oscuro(iris, 0.45) if t < 0.3 else (iris if t < 0.75 else claro(iris, 0.3))
        ancho_iris = w - 1 if w > 2 else 1
        fila(img, cx - ancho_iris, cx + ancho_iris, yy, tono)
    if cara != "sorprendido":
        for yy in range(y + 2, y + h - 1):
            punto(img, cx, yy, oscuro(iris, 0.3))
            if w == 3:
                punto(img, cx + paso, yy, oscuro(iris, 0.35))
    punto(img, cx - 1, y + 2, color("#ffffff"))
    if h >= 5:
        punto(img, cx - 1, y + 3, color("#ffffff"))
        punto(img, cx + 1, y + h - 2, claro(iris, 0.7))
    fila(img, cx - w, cx + w, y, linea)
    if forma == "afilado":
        punto(img, cx + (w + 1) * paso, y, linea)
        punto(img, cx + (w + 2) * paso, y - 1, linea)
        punto(img, cx - w * paso, y + 1, linea)
    elif forma == "cansado":
        fila(img, cx - w, cx + w, y - 2, sombra_de(piel, 0.82))
        fila(img, cx - w + 1, cx + w, y + 1, linea) if derecho else fila(img, cx - w, cx + w - 1, y + 1, linea)
    elif forma == "serio":
        fila(img, cx - w, cx + w, y + 1, oscuro(linea, 1.0))
        punto(img, cx + (w + 1) * paso, y + 1, linea)
    elif forma == "caido":
        punto(img, cx + w * paso, y, piel)
        punto(img, cx + w * paso, y + 1, linea)
        punto(img, cx + (w + 1) * paso, y + 2, linea)
        punto(img, cx - w * paso, y + 1, blanco)
    else:
        punto(img, cx + (w + 1) * paso, y + 1, linea)
    fila(img, cx - w + 1, cx + w - 1, y + h, sombra_de(piel, 0.8))
    if mujer:
        fila(img, cx - w + (1 if derecho else 0), cx + w - (0 if derecho else 1), y - 1, linea)
        punto(img, cx + (w + 1) * paso, y, linea)
        punto(img, cx + (w + 2) * paso, y - 1, linea)
    if p.get("delineado"):
        fila(img, cx - w, cx + w, y - 1, linea)
        punto(img, cx + (w + 1) * paso, y - 1, linea)
        punto(img, cx + (w + 2) * paso, y - 2, linea)
        punto(img, cx + (w + 3) * paso, y - 3, linea)
    if p.get("ojeras"):
        fila(img, cx - w + 1, cx + w - 1, y + h + 1, sombra_de(piel, 0.88))
    if cara == "triste":
        punto(img, cx - w * paso, y + 1, linea)
        punto(img, cx + w * paso, y, piel)
        punto(img, cx - (w - 1) * paso, y + 1, linea)


def ceja(img, cx, y, p, cara, derecho):
    c = oscuro(color(p["pelo"]), 0.6)
    if p.get("cejas_color"):
        c = color(p["cejas_color"])
    forma = p.get("cejas", "normal")
    paso = 1 if derecho else -1
    if cara == "sorprendido":
        y -= 2
    if cara == "triste":
        punto(img, cx - 3 * paso, y + 1, c)
        punto(img, cx - 2 * paso, y + 1, c)
        punto(img, cx - paso, y, c)
        punto(img, cx, y, c)
        punto(img, cx + paso, y - 1, c)
        punto(img, cx + 2 * paso, y - 1, c)
        if forma == "gruesas":
            punto(img, cx - paso, y + 1, c)
            punto(img, cx, y + 1, c)
        return
    if forma == "gruesas":
        fila(img, cx - 3, cx + 3, y, c)
        fila(img, cx - 3 + (1 if derecho else 0), cx + 3 - (0 if derecho else 1), y - 1, c)
        if cara == "feliz":
            punto(img, cx - 3 * paso, y + 1, c)
        else:
            punto(img, cx - 3 * paso, y + 1, c)
            punto(img, cx - 2 * paso, y + 1, c)
    elif forma == "finas":
        fila(img, cx - 1, cx + 1, y - 1, c)
        punto(img, cx - 2 * paso, y, c)
        punto(img, cx + 2 * paso, y, c)
    elif forma == "arqueadas":
        fila(img, cx - 1, cx + 1, y - 1, c)
        punto(img, cx - 2 * paso, y, c)
        punto(img, cx + 2 * paso, y, c)
        punto(img, cx + 3 * paso, y + 1, c)
    elif forma == "timidas":
        punto(img, cx - 2 * paso, y - 1, c)
        punto(img, cx - paso, y - 1, c)
        fila(img, cx, cx, y, c)
        punto(img, cx + paso, y, c)
        punto(img, cx + 2 * paso, y + 1, c)
    elif forma == "decididas":
        punto(img, cx - 3 * paso, y + 1, c)
        punto(img, cx - 2 * paso, y + 1, c)
        fila(img, cx - 1, cx + 1, y, c)
        punto(img, cx + 2 * paso, y - 1, c)
        punto(img, cx + 3 * paso, y - 1, c)
        punto(img, cx - paso, y + 1, c)
    else:
        fila(img, cx - 2, cx + 2, y, c)
        punto(img, cx + 3 * paso, y + 1, c)


def nariz(img, p):
    piel = color(p["piel"])
    oy = p.get("ojos_y", 35)
    forma = p.get("nariz", "punto")
    y = oy + 7
    s = sombra_de(piel, 0.78)
    if forma == "punto":
        punto(img, CX, y + 1, s)
        punto(img, CX - 1, y + 2, sombra_de(piel, 0.88))
    elif forma == "larga":
        col(img, CX + 1, y - 3, y + 1, sombra_de(piel, 0.88))
        punto(img, CX, y + 2, s)
        punto(img, CX - 1, y + 2, s)
        punto(img, CX + 1, y + 2, sombra_de(piel, 0.85))
    elif forma == "ancha":
        col(img, CX + 1, y - 2, y, sombra_de(piel, 0.9))
        fila(img, CX - 2, CX + 2, y + 2, sombra_de(piel, 0.85))
        punto(img, CX - 2, y + 1, s)
        punto(img, CX + 2, y + 1, s)
    elif forma == "chata":
        punto(img, CX - 1, y + 1, s)
        punto(img, CX + 1, y + 1, s)
        punto(img, CX + 1, y, claro(piel, 0.3))


def boca(img, p, cara):
    piel = color(p["piel"])
    labio = oscuro(piel, 0.5)
    rojo = color("#9a3434")
    lengua = color("#e87a7a")
    diente = color("#fbf7f2")
    oy = p.get("ojos_y", 35)
    y = p.get("boca_y", oy + 13)
    a = p.get("boca", 2)
    if cara in ("normal", "parpadeo"):
        estilo = p.get("boca_normal", "recta")
        if estilo == "sonrisa":
            fila(img, CX - a + 1, CX + a - 1, y, labio)
            punto(img, CX - a, y - 1, labio)
            punto(img, CX + a, y - 1, labio)
        elif estilo == "seria":
            fila(img, CX - a, CX + a, y, labio)
        elif estilo == "picara":
            fila(img, CX - a, CX + a - 1, y, labio)
            punto(img, CX + a, y - 1, labio)
        else:
            fila(img, CX - a + 1, CX + a - 1, y, labio)
            punto(img, CX - a, y - 1, sombra_de(piel, 0.8))
            punto(img, CX + a, y - 1, sombra_de(piel, 0.8))
        fila(img, CX - 1, CX + 1, y + 2, sombra_de(piel, 0.9))
    elif cara == "feliz":
        fila(img, CX - a - 1, CX + a + 1, y - 1, labio)
        fila(img, CX - a, CX + a, y, diente)
        fila(img, CX - a + 1, CX + a - 1, y + 1, rojo)
        fila(img, CX - a + 2, CX + a - 2, y + 2, lengua)
        punto(img, CX - a, y + 1, labio)
        punto(img, CX + a, y + 1, labio)
        fila(img, CX - a + 1, CX + a - 1, y + 3, labio)
        if p.get("diente_roto"):
            punto(img, CX + 1, y, rojo)
    elif cara == "triste":
        fila(img, CX - a + 1, CX + a - 1, y, labio)
        punto(img, CX - a, y + 1, labio)
        punto(img, CX + a, y + 1, labio)
    elif cara == "sorprendido":
        fila(img, CX - 1, CX + 1, y - 1, labio)
        punto(img, CX - 2, y, labio)
        punto(img, CX + 2, y, labio)
        fila(img, CX - 1, CX + 1, y, rojo)
        fila(img, CX - 1, CX + 1, y + 1, lengua)
        punto(img, CX - 2, y + 1, labio)
        punto(img, CX + 2, y + 1, labio)
        fila(img, CX - 1, CX + 1, y + 2, labio)
    elif cara == "hablando":
        fila(img, CX - a, CX + a, y - 1, labio)
        fila(img, CX - a + 1, CX + a - 1, y, rojo)
        punto(img, CX - a, y, labio)
        punto(img, CX + a, y, labio)
        fila(img, CX - a + 1, CX + a - 1, y + 1, labio)


def rostro(img, p, cara):
    piel = color(p["piel"])
    oy = p.get("ojos_y", 35)
    sep = p.get("separacion", 7)
    ojo(img, CX - sep, oy, p, cara, False)
    ojo(img, CX + sep - 1, oy, p, cara, True)
    ceja(img, CX - sep, oy - 4, p, cara, False)
    ceja(img, CX + sep - 1, oy - 4, p, cara, True)
    nariz(img, p)
    rubor = mezcla(piel, color("#f07a7a"), 0.45 if cara == "feliz" else 0.22)
    if cara != "triste" and p.get("rubor", True):
        fila(img, CX - sep - 3, CX - sep, oy + 8, rubor)
        fila(img, CX + sep - 1, CX + sep + 2, oy + 8, rubor)
    if p.get("bigote"):
        c = color(p.get("bigote_color", p["pelo"]))
        y = p.get("boca_y", oy + 13) - 2
        fila(img, CX - 3, CX + 3, y, c)
        fila(img, CX - 4, CX - 2, y + 1, oscuro(c, 0.8))
        fila(img, CX + 2, CX + 4, y + 1, oscuro(c, 0.8))
        punto(img, CX, y, oscuro(c, 0.75))
    boca(img, p, cara)
    if cara == "triste" and p.get("lagrima", True):
        punto(img, CX - sep - 2, oy + 7, color("#9ad0f0"))
        punto(img, CX - sep - 2, oy + 8, color("#6ab0e0"))
    if cara == "feliz" and p.get("edad") == "nino":
        punto(img, CX - sep - 3, oy + 7, claro(rubor, 0.5))


# ---------------- pelo ----------------
# el pelo se arma con mechones; cada mechon tiene su luz y su sombra

def mechon(img, puntos, c, b, m_total):
    capa = Capa()
    capa.poli(puntos)
    img[capa.m] = c
    img[capa.m & ~mover(capa.m, -1, -1)] = sombra_de(c, 0.72)
    img[capa.m & ~mover(capa.m, 2, 0) & mover(capa.m, -1, 0)] = sombra_de(c, 0.86)
    m_total |= capa.m


def brillo_pelo(img, m, c, cy, rx, ry):
    for y in range(T):
        for x in range(T):
            if not m[y, x]:
                continue
            d = math.hypot((x - CX + 3) / rx, (y - cy) / ry)
            ang = math.degrees(math.atan2(y - cy, x - CX + 3))
            if 0.78 < d < 0.9 and -165 < ang < -25 and (x // 3) % 3 != 2:
                img[y, x] = claro(c, 0.3)


def pelo_atras(img, p):
    c = oscuro(color(p["pelo"]), 0.8)
    b = oscuro(c, 0.45)
    capa = Capa()
    estilo = p["peinado"]
    f = p["cara"]
    if estilo == "largo":
        capa.elipse(CX, 27, f["ancho"] + 5, 18)
        capa.poli([(CX - f["ancho"] - 5, 27), (CX - f["ancho"] - 6, T), (CX + f["ancho"] + 6, T), (CX + f["ancho"] + 5, 27)])
    if estilo == "trenzas_largas":
        capa.elipse(CX, 27, f["ancho"] + 4, 17)
        capa.rect(CX - f["ancho"] - 3, 27, CX + f["ancho"] + 2, 50)
    if estilo == "bob":
        capa.elipse(CX, 27, f["ancho"] + 5, 18)
        capa.poli([(CX - f["ancho"] - 5, 27), (CX - f["ancho"] - 5, 49), (CX + f["ancho"] + 5, 49), (CX + f["ancho"] + 5, 27)])
    if estilo == "coletas":
        capa.elipse(CX, 27, f["ancho"] + 4, 17)
    if estilo == "hime":
        capa.elipse(CX, 27, f["ancho"] + 5, 18)
        capa.poli([(CX - f["ancho"] - 5, 27), (CX - f["ancho"] - 6, T), (CX + f["ancho"] + 6, T), (CX + f["ancho"] + 5, 27)])
    if estilo == "lateral":
        capa.elipse(CX, 27, f["ancho"] + 4, 17)
        capa.poli([(CX + 10, 18), (CX + 23, 28), (CX + 25, 50), (CX + 20, 60), (CX + 17, 34)])
    if estilo == "mono":
        capa.elipse(CX, 10, 8, 6.5)
    if capa.m.any():
        pintar(img, capa, c, b)
        if estilo in ("largo", "bob", "trenzas_largas", "hime"):
            for x in range(CX - f["ancho"] - 4, CX + f["ancho"] + 5, 3):
                for y in range(34, T):
                    if capa.m[y, x] and (y + x) % 5 == 0:
                        punto(img, x, y, oscuro(c, 0.8))
        if estilo == "mono":
            for x in range(CX - 6, CX + 6, 3):
                col(img, x, 6, 14, oscuro(c, 0.85))
    if estilo == "coletas":
        coletas(img, p)


def coletas(img, p):
    c = color(p["pelo"])
    b = oscuro(c, 0.42)
    f = p["cara"]
    ty = p.get("ojos_y", 35) + 3
    for lado in [-1, 1]:
        tx = CX + lado * (f["ancho"] + 2)
        total = np.zeros((T, T), bool)
        partes = [
            [(tx, ty - 3), (tx + lado * 8, ty + 2), (tx + lado * 11, ty + 12), (tx + lado * 9, ty + 22), (tx + lado * 5, ty + 27), (tx + lado * 5, ty + 15), (tx + lado * 1, ty + 4)],
            [(tx + lado * 2, ty + 1), (tx + lado * 6, ty + 10), (tx + lado * 6, ty + 21), (tx + lado * 3, ty + 25), (tx + lado * 2, ty + 12)],
            [(tx + lado * 7, ty + 6), (tx + lado * 12, ty + 15), (tx + lado * 11, ty + 24), (tx + lado * 8, ty + 19)],
        ]
        for puntos in partes:
            mechon(img, puntos, c, b, total)
        img[contorno(total)] = b
        for y in range(ty + 6, ty + 24, 5):
            punto(img, tx + lado * 7, y, claro(c, 0.25))


def pelo_frente(img, p):
    c = color(p["pelo"])
    b = oscuro(c, 0.42)
    f = p["cara"]
    ar = f["arriba"]
    w = f["ancho"]
    estilo = p["peinado"]
    total = np.zeros((T, T), bool)
    base = Capa()
    base.elipse(CX, ar + 9, w + 3, 10.5)
    base.rect(CX - w - 3, ar + 9, CX + w + 2, ar + 11)
    if estilo == "mono":
        base = Capa()
        base.elipse(CX, ar + 10, w + 2, 10)
        base.rect(CX - w - 2, ar + 10, CX + w + 1, ar + 12)
    img[base.m] = sombra_de(c, 0.86)
    total |= base.m

    def m(puntos):
        mechon(img, puntos, c, b, total)

    if estilo == "puntas":
        for x0, ang in [(-14, -150), (-8, -125), (-1, -95), (6, -70), (12, -45), (16, -20)]:
            largo = 11 if abs(ang + 95) < 40 else 9
            px = CX + x0 + math.cos(math.radians(ang)) * largo
            py = ar + 4 + math.sin(math.radians(ang)) * largo
            m([(CX + x0 - 4, ar + 8), (px, py), (CX + x0 + 4, ar + 7)])
        for x0, largo in [(-w - 2, 8), (-10, 9), (-4, 11), (2, 8), (8, 10), (w - 2, 7)]:
            m([(CX + x0, ar + 7), (CX + x0 + 2, ar + 9 + largo), (CX + x0 + 6, ar + 7)])
        m([(CX - w - 3, ar + 8), (CX - w - 2, ar + 22), (CX - w + 1, ar + 9)])
        m([(CX + w + 2, ar + 8), (CX + w + 1, ar + 20), (CX + w - 2, ar + 9)])
    if estilo == "corto":
        for x0, largo in [(-w - 3, 9), (-w + 3, 6), (-5, 5), (1, 6), (7, 4), (w - 4, 7)]:
            m([(CX + x0, ar + 4), (CX + x0 + 1, ar + 9 + largo), (CX + x0 + 7, ar + 5)])
        m([(CX - w - 3, ar + 6), (CX - w - 2, ar + 23), (CX - w + 1, ar + 8)])
        m([(CX + w + 2, ar + 6), (CX + w + 1, ar + 23), (CX + w - 2, ar + 8)])
    if estilo == "desordenado":
        for x0, y0 in [(-12, -3), (-5, -6), (3, -5), (10, -2)]:
            m([(CX + x0 - 5, ar + 5), (CX + x0 + 2, ar + y0), (CX + x0 + 5, ar + 5)])
        for x0, largo in [(-w - 3, 12), (-w + 2, 9), (-6, 12), (0, 7), (5, 11), (w - 5, 9)]:
            m([(CX + x0, ar + 5), (CX + x0 + 3, ar + 9 + largo), (CX + x0 + 7, ar + 5)])
        m([(CX - w - 4, ar + 6), (CX - w - 2, ar + 27), (CX - w + 1, ar + 8)])
        m([(CX + w + 3, ar + 6), (CX + w + 1, ar + 27), (CX + w - 2, ar + 8)])
    if estilo == "raya":
        m([(CX - w - 3, ar + 9), (CX - 4, ar + 1), (CX + 2, ar + 2), (CX - 6, ar + 12), (CX - w - 1, ar + 19)])
        m([(CX + 2, ar + 2), (CX + w + 3, ar + 8), (CX + w + 2, ar + 18), (CX + w - 3, ar + 11), (CX + 4, ar + 9)])
        m([(CX - w - 3, ar + 8), (CX - w - 2, ar + 25), (CX - w + 1, ar + 9)])
        m([(CX + w + 2, ar + 8), (CX + w + 1, ar + 22), (CX + w - 2, ar + 9)])
    if estilo == "mono":
        for x0 in range(-w - 1, w, 5):
            m([(CX + x0, ar + 4), (CX + x0 + 2, ar + 12), (CX + x0 + 6, ar + 4)])
        m([(CX - w - 2, ar + 8), (CX - w - 1, ar + 20), (CX - w + 2, ar + 10)])
        m([(CX + w + 1, ar + 8), (CX + w, ar + 20), (CX + w - 3, ar + 10)])
        bollo = Capa()
        bollo.elipse(CX, ar - 3, 6.5, 5.5)
        pintar(img, bollo, c, b)
        fila(img, CX - 4, CX + 3, ar + 1, sombra_de(c, 0.75))
        total |= bollo.m
    if estilo == "largo":
        for x0, largo in [(-w - 2, 12), (-w + 4, 10), (-3, 12), (3, 9), (w - 5, 11)]:
            m([(CX + x0, ar + 4), (CX + x0 + 2, ar + 9 + largo), (CX + x0 + 7, ar + 4)])
        m([(CX - w - 4, ar + 6), (CX - w - 4, 54), (CX - w + 1, 54), (CX - w + 1, ar + 9)])
        m([(CX + w + 3, ar + 6), (CX + w + 3, 54), (CX + w - 2, 54), (CX + w - 2, ar + 9)])
    if estilo == "hime":
        for x0 in range(-w - 3, w + 2, 5):
            m([(CX + x0, ar + 3), (CX + x0, ar + 13), (CX + x0 + 6, ar + 13), (CX + x0 + 6, ar + 3)])
        m([(CX - w - 5, ar + 6), (CX - w - 5, f["barbilla"] - 2), (CX - w, f["barbilla"] - 2), (CX - w, ar + 12)])
        m([(CX + w + 4, ar + 6), (CX + w + 4, f["barbilla"] - 2), (CX + w - 1, f["barbilla"] - 2), (CX + w - 1, ar + 12)])
    if estilo == "trenzas_largas":
        m([(CX, ar + 1), (CX - w - 4, ar + 8), (CX - w - 3, ar + 24), (CX - w + 2, ar + 15), (CX - 6, ar + 10), (CX - 1, ar + 6)])
        m([(CX, ar + 1), (CX + w + 3, ar + 8), (CX + w + 2, ar + 24), (CX + w - 3, ar + 15), (CX + 5, ar + 10), (CX, ar + 6)])
        m([(CX - w - 4, ar + 8), (CX - w - 4, 52), (CX - w + 1, 52), (CX - w + 1, ar + 12)])
        m([(CX + w + 3, ar + 8), (CX + w + 3, 52), (CX + w - 2, 52), (CX + w - 2, ar + 12)])
    if estilo == "bob":
        for x0, largo in [(-w - 1, 10), (-w + 5, 11), (-2, 11), (4, 10), (w - 5, 10)]:
            m([(CX + x0, ar + 4), (CX + x0 + 1, ar + 9 + largo), (CX + x0 + 6, ar + 4)])
        m([(CX - w - 5, ar + 8), (CX - w - 6, 49), (CX - w + 1, 50), (CX - w + 1, ar + 10)])
        m([(CX + w + 4, ar + 8), (CX + w + 5, 49), (CX + w - 2, 50), (CX + w - 2, ar + 10)])
    if estilo == "coletas":
        for x0, largo in [(-w - 2, 8), (-w + 4, 10), (-3, 7), (3, 10), (w - 5, 8)]:
            m([(CX + x0, ar + 4), (CX + x0 + 2, ar + 9 + largo), (CX + x0 + 7, ar + 4)])
        m([(CX - w - 3, ar + 7), (CX - w - 2, ar + 24), (CX - w + 1, ar + 9)])
        m([(CX + w + 2, ar + 7), (CX + w + 1, ar + 24), (CX + w - 2, ar + 9)])
    if estilo == "lateral":
        m([(CX - w - 3, ar + 8), (CX - 2, ar + 1), (CX + w + 2, ar + 6), (CX + 4, ar + 9), (CX - 6, ar + 19), (CX - w - 1, ar + 21)])
        for x0, largo in [(-8, 8), (-3, 6)]:
            m([(CX + x0, ar + 6), (CX + x0 - 1, ar + 10 + largo), (CX + x0 + 5, ar + 7)])
        m([(CX - w - 3, ar + 8), (CX - w - 2, ar + 26), (CX - w + 1, ar + 10)])
        m([(CX + w + 2, ar + 6), (CX + w + 1, ar + 20), (CX + w - 2, ar + 9)])

    piel = color(p["piel"])
    cara = mascara_cara(f)
    debajo = mover(total, 0, 1) & ~total & cara.m
    img[debajo] = sombra_de(piel, 0.8)
    img[mover(debajo, 0, 1) & ~total & cara.m & ~debajo] = sombra_de(piel, 0.9)
    img[contorno(total)] = b
    brillo_pelo(img, total, c, ar + 11, w + 1, 11)
    if p.get("mecha"):
        mecha = color(p["mecha"])
        for y in range(ar + 3, f["barbilla"] - 1):
            for x in [CX + w - 1, CX + w]:
                if total[y, x] and not contorno(total)[y, x]:
                    punto(img, x, y, mecha if y % 4 else claro(mecha, 0.3))
        for y in range(ar + 3, ar + 13):
            for x in range(CX + 3, CX + 6):
                if total[y, x]:
                    punto(img, x, y, mecha)
    if estilo == "trenzas_largas":
        for lado in [CX - w - 2, CX + w + 1]:
            for y in range(50, 68, 4):
                t = Capa()
                t.elipse(lado + 0.5, y + 2.5, 3.2, 2.6)
                pintar(img, t, c, b)
            fila(img, lado - 1, lado + 1, 69, color(p.get("lazo", "#c84a4a")))
            fila(img, lado - 2, lado + 2, 70, color(p.get("lazo", "#c84a4a")))
    if estilo == "coletas":
        ty = p.get("ojos_y", 35) + 3
        lazo = color(p.get("lazo", "#e8c04a"))
        for lado in [-1, 1]:
            tx = CX + lado * (w + 3)
            for dy in range(-2, 2):
                fila(img, tx - 1, tx + 1, ty + dy, lazo if dy < 0 else oscuro(lazo, 0.7))
            punto(img, tx + lado * 2, ty - 3, lazo)
            punto(img, tx + lado * 2, ty + 1, lazo)
    if estilo == "lateral":
        fila(img, CX + 17, CX + 21, 29, color(p.get("lazo", "#e85a6a")))


# ---------------- accesorios ----------------

def accesorios(img, p):
    f = p["cara"]
    ar = f["arriba"]
    w = f["ancho"]
    oy = p.get("ojos_y", 35)
    sep = p.get("separacion", 7)
    for a in p.get("accesorios", []):
        if a == "gorra":
            c = color("#c83a32")
            g = Capa()
            g.elipse(CX, ar + 8, w + 4, 11)
            g.rect(CX - w - 4, ar + 8, CX + w + 3, ar + 12)
            pintar(img, g, c, oscuro(c, 0.45))
            for x in [CX - 6, CX + 5]:
                col(img, x, ar, ar + 11, sombra_de(c, 0.85))
            v = Capa()
            v.poli([(CX - w - 4, ar + 13), (CX, ar + 11), (CX + w + 4, ar + 13), (CX + w + 5, ar + 16), (CX - w - 5, ar + 16)])
            pintar(img, v, oscuro(c, 0.8), oscuro(c, 0.4), luz=False)
            fila(img, CX - w - 3, CX + w + 3, ar + 17, sombra_de(color(p["piel"]), 0.75))
            for dx, dy in [(0, 0), (1, 0), (0, 1), (1, 1)]:
                punto(img, CX - 1 + dx, ar + dy, color("#f4f4f4"))
            fila(img, CX - 4, CX + 3, ar + 6, color("#f4f4f4"))
            fila(img, CX - 3, CX + 2, ar + 7, color("#d8d8d8"))
        if a == "lentes":
            m = color(p.get("lentes", "#3a3a4a"))
            redondos = p.get("lentes_forma") == "redondos"
            for cx in [CX - sep, CX + sep - 1]:
                if redondos:
                    anillo = Capa()
                    anillo.elipse(cx + 0.5, oy + 3.5, 4.6, 4.2)
                    hueco = Capa()
                    hueco.elipse(cx + 0.5, oy + 3.5, 3.6, 3.2)
                    img[anillo.m & ~hueco.m] = m
                else:
                    fila(img, cx - 4, cx + 4, oy - 1, m)
                    fila(img, cx - 4, cx + 4, oy + 6, m)
                    col(img, cx - 4, oy - 1, oy + 6, m)
                    col(img, cx + 4, oy - 1, oy + 6, m)
                punto(img, cx + 2, oy, color("#ffffff"))
                punto(img, cx + 3, oy + 1, claro(color("#ffffff"), 0.0))
            fila(img, CX - sep + 5, CX + sep - 6, oy + 1, m)
            fila(img, CX - w, CX - sep - 5, oy + 1, m)
            fila(img, CX + sep + 4, CX + w - 1, oy + 1, m)
        if a == "banda":
            c = color(p.get("banda", "#3a8a4a"))
            g = Capa()
            g.poli([(CX - w - 3, ar + 9), (CX + w + 3, ar + 8), (CX + w + 3, ar + 12), (CX - w - 3, ar + 13)])
            pintar(img, g, c, oscuro(c, 0.45))
            fila(img, CX - w - 2, CX + w + 2, ar + 10, claro(c, 0.2))
            g2 = Capa()
            g2.poli([(CX + w + 2, ar + 8), (CX + w + 10, ar + 3), (CX + w + 12, ar + 7), (CX + w + 5, ar + 12)])
            g2.poli([(CX + w + 3, ar + 10), (CX + w + 11, ar + 13), (CX + w + 9, ar + 16), (CX + w + 3, ar + 12)])
            pintar(img, g2, c, oscuro(c, 0.45))
            for x in [CX - 2, CX - 1, CX, CX + 1]:
                punto(img, x, ar + 11, color("#f4f0e0"))
        if a == "toalla":
            c = color("#f2f0ea")
            g = Capa()
            g.poli([(CX - w - 4, ar + 9), (CX - 4, ar + 4), (CX + 6, ar + 4), (CX + w + 4, ar + 8), (CX + w + 4, ar + 13), (CX - w - 4, ar + 14)])
            pintar(img, g, c, oscuro(c, 0.55))
            for x in range(CX - w - 2, CX + w + 3, 3):
                punto(img, x, ar + 11, color("#7aa0c8"))
            g2 = Capa()
            g2.poli([(CX + w + 2, ar + 7), (CX + w + 9, ar + 4), (CX + w + 9, ar + 10), (CX + w + 3, ar + 12)])
            pintar(img, g2, c, oscuro(c, 0.55))
        if a == "panuelo":
            c = color("#d03a3a")
            g = Capa()
            g.elipse(CX, ar + 7, w + 3, 10)
            g.rect(CX - w - 3, ar + 7, CX + w + 2, ar + 11)
            pintar(img, g, c, oscuro(c, 0.45))
            for y in range(ar - 1, ar + 12, 3):
                for x in range(CX - w + (y % 2) * 2, CX + w, 5):
                    punto(img, x, y, color("#ffffff"))
            g2 = Capa()
            g2.poli([(CX + w, ar + 4), (CX + w + 8, ar), (CX + w + 10, ar + 6), (CX + w + 4, ar + 10)])
            pintar(img, g2, c, oscuro(c, 0.45))
        if a == "audifonos":
            c = color("#3a2a4a")
            for x in range(CX - w - 3, CX + w + 3):
                y = int(ar - 4 + ((x - CX) / (w + 3.0)) ** 2 * 22)
                punto(img, x, y, c)
                punto(img, x, y + 1, claro(c, 0.25))
            for lado in [CX - w - 3, CX + w + 2]:
                g = Capa()
                g.elipse(lado + 0.5, oy + 2, 3.8, 5.8)
                pintar(img, g, c, oscuro(c, 0.4))
                punto(img, lado, oy + 2, color("#c87ae8"))
                punto(img, lado, oy + 1, color("#e8b0ff"))
        if a == "horquilla":
            c = color(p.get("horquilla", "#e8c04a"))
            fila(img, CX + 6, CX + 11, ar + 10, c)
            fila(img, CX + 6, CX + 11, ar + 11, oscuro(c, 0.7))
        if a == "flores":
            for x, y in [(CX - 13, ar + 4), (CX + 13, ar + 6)]:
                for dx, dy in [(0, -1), (-1, 0), (1, 0), (0, 1)]:
                    punto(img, x + dx, y + dy, color("#e85a6a"))
                punto(img, x, y, color("#f8e070"))
        if a == "palillo":
            for i in range(10):
                punto(img, CX + 2 + i, ar - 2 - i // 2, color("#8a4a2a"))
            punto(img, CX + 12, ar - 7, color("#d84a4a"))
            punto(img, CX + 13, ar - 7, color("#d84a4a"))
            punto(img, CX + 12, ar - 8, color("#f07a7a"))
        if a == "gorra_tren":
            c = color("#24305a")
            g = Capa()
            g.poli([(CX - w - 3, ar + 12), (CX - w - 4, ar + 2), (CX, ar - 2), (CX + w + 4, ar + 2), (CX + w + 3, ar + 12)])
            pintar(img, g, c, oscuro(c, 0.45))
            fila(img, CX - w - 3, CX + w + 2, ar + 10, color("#d8b04a"))
            fila(img, CX - w - 3, CX + w + 2, ar + 11, oscuro(color("#d8b04a"), 0.7))
            v = Capa()
            v.poli([(CX - w - 2, ar + 13), (CX + w + 2, ar + 13), (CX + w, ar + 16), (CX - w, ar + 16)])
            pintar(img, v, color("#14182a"), color("#0a0c14"), luz=False)
            fila(img, CX - w, CX + w - 1, ar + 17, sombra_de(color(p["piel"]), 0.75))
            for dx, dy in [(0, 0), (1, 0), (0, 1), (1, 1), (-1, 1), (2, 1), (0, 2), (1, 2)]:
                punto(img, CX - 1 + dx, ar + 3 + dy, color("#e8c860"))
        if a == "aretes":
            a2 = ancho_cara(oy + 5, f)
            for x in [CX - a2 - 1, CX + a2]:
                punto(img, x, oy + 7, color(p.get("aretes", "#e8c04a")))
                punto(img, x, oy + 8, oscuro(color(p.get("aretes", "#e8c04a")), 0.7))
        if a == "lapiz":
            for i in range(9):
                punto(img, CX + w - 2 + i // 3, ar + 6 + i, color("#e8c04a"))
            punto(img, CX + w + 1, ar + 15, color("#3a3a3a"))
        if a == "insignia":
            fila(img, CX + 12, CX + 15, 66, color("#d8b04a"))
            fila(img, CX + 12, CX + 15, 67, oscuro(color("#d8b04a"), 0.7))


# ---------------- el gato hige ----------------

def gato(img, cara):
    gris = color("#7a7c88")
    claro_g = color("#e8e6ea")
    b = oscuro(gris, 0.4)
    cuerpo = Capa()
    cuerpo.poli([(8, T), (14, 60), (26, 54), (46, 54), (58, 60), (64, T)])
    pintar(img, cuerpo, oscuro(gris, 0.92), b)
    pecho = Capa()
    pecho.elipse(36, 66, 10, 9)
    pecho.m &= cuerpo.m
    img[pecho.m] = claro_g
    # la cabeza se dibuja aparte y luego se sube un poco, asi se ve el cuello
    lienzo = img
    img = np.zeros((T, T, 4), np.int64)
    orejas = Capa()
    orejas.poli([(14, 30), (16, 8), (30, 20)])
    orejas.poli([(58, 30), (56, 8), (42, 20)])
    pintar(img, orejas, gris, b)
    dentro = Capa()
    dentro.poli([(18, 24), (18, 13), (26, 20)])
    dentro.poli([(54, 24), (54, 13), (46, 20)])
    img[dentro.m] = color("#e8a0a8")
    cabeza = Capa()
    cabeza.elipse(36, 38, 23, 19)
    pintar(img, cabeza, gris, b)
    for x in [31, 36, 41]:
        col(img, x, 21, 26 if x == 36 else 25, oscuro(gris, 0.72))
    for lado in [-1, 1]:
        for i in range(3):
            fila(img, 36 + lado * 20 - (2 if lado > 0 else 0), 36 + lado * 20 + (0 if lado > 0 else 2), 34 + i * 3, oscuro(gris, 0.75))
    hocico = Capa()
    hocico.elipse(36, 47, 9, 6)
    img[hocico.m] = claro_g
    img[hocico.m & ~mover(hocico.m, -1, -1)] = oscuro(claro_g, 0.88)
    linea = color("#1e1a20")
    amarillo = color("#e8c040")
    verde = color("#b8c840")
    for cx in [27, 45]:
        if cara in ("feliz", "parpadeo"):
            y = 37 if cara == "parpadeo" else 36
            fila(img, cx - 2, cx + 2, y, linea)
            if cara == "feliz":
                punto(img, cx - 3, y + 1, linea)
                punto(img, cx + 3, y + 1, linea)
            continue
        alto = 6 if cara == "sorprendido" else 5
        y0 = 32 if cara == "sorprendido" else 33
        for yy in range(y0 + 1, y0 + alto):
            fila(img, cx - 2, cx + 2, yy, amarillo)
        fila(img, cx - 2, cx + 2, y0 + alto - 1, verde)
        fila(img, cx - 1, cx + 1, y0, linea)
        punto(img, cx - 2, y0 + 1, linea)
        punto(img, cx + 2, y0 + 1, linea)
        fila(img, cx - 1, cx + 1, y0 + alto, linea)
        col(img, cx - 3, y0 + 2, y0 + alto - 2, linea)
        col(img, cx + 3, y0 + 2, y0 + alto - 2, linea)
        ancho = 1 if cara == "sorprendido" else 0
        for yy in range(y0 + 1, y0 + alto):
            fila(img, cx - ancho, cx + ancho, yy, linea)
        punto(img, cx - 1, y0 + 2, color("#ffffff"))
        if cara == "triste":
            fila(img, cx - 2, cx + 2, y0 + 1, gris)
            fila(img, cx - 1, cx + 1, y0 + 1, linea)
    punto(img, 36, 44, color("#d87a8a"))
    punto(img, 35, 44, color("#d87a8a"))
    punto(img, 37, 44, color("#d87a8a"))
    punto(img, 36, 45, linea)
    if cara in ("feliz", "hablando", "sorprendido"):
        fila(img, 34, 38, 47, linea)
        fila(img, 35, 37, 48, color("#c84a5a"))
    elif cara == "triste":
        punto(img, 34, 48, linea)
        fila(img, 35, 37, 47, linea)
        punto(img, 38, 48, linea)
    else:
        punto(img, 34, 47, linea)
        punto(img, 35, 46, linea)
        punto(img, 37, 46, linea)
        punto(img, 38, 47, linea)
    for i in range(7):
        punto(img, 18 + i, 44 + i // 3, color("#f4f4f4"))
        punto(img, 18 + i, 48 - i // 3, color("#f4f4f4"))
        punto(img, 54 - i, 44 + i // 3, color("#f4f4f4"))
        punto(img, 54 - i, 48 - i // 3, color("#f4f4f4"))
    subir = 4
    movida = np.zeros_like(img)
    movida[:-subir] = img[subir:]
    hay = movida[..., 3] > 0
    lienzo[hay] = movida[hay]
    img = lienzo
    cabeza.m = mover(cabeza.m, 0, -subir)
    rojo = color("#c83a3a")
    sombra = Capa()
    sombra.elipse(36, 54, 13, 3)
    sombra.m &= cuerpo.m
    img[sombra.m & ~cabeza.m] = oscuro(gris, 0.72)
    for x in range(25, 48):
        t = (x - 36) / 11.0
        y = int(round(55 + 3 * (1 - t * t)))
        for dy in range(3):
            c = claro(rojo, 0.25) if dy == 0 else (rojo if dy == 1 else oscuro(rojo, 0.7))
            punto(img, x, y + dy, c)
        punto(img, x, y + 3, color("#5a1a1a"))
        punto(img, x, y - 1, color("#5a1a1a"))
    cascabel = Capa()
    fila(img, 35, 37, 61, color("#d8b040"))
    cascabel.elipse(36.5, 64.5, 3.3, 3.3)
    pintar(img, cascabel, color("#e8c040"), color("#6a4a10"))
    fila(img, 35, 37, 65, color("#8a6a20"))
    punto(img, 36, 66, color("#6a4a10"))


# ---------------- los personajes ----------------
# cara: arriba, ancho, y_ancho, barbilla, punta, cuadrada

PERSONAJES = {
    "kenta": {"piel": "#f2c9a0", "pelo": "#2a2224", "ojos": "#3a2a1e", "peinado": "puntas", "ropa": "#3a7ac8", "estilo_ropa": "polera",
              "cara": {"arriba": 16, "ancho": 15, "y_ancho": 40, "barbilla": 55, "punta": 4, "cuadrada": 1.6},
              "edad": "nino", "forma_ojos": "grande", "ojos_y": 36, "cejas": "decididas", "nariz": "chata", "boca": 2,
              "boca_normal": "sonrisa", "hombros": 21, "cuello": 4, "base_cuello": 61, "curita": (43, 45), "diente_roto": True,
              "fondo": {"arriba": "#a8d8f0", "abajo": "#d8eef8", "tipo": "puntos"}},
    "hana": {"piel": "#f2d0b0", "pelo": "#c8c8d0", "ojos": "#5a4a3a", "peinado": "mono", "ropa": "#7a5a8a", "estilo_ropa": "kimono",
             "cara": {"arriba": 16, "ancho": 14, "y_ancho": 42, "barbilla": 55, "punta": 5, "cuadrada": 1.4},
             "mujer": True, "edad": "mayor", "forma_ojos": "cansado", "cejas": "finas", "cejas_color": "#a8a8b0", "nariz": "punto",
             "boca": 2, "boca_normal": "sonrisa", "hombros": 23, "cuello": 4, "obi": "#c8a050", "accesorios": ["palillo"],
             "fondo": {"arriba": "#f8e0c0", "abajo": "#f0c898", "tipo": "puntos"}},
    "tanaka": {"piel": "#e8b990", "pelo": "#2a2420", "ojos": "#2a1e16", "peinado": "corto", "ropa": "#3f8a5a", "estilo_ropa": "uniforme",
               "cara": {"arriba": 14, "ancho": 15, "y_ancho": 41, "barbilla": 57, "punta": 7, "cuadrada": 3.0},
               "edad": "adulto", "forma_ojos": "serio", "cejas": "gruesas", "nariz": "ancha", "boca": 3, "boca_normal": "seria",
               "hombros": 30, "cuello": 6, "barba_sombra": True, "accesorios": ["banda"], "banda": "#2e7a44", "dentro": "#2e6a44",
               "fondo": {"arriba": "#e0f0d8", "abajo": "#c8e4c0", "tipo": "rayas"}},
    "daisuke": {"piel": "#c68a5e", "pelo": "#2a2420", "ojos": "#2a1e16", "peinado": "corto", "ropa": "#3d6fb0", "estilo_ropa": "camisa",
                "cara": {"arriba": 15, "ancho": 15, "y_ancho": 40, "barbilla": 57, "punta": 6, "cuadrada": 2.6},
                "edad": "adulto", "forma_ojos": "suave", "cejas": "gruesas", "nariz": "ancha", "boca": 3, "boca_normal": "sonrisa",
                "hombros": 31, "cuello": 6, "cicatriz": (44, 46), "accesorios": ["gorra"], "dentro": "#f4f0e8",
                "fondo": {"arriba": "#7ac0e8", "abajo": "#4a90c8", "tipo": "agua"}},
    "yuki": {"piel": "#f7dcc4", "pelo": "#6a4024", "ojos": "#6a3a1a", "peinado": "lateral", "ropa": "#e0a830", "estilo_ropa": "kimono",
             "cara": {"arriba": 16, "ancho": 14, "y_ancho": 41, "barbilla": 55, "punta": 4, "cuadrada": 1.5},
             "mujer": True, "edad": "joven", "forma_ojos": "grande", "cejas": "arqueadas", "nariz": "punto", "boca": 2,
             "boca_normal": "sonrisa", "hombros": 23, "cuello": 4, "accesorios": ["flores"], "dentro": "#f8f0e0", "obi": "#c84a5a",
             "fondo": {"arriba": "#f8d8e0", "abajo": "#f0c0d0", "tipo": "puntos"}},
    "mori": {"piel": "#eebc94", "pelo": "#9aa0b0", "ojos": "#3a3a3a", "peinado": "raya", "ropa": "#2a2a3a", "estilo_ropa": "traje",
             "cara": {"arriba": 13, "ancho": 13, "y_ancho": 39, "barbilla": 58, "punta": 5, "cuadrada": 2.0},
             "edad": "mayor", "forma_ojos": "cansado", "cejas": "rectas", "nariz": "larga", "boca": 3, "boca_normal": "seria",
             "hombros": 27, "cuello": 5, "bigote": True, "accesorios": ["lentes"], "corbata": "#a02a2a", "lentes": "#4a3a2a",
             "fondo": {"arriba": "#e0dcec", "abajo": "#c8c4dc", "tipo": ""}},
    "emi": {"piel": "#f5d6bc", "pelo": "#5a3a2a", "ojos": "#5a3a1a", "peinado": "bob", "ropa": "#6aa0c8", "estilo_ropa": "camisa",
            "cara": {"arriba": 15, "ancho": 15, "y_ancho": 39, "barbilla": 56, "punta": 3, "cuadrada": 1.3},
            "mujer": True, "edad": "joven", "forma_ojos": "grande", "cejas": "arqueadas", "nariz": "chata", "boca": 3,
            "boca_normal": "sonrisa", "hombros": 25, "cuello": 4, "accesorios": ["lentes", "lapiz", "aretes"], "lentes": "#b08a3a",
            "lentes_forma": "redondos", "dentro": "#ffffff",
            "fondo": {"arriba": "#2f5a46", "abajo": "#284d3c", "tipo": "pizarra"}},
    "ryou": {"piel": "#e0b08a", "pelo": "#5a3a24", "ojos": "#3a2416", "peinado": "desordenado", "ropa": "#8a5a3a", "estilo_ropa": "chaqueta",
             "cara": {"arriba": 14, "ancho": 14, "y_ancho": 39, "barbilla": 57, "punta": 4, "cuadrada": 1.8},
             "edad": "adulto", "forma_ojos": "afilado", "cejas": "decididas", "nariz": "larga", "boca": 2, "boca_normal": "picara",
             "hombros": 28, "cuello": 5, "barba_sombra": True, "ojeras": True, "dentro": "#2a2a32",
             "fondo": {"arriba": "#f4e4cc", "abajo": "#e8d0b0", "tipo": "noren"}},
    "rei": {"piel": "#f6dcc8", "pelo": "#1e1a24", "ojos": "#7a4ab0", "peinado": "hime", "ropa": "#4a3a6a", "estilo_ropa": "sudadera",
            "cara": {"arriba": 15, "ancho": 14, "y_ancho": 40, "barbilla": 56, "punta": 4, "cuadrada": 1.5},
            "mujer": True, "edad": "joven", "forma_ojos": "grande", "delineado": True, "cejas": "finas", "nariz": "punto", "boca": 2,
            "boca_normal": "sonrisa", "mecha": "#8a5ac8", "hombros": 23, "cuello": 4, "lunar": (45, 47), "accesorios": ["audifonos"],
            "fondo": {"arriba": "#2a2450", "abajo": "#4a3a78", "tipo": "estrellas"}},
    "minori": {"piel": "#f0c8a0", "pelo": "#8a4a2a", "ojos": "#3a8a4a", "peinado": "coletas", "ropa": "#f4f0e8", "estilo_ropa": "overol",
               "cara": {"arriba": 16, "ancho": 15, "y_ancho": 41, "barbilla": 55, "punta": 5, "cuadrada": 1.6},
               "mujer": True, "edad": "joven", "forma_ojos": "grande", "cejas": "decididas", "nariz": "chata", "boca": 3,
               "boca_normal": "sonrisa", "hombros": 24, "cuello": 4, "pecas": True, "accesorios": ["panuelo"],
               "fondo": {"arriba": "#f8f0c0", "abajo": "#d8e8a8", "tipo": "campo"}},
    "shiori": {"piel": "#f8e0cc", "pelo": "#2e2a3a", "ojos": "#4a3a6a", "peinado": "trenzas_largas", "ropa": "#6a5a8a", "estilo_ropa": "camisa",
               "cara": {"arriba": 16, "ancho": 14, "y_ancho": 42, "barbilla": 56, "punta": 5, "cuadrada": 1.7},
               "mujer": True, "edad": "joven", "forma_ojos": "caido", "cejas": "timidas", "nariz": "punto", "boca": 1,
               "boca_normal": "recta", "hombros": 22, "cuello": 4, "lunar": (30, 49), "accesorios": ["lentes", "horquilla"],
               "lentes": "#4a4a5a", "lazo": "#7a5aa8", "dentro": "#f4f0f8",
               "fondo": {"arriba": "#e8e0d0", "abajo": "#d8ccb8", "tipo": "libros"}},
    "ishida": {"piel": "#c89068", "pelo": "#8a8480", "ojos": "#2a1e16", "peinado": "corto", "ropa": "#a05a3a", "estilo_ropa": "camisa",
               "cara": {"arriba": 15, "ancho": 16, "y_ancho": 42, "barbilla": 57, "punta": 7, "cuadrada": 2.4},
               "edad": "mayor", "forma_ojos": "cansado", "cejas": "gruesas", "cejas_color": "#c8c4c0", "nariz": "ancha",
               "boca": 3, "boca_normal": "sonrisa", "hombros": 30, "cuello": 6, "bigote": True, "bigote_color": "#c8c4c0",
               "accesorios": ["toalla"], "dentro": "#5a8a4a",
               "fondo": {"arriba": "#b8e0f0", "abajo": "#d8f0f8", "tipo": "campo"}},
    "ekiin": {"piel": "#ecc4a0", "pelo": "#2a2420", "ojos": "#2a1e16", "peinado": "corto", "ropa": "#24305a", "estilo_ropa": "traje",
              "cara": {"arriba": 14, "ancho": 14, "y_ancho": 40, "barbilla": 57, "punta": 5, "cuadrada": 2.2},
              "edad": "adulto", "forma_ojos": "serio", "cejas": "rectas", "nariz": "larga", "boca": 2, "boca_normal": "recta",
              "hombros": 28, "cuello": 5, "bigote": True, "corbata": "#24305a", "accesorios": ["gorra_tren", "insignia"],
              "fondo": {"arriba": "#dfe6ee", "abajo": "#c4d0dc", "tipo": "anden"}},
}


def vineta(img):
    y, x = np.mgrid[0:T, 0:T]
    d = np.sqrt(((x - 36) / 36.0) ** 2 + ((y - 30) / 40.0) ** 2)
    f = np.clip(1.0 - (d - 0.75) * 0.5, 0.82, 1.0)
    img[..., :3] = (img[..., :3] * f[..., None]).astype(np.int64)


def retrato(id, cara):
    img = np.zeros((T, T, 4), np.int64)
    if id == "hige":
        fondo(img, {"arriba": "#d8f0e0", "abajo": "#b8e0c8", "tipo": "puntos"})
        gato(img, cara)
        return img
    p = PERSONAJES[id]
    fondo(img, p["fondo"])
    vineta(img)
    pelo_atras(img, p)
    cuerpo(img, p)
    cara_m = cabeza(img, p)
    detalles_cara(img, p, cara_m.m)
    rostro(img, p, cara)
    pelo_frente(img, p)
    accesorios(img, p)
    return img


def hoja(id):
    hoja = np.zeros((T, T * len(CARAS), 4), np.uint8)
    for i, cara in enumerate(CARAS):
        hoja[:, i * T:(i + 1) * T] = np.clip(retrato(id, cara), 0, 255).astype(np.uint8)
    return Image.fromarray(hoja, "RGBA")


if __name__ == "__main__":
    os.makedirs(SALIDA, exist_ok=True)
    for id in list(PERSONAJES.keys()) + ["hige"]:
        hoja(id).save(SALIDA + id + ".png")
        print("listo", id)
