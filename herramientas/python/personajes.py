# Genera las capas de los personajes en el mapa (cuadros de 16x32, 5 columnas y 4 filas).
# Filas: 0 abajo, 1 arriba, 2 izquierda, 3 derecha. Columnas: 0 quieto, 1-4 caminar.
# El cuerpo se dibuja con plantillas de letras (una letra = una parte del cuerpo).
# Las capas en gris se pintan con el color de cada personaje en Godot (modulate).
# Uso: python personajes.py  (desde esta carpeta)
import numpy as np
from PIL import Image

SALIDA = "../../assets/sprites/personajes/"
AN, AL = 16, 32

# tonos para capas que se tiñen (gris)
CLARO = (255, 255, 255)
BASE = (218, 218, 222)
MEDIO = (186, 184, 192)
SOMBRA = (150, 146, 158)
OSCURO = (112, 108, 122)
BORDE = (74, 70, 82)
TONOS = [CLARO, BASE, MEDIO, SOMBRA, OSCURO, BORDE]
# tonos de piel
P_CLARO = (255, 250, 246)
P_BASE = (246, 236, 230)
P_MEDIO = (228, 208, 200)
P_SOMBRA = (206, 178, 170)
P_OSCURO = (180, 144, 136)
P_BORDE = (140, 92, 86)
TONOS_PIEL = [P_CLARO, P_BASE, P_MEDIO, P_SOMBRA, P_OSCURO, P_BORDE]


# ---------------- plantillas del cuerpo ----------------
# H cabeza, E oreja, N cuello, T torso, A brazo cercano (hombro), a antebrazo, h mano
# B brazo lejano, b antebrazo lejano, j mano lejana, P cadera, L pierna cercana, F pie cercano
# M pierna lejana, G pie lejano

FRENTE_ARRIBA = [
    "................",
    "................",
    "................",
    "................",
    ".....HHHHHH.....",
    "...HHHHHHHHHH...",
    "..HHHHHHHHHHHH..",
    "..HHHHHHHHHHHH..",
    "..HHHHHHHHHHHH..",
    "..HHHHHHHHHHHH..",
    ".EHHHHHHHHHHHHE.",
    ".EHHHHHHHHHHHHE.",
    "..HHHHHHHHHHHH..",
    "...HHHHHHHHHH...",
    "....HHHHHHHH....",
    ".....HHHHHH.....",
    "....TTNNNNTT....",
    "....TTTTTTTT....",
    "....TTTTTTTT....",
    "....TTTTTTTT....",
    "....TTTTTTTT....",
    "....TTTTTTTT....",
]

# brazos de frente: [fila de inicio, filas] por cuadro (izquierdo A/a/h y derecho B/b/j)
def brazos_frente(col):
    izq = 22
    der = 22
    if col == 1:
        izq, der = 23, 21
    if col == 3:
        izq, der = 21, 23
    g = vacio()
    for y in range(17, izq + 1):
        etiqueta = "A" if y < 20 else ("a" if y < izq else "h")
        g[y][2] = etiqueta
        g[y][3] = etiqueta
    for y in range(17, der + 1):
        etiqueta = "B" if y < 20 else ("b" if y < der else "j")
        g[y][12] = etiqueta
        g[y][13] = etiqueta
    return g


PIERNAS_FRENTE = {
    0: [
        "....PPPPPPPP....",
        "....LLLLMMMM....",
        "....LLLLMMMM....",
        "....LLLLMMMM....",
        "....LLLLMMMM....",
        "....LLLLMMMM....",
        "....LLLLMMMM....",
        "....FFFFGGGG....",
        "...FFFFFGGGGG...",
    ],
    1: [
        "....PPPPPPPP....",
        "....LLLLMMMM....",
        "....LLLLMMMM....",
        "....LLLLMMMM....",
        "....LLLLMMMM....",
        "....LLLLMMMM....",
        "....LLLLGGGG....",
        "....FFFFGGGGG...",
        "...FFFFF........",
    ],
    2: [
        "....PPPPPPPP....",
        "....PPPPPPPP....",
        "....LLLLMMMM....",
        "....LLLLMMMM....",
        "....LLLLMMMM....",
        "....LLLLMMMM....",
        "....LLLLMMMM....",
        "....LLLLMMMM....",
        "....FFFFGGGG....",
        "...FFFFFGGGGG...",
    ],
    3: [
        "....PPPPPPPP....",
        "....LLLLMMMM....",
        "....LLLLMMMM....",
        "....LLLLMMMM....",
        "....LLLLMMMM....",
        "....LLLLMMMM....",
        "....FFFFMMMM....",
        "...FFFFFGGGG....",
        "........GGGGG...",
    ],
}

LADO_ARRIBA = [
    "................",
    "................",
    "................",
    "................",
    ".....HHHHHH.....",
    "....HHHHHHHH....",
    "...HHHHHHHHHH...",
    "...HHHHHHHHHHH..",
    "...HHHHHHHHHHH..",
    "...HHHHHEEHHHH..",
    "...HHHHHEEHHHH..",
    "..HHHHHHEEHHHH..",
    "...HHHHHHHHHHH..",
    "...HHHHHHHHHH...",
    "....HHHHHHHHH...",
    ".....HHHHHHH....",
    ".....TTTTTT.....",
    ".....TTTTTT.....",
    ".....TTTTTT.....",
    ".....TTTTTT.....",
    ".....TTTTTT.....",
    ".....TTTTTT.....",
]

# brazos de lado (filas 16 a 23)
BRAZOS_LADO = {
    0: [
        "................",
        ".......AA.......",
        ".......AA.......",
        ".......AA.......",
        ".......aa.......",
        ".......aa.......",
        ".......aa.......",
        ".......hh.......",
    ],
    1: [
        "................",
        ".......AA.......",
        ".......AAA......",
        "........AA......",
        "....b...aa......",
        "....b....aa.....",
        "...jj....aa.....",
        "..........hh....",
    ],
    2: [
        "................",
        ".......AA.......",
        ".......AA.......",
        "......AA........",
        "......aa........",
        "......aa........",
        ".....aa.........",
        ".....hh.........",
    ],
    3: [
        "................",
        ".......AA.......",
        "......AAA.......",
        "......AA........",
        ".....aa....b....",
        "....aa.....b....",
        "....aa.....jj...",
        "...hh...........",
    ],
    4: [
        "................",
        ".......AA.......",
        ".......AA.......",
        "........AA......",
        "........aa......",
        "........aa......",
        ".........aa.....",
        ".........hh.....",
    ],
}

# piernas de lado (filas 22 a 30)
PIERNAS_LADO = {
    0: [
        "................",
        ".....PPPPPP.....",
        "......LLLL......",
        "......LLLL......",
        "......LLLL......",
        "......LLLL......",
        "......LLLL......",
        "......LLLL......",
        ".....FFFFF......",
        ".....FFFFF......",
    ],
    1: [
        "................",
        ".....PPPPPP.....",
        ".....LLLMMM.....",
        ".....LLLMMM.....",
        ".....LLL.MMM....",
        "....LLL..MMM....",
        "....LLL..MMM....",
        "....LLL...MMM...",
        "...FFFF...GGGG..",
        "...FFFF...GGGG..",
    ],
    2: [
        ".....PPPPPP.....",
        ".....PPPPPP.....",
        "......LLLL......",
        "......LLLL......",
        "......LLLL......",
        "......LLLL......",
        "......LLLL......",
        "......LLLL......",
        ".....FFFFF......",
        ".....FFFFF......",
    ],
    3: [
        "................",
        ".....PPPPPP.....",
        ".....MMMLLL.....",
        ".....MMMLLL.....",
        ".....MMM.LLL....",
        "....MMM..LLL....",
        "....MMM..LLL....",
        "....MMM...LLL...",
        "...GGGG...FFFF..",
        "...GGGG...FFFF..",
    ],
    4: [
        ".....PPPPPP.....",
        ".....PPPPPP.....",
        "......LLLL......",
        "......LLLL......",
        "......LLLL......",
        "......LLLL......",
        "......LLLL......",
        "......LLLL......",
        ".....FFFFF......",
        ".....FFFFF......",
    ],
}

PARTES_ARRIBA = set("HENTAahBbj")


def vacio():
    return [["." for x in range(AN)] for y in range(AL)]


def poner(g, filas, y0):
    for i, fila in enumerate(filas):
        for x, ch in enumerate(fila):
            if ch != ".":
                g[y0 + i][x] = ch


def salto(col):
    return -1 if col in (2, 4) else 0


def plantilla(direccion, col):
    # devuelve una grilla de letras para la direccion (0 frente, 1 espalda, 2 lado) y el cuadro
    g = vacio()
    arriba = vacio()
    if direccion < 2:
        poner(arriba, FRENTE_ARRIBA, 0)
        brazos = brazos_frente(col)
        for y in range(AL):
            for x in range(AN):
                if brazos[y][x] != ".":
                    arriba[y][x] = brazos[y][x]
        piernas = PIERNAS_FRENTE[{0: 0, 1: 1, 2: 2, 3: 3, 4: 2}[col]]
        poner(g, piernas, 22 if col not in (2, 4) else 21)
    else:
        poner(arriba, LADO_ARRIBA, 0)
        brazos = vacio()
        poner(brazos, BRAZOS_LADO[col], 15)
        for y in range(AL):
            for x in range(AN):
                if brazos[y][x] in "bj" and arriba[y][x] == ".":
                    arriba[y][x] = brazos[y][x]
                elif brazos[y][x] in "Aah":
                    arriba[y][x] = brazos[y][x]
        poner(g, PIERNAS_LADO[col], 21)
    dy = salto(col)
    for y in range(AL):
        for x in range(AN):
            ch = arriba[y][x]
            if ch != "." and 0 <= y + dy < AL:
                if g[y + dy][x] == "." or ch in "Aah":
                    g[y + dy][x] = ch
    return g


def mascara(g, letras):
    m = np.zeros((AL, AN), bool)
    for y in range(AL):
        for x in range(AN):
            if g[y][x] in letras:
                m[y, x] = True
    return m


# ---------------- pintar ----------------

class Hoja:
    def __init__(self):
        self.img = np.zeros((AL * 4, AN * 5, 4), np.uint8)

    def px(self, fila, col, x, y, c):
        if 0 <= x < AN and 0 <= y < AL:
            self.img[fila * AL + y, col * AN + x] = list(c) + [255]

    def borrar(self, fila, col, x, y):
        if 0 <= x < AN and 0 <= y < AL:
            self.img[fila * AL + y, col * AN + x] = [0, 0, 0, 0]

    def guardar(self, nombre):
        Image.fromarray(self.img, "RGBA").save(SALIDA + nombre + ".png")


def fuera(m, x, y):
    return not (0 <= x < AN and 0 <= y < AL and m[y, x])


def pintar(h, fila, col, m, tonos, oscuro=False, luz_izq=True, con_sombra=True):
    claro, base, medio, sombra, mas_oscuro, borde = tonos
    if oscuro:
        claro, base, medio, sombra = medio, sombra, mas_oscuro, mas_oscuro
    for y in range(AL):
        for x in range(AN):
            if not m[y, x]:
                continue
            c = base
            if fuera(m, x - 1, y) or fuera(m, x + 1, y) or fuera(m, x, y - 1) or fuera(m, x, y + 1):
                c = borde
            elif con_sombra and ((fuera(m, x + 1, y) or fuera(m, x + 2, y)) if luz_izq else (fuera(m, x - 1, y) or fuera(m, x - 2, y))):
                c = sombra
            elif fuera(m, x, y + 2):
                c = medio
            elif fuera(m, x, y - 2) and (fuera(m, x - 2, y) if luz_izq else fuera(m, x + 2, y)):
                c = claro
            elif fuera(m, x, y - 2):
                c = claro if (x + y) % 3 else base
            h.px(fila, col, x, y, c)


def pintar_sobre(h, fila, col, m, debajo, tonos):
    # pinta una parte (un brazo) encima de otra (el torso) sin una raya negra en medio
    claro, base, medio, sombra, mas_oscuro, borde = tonos
    junto = m | debajo
    for y in range(AL):
        for x in range(AN):
            if not m[y, x]:
                continue
            c = base
            if fuera(junto, x - 1, y) or fuera(junto, x + 1, y) or fuera(junto, x, y + 1) or fuera(junto, x, y - 1):
                c = borde
            elif fuera(m, x + 1, y) or fuera(m, x, y + 1):
                c = medio
            elif fuera(m, x - 1, y):
                c = claro
            h.px(fila, col, x, y, c)


def pintar_union(h, fila, col, partes, tonos, brillos=True):
    # pinta varias partes juntas: un solo borde por fuera y cada parte con su tono
    claro, base, medio, sombra, mas_oscuro, borde = tonos
    nivel = {"claro": claro, "base": base, "medio": medio, "sombra": sombra, "oscuro": mas_oscuro}
    junto = np.zeros((AL, AN), bool)
    for m, n in partes:
        junto |= m
    for y in range(AL):
        for x in range(AN):
            if not junto[y, x]:
                continue
            c = None
            for m, n in partes:
                if m[y, x]:
                    c = nivel[n]
            if fuera(junto, x - 1, y) or fuera(junto, x + 1, y) or fuera(junto, x, y - 1) or fuera(junto, x, y + 1):
                c = borde
            elif brillos and c == base and fuera(junto, x, y - 2):
                c = claro
            elif brillos and c == base and fuera(junto, x, y + 2):
                c = medio
            h.px(fila, col, x, y, c)


def espejo(h):
    for col in range(5):
        bloque = h.img[2 * AL:3 * AL, col * AN:(col + 1) * AN]
        h.img[3 * AL:4 * AL, col * AN:(col + 1) * AN] = bloque[:, ::-1]


def cada_cuadro(funcion):
    h = Hoja()
    for fila in range(3):
        for col in range(5):
            funcion(h, fila, col, plantilla(fila, col))
    espejo(h)
    return h


# ---------------- capas ----------------

def capa_piel():
    def dibujar(h, fila, col, g):
        lejos = mascara(g, "bjM")
        cuerpo = mascara(g, "HENTPL")
        if fila == 2:
            pintar_union(h, fila, col, [(lejos & ~cuerpo, "sombra"), (cuerpo, "base"), (mascara(g, "Aah"), "base")], TONOS_PIEL)
        else:
            pintar(h, fila, col, lejos, TONOS_PIEL, oscuro=True)
            pintar(h, fila, col, cuerpo, TONOS_PIEL)
        if fila < 2:
            for letras in ["Aah", "Bbj"]:
                pintar(h, fila, col, mascara(g, letras), TONOS_PIEL)
            orejas = mascara(g, "E")
            for y in range(AL):
                for x in range(AN):
                    if orejas[y, x]:
                        h.px(fila, col, x, y, P_SOMBRA if (y % 2) else P_MEDIO)
            dy = salto(col)
            # cuello unido a la cabeza, con una sombrita suave
            for x in range(6, 10):
                h.px(fila, col, x, 16 + dy, P_MEDIO if x in (6, 9) else P_SOMBRA)
        else:
            dy = salto(col)
            oreja = {(8, 9): P_MEDIO, (9, 9): P_SOMBRA, (8, 10): P_SOMBRA, (9, 10): P_OSCURO, (8, 11): P_MEDIO, (9, 11): P_SOMBRA}
            for (x, y), c in oreja.items():
                h.px(fila, col, x, y + dy, c)
            h.px(fila, col, 3, 12 + dy, P_MEDIO)
            for x in range(7, 10):
                h.px(fila, col, x, 16 + dy, P_SOMBRA)
    return cada_cuadro(dibujar)


def capa_base():
    # ojos, boca, rubor y zapatos (no se tiñe)
    ojo = (34, 26, 40)
    iris = (70, 52, 66)
    brillo = (255, 255, 255)
    blanco = (250, 246, 240)
    rubor = (236, 140, 140)
    boca = (168, 70, 70)
    zap = [(126, 88, 66), (96, 66, 50), (70, 46, 36), (44, 30, 26)]

    def dibujar(h, fila, col, g):
        dy = salto(col)
        if fila == 0:
            for x, lado in [(5, -1), (10, 1)]:
                h.px(fila, col, x, 10 + dy, ojo)
                h.px(fila, col, x, 11 + dy, iris)
                h.px(fila, col, x + (1 if lado < 0 else -1), 10 + dy, brillo) if False else None
                h.px(fila, col, x + lado, 10 + dy, blanco)
                h.px(fila, col, x + lado, 11 + dy, blanco)
                h.px(fila, col, x, 9 + dy, ojo)
            h.px(fila, col, 4, 12 + dy, rubor)
            h.px(fila, col, 11, 12 + dy, rubor)
            h.px(fila, col, 7, 13 + dy, boca)
            h.px(fila, col, 8, 13 + dy, boca)
        if fila == 2:
            h.px(fila, col, 4, 9 + dy, ojo)
            h.px(fila, col, 5, 9 + dy, ojo)
            h.px(fila, col, 4, 10 + dy, ojo)
            h.px(fila, col, 4, 11 + dy, iris)
            h.px(fila, col, 5, 10 + dy, blanco)
            h.px(fila, col, 5, 11 + dy, blanco)
            h.px(fila, col, 6, 12 + dy, rubor)
            h.px(fila, col, 3, 13 + dy, boca)
        # zapatos con brillo y suela
        for letras, oscuro in [("G", True), ("F", False)]:
            m = mascara(g, letras)
            for y in range(AL):
                for x in range(AN):
                    if not m[y, x]:
                        continue
                    c = zap[1]
                    if fuera(m, x, y + 1):
                        c = zap[3]
                    elif fuera(m, x, y - 1) and not fuera(m, x - 1, y) and fila != 1:
                        c = zap[0]
                    elif fuera(m, x - 1, y) or fuera(m, x + 1, y):
                        c = zap[2]
                    if oscuro:
                        c = tuple(int(v * 0.8) for v in c)
                    h.px(fila, col, x, y, c)
    return cada_cuadro(dibujar)


def pintar_piernas(h, fila, col, g, arriba="P"):
    cerca = mascara(g, arriba + "L")
    lejos = mascara(g, "M") & ~cerca
    pintar_union(h, fila, col, [(lejos, "medio" if fila == 2 else "base"), (cerca, "base")], TONOS, brillos=False)
    if fila < 2:
        # costura entre las piernas y rodillas
        for y in range(23, 29):
            if g[y][7] in "LM" and g[y][8] in "LM":
                h.px(fila, col, 8, y, SOMBRA)
        for x in [5, 10]:
            if g[26][x] in "LM":
                h.px(fila, col, x, 26, MEDIO)
    else:
        # borde entre la pierna cercana y la lejana cuando se tocan
        for y in range(23, 29):
            for x in range(AN - 1):
                if cerca[y, x] and lejos[y, x + 1]:
                    h.px(fila, col, x + 1, y, BORDE)
                if cerca[y, x] and x > 0 and lejos[y, x - 1]:
                    h.px(fila, col, x - 1, y, BORDE)
    # cinturon: la primera fila de la cadera
    for x in range(1, AN - 1):
        for y in range(1, AL):
            if g[y][x] == "P" and g[y - 1][x] != "P" and g[y][x - 1] == "P" and g[y][x + 1] == "P":
                h.px(fila, col, x, y, OSCURO if fila != 1 else SOMBRA)


def capa_pantalon():
    def dibujar(h, fila, col, g):
        pintar_piernas(h, fila, col, g)
    return cada_cuadro(dibujar)


def piernas_con_falda(g, filas_falda, vuelo):
    # une las piernas en una falda o bata
    m = mascara(g, "PLMFG")
    falda = np.zeros((AL, AN), bool)
    for y in filas_falda:
        xs = [x for x in range(AN) if m[y, x] or g[y][x] in "PLM"]
        if not xs:
            continue
        x0, x1 = min(xs), max(xs)
        extra = vuelo(y)
        for x in range(max(0, x0 - extra), min(AN, x1 + extra + 1)):
            falda[y, x] = True
    return falda


def capa_ropa(estilo):
    def dibujar(h, fila, col, g):
        dy = salto(col)
        lado = fila == 2
        largas = estilo in (1, 2, 5)
        torso = mascara(g, "T")
        if estilo == 1:
            torso |= mascara(g, "P")
        brazo_cerca = mascara(g, "A" if not largas else "Aa")
        brazo_otro = mascara(g, "B" if not largas else "Bb")
        if lado:
            brazo_otro = mascara(g, "" if not largas else "b")
        # el brazo cercano en manga corta deja ver la piel del antebrazo
        if not largas:
            torso &= ~mascara(g, "ah")
        if estilo == 4:
            # overol: peto y tirantes; las piernas tambien
            peto = np.zeros((AL, AN), bool)
            for y in range(18 + dy, 22 + dy):
                for x in range(AN):
                    if g[y][x] == "T" and (5 <= x <= 10 if not lado else 6 <= x <= 10):
                        peto[y, x] = True
            for y in range(16 + dy, 18 + dy):
                for x in ([5, 10] if not lado else [8]):
                    peto[y, x] = True
            pintar_piernas(h, fila, col, g)
            pintar(h, fila, col, peto, TONOS)
            if fila == 0:
                h.px(fila, col, 6, 19 + dy, CLARO)
                h.px(fila, col, 9, 19 + dy, CLARO)
                for x in range(6, 10):
                    h.px(fila, col, x, 21 + dy, SOMBRA)
            return
        if estilo in (2, 3):
            if estilo == 2:
                falda = piernas_con_falda(g, range(21, 30), lambda y: 0)
            else:
                falda = piernas_con_falda(g, range(21, 26), lambda y: 0 if y < 23 else 1)
            pintar(h, fila, col, falda, TONOS)
        if lado:
            pintar_union(h, fila, col, [(brazo_otro, "oscuro"), (torso, "base"), (brazo_cerca, "medio")], TONOS)
            # borde suave del brazo sobre el torso
            for y in range(AL):
                for x in range(AN):
                    if brazo_cerca[y, x] and x + 1 < AN and torso[y, x + 1] and not brazo_cerca[y, x + 1]:
                        h.px(fila, col, x, y, SOMBRA)
        else:
            pintar(h, fila, col, brazo_otro, TONOS, oscuro=True)
            pintar(h, fila, col, torso, TONOS)
            pintar(h, fila, col, brazo_cerca, TONOS)
        if fila < 2:
            pintar(h, fila, col, mascara(g, "B" if not largas else "Bb"), TONOS)
        # detalles
        if fila == 0:
            if estilo == 0:
                for x in range(6, 10):
                    h.px(fila, col, x, 16 + dy, SOMBRA)
                h.px(fila, col, 6, 17 + dy, MEDIO)
                h.px(fila, col, 9, 17 + dy, MEDIO)
                for y in range(18 + dy, 21 + dy):
                    h.px(fila, col, 10, y, MEDIO)
            if estilo == 1:
                for x in range(5, 11):
                    h.px(fila, col, x, 20 + dy, SOMBRA)
                h.px(fila, col, 6, 17 + dy, CLARO)
                h.px(fila, col, 9, 17 + dy, CLARO)
                h.px(fila, col, 6, 18 + dy, CLARO)
                h.px(fila, col, 9, 18 + dy, CLARO)
            if estilo == 2:
                for i in range(4):
                    h.px(fila, col, 6 + i, 16 + i + dy, CLARO)
                    h.px(fila, col, 9, 16 + i + dy, BORDE) if i < 3 else None
                for x in range(4, 12):
                    h.px(fila, col, x, 19 + dy, BORDE)
                    h.px(fila, col, x, 20 + dy, OSCURO)
            if estilo == 3:
                h.px(fila, col, 7, 16 + dy, CLARO)
                h.px(fila, col, 8, 16 + dy, CLARO)
                for x in range(5, 11):
                    h.px(fila, col, x, 21 + dy, SOMBRA)
            if estilo == 5:
                for i in range(4):
                    h.px(fila, col, 7, 16 + i + dy, BORDE if i < 3 else OSCURO)
                    h.px(fila, col, 8, 16 + i + dy, BORDE if i < 3 else OSCURO)
                h.px(fila, col, 6, 20 + dy, OSCURO)
                h.px(fila, col, 6, 21 + dy, CLARO)
        if fila == 1:
            if estilo == 1:
                for x in range(5, 11):
                    h.px(fila, col, x, 16 + dy, SOMBRA)
                    h.px(fila, col, x, 17 + dy, MEDIO)
            if estilo == 2:
                for x in range(4, 12):
                    h.px(fila, col, x, 19 + dy, BORDE)
                for x in range(6, 10):
                    h.px(fila, col, x, 20 + dy, OSCURO)
                    h.px(fila, col, x, 21 + dy, OSCURO)
            if estilo in (0, 3, 5):
                for y in range(17 + dy, 21 + dy):
                    h.px(fila, col, 8, y, MEDIO)
        if lado:
            if estilo == 2:
                for x in range(5, 11):
                    h.px(fila, col, x, 19 + dy, BORDE)
                    h.px(fila, col, x, 20 + dy, OSCURO)
            if estilo == 1:
                h.px(fila, col, 9, 16 + dy, SOMBRA)
                h.px(fila, col, 10, 16 + dy, SOMBRA)
                h.px(fila, col, 10, 17 + dy, SOMBRA)
            if estilo == 5:
                h.px(fila, col, 5, 17 + dy, CLARO)
                h.px(fila, col, 5, 18 + dy, OSCURO)
    return cada_cuadro(dibujar)


def capa_camisa(estilo):
    blanco = [(255, 255, 255), (242, 240, 244), (224, 222, 230), (200, 198, 210), (170, 166, 182), (120, 116, 132)]

    def dibujar(h, fila, col, g):
        dy = salto(col)
        largas = estilo == 5
        torso = mascara(g, "T")
        if not largas:
            torso &= ~mascara(g, "ah")
        pintar(h, fila, col, mascara(g, "b" if fila == 2 and largas else ("Bb" if largas else "B")), blanco, oscuro=fila == 2)
        pintar(h, fila, col, torso, blanco)
        if fila == 2:
            pintar_sobre(h, fila, col, mascara(g, "Aa" if largas else "A"), torso, blanco)
        else:
            pintar(h, fila, col, mascara(g, "Aa" if largas else "A"), blanco)
        if estilo == 5 and fila == 0:
            for y in range(16, 21):
                h.px(fila, col, 7, y + dy, (176, 44, 44))
                h.px(fila, col, 8, y + dy, (140, 30, 30))
        if estilo == 5 and fila == 2:
            for y in range(16, 20):
                h.px(fila, col, 5, y + dy, (176, 44, 44))
    return cada_cuadro(dibujar)


# ---------------- pelo ----------------
# '#' pelo. Plantillas de frente y de lado (filas 0 a 22). La espalda se arma con la de frente.

PELO_FRENTE = {
    0: [
        "................",
        "................",
        ".....######.....",
        "...##########...",
        "..############..",
        ".##############.",
        ".##############.",
        ".##############.",
        ".###.######.###.",
        ".##..#.##.#..##.",
        ".#............#.",
        ".#............#.",
    ],
    1: [
        "................",
        "................",
        ".....######.....",
        "...##########...",
        "..############..",
        ".##############.",
        ".##############.",
        ".##############.",
        ".##############.",
        ".###.#.##.#.###.",
        ".##..........##.",
        ".##..........##.",
        ".##..........##.",
        ".##..........##.",
        ".##..........##.",
        ".###........###.",
        ".###........###.",
        "..##........##..",
        "..##........##..",
        "..#..........#..",
    ],
    2: [
        "......####......",
        ".....######.....",
        "......####......",
        "...##########...",
        "..############..",
        ".##############.",
        ".##############.",
        ".######..######.",
        ".####......####.",
        ".##..........##.",
        ".#............#.",
    ],
    3: [
        "...#....#...#...",
        "..##...###.##...",
        "..###.#########.",
        "...###########..",
        ".#############..",
        "##############..",
        ".###############",
        ".##############.",
        ".##############.",
        ".#.##.###.##.##.",
        ".#..#..#...#..#.",
        ".#............#.",
    ],
    4: [
        "................",
        "................",
        "................",
        "....########....",
        "..############..",
        "..############..",
        "..############..",
        "..##........##..",
        "..#..........#..",
    ],
    5: [
        "................",
        "................",
        ".....######.....",
        "...##########...",
        "..############..",
        ".##############.",
        ".##############.",
        ".###############",
        ".####.####.#####",
        ".##..#..#..#.###",
        ".#............##",
        ".#............##",
        "..............##",
        "..............##",
        "..............##",
        "...............#",
    ],
    6: [
        "................",
        "................",
        ".....######.....",
        "...##########...",
        "..############..",
        ".##############.",
        ".##############.",
        ".##############.",
        ".##############.",
        ".##############.",
        ".##..........##.",
        ".##..........##.",
        ".##..........##.",
        ".##..........##.",
        ".##..........##.",
        ".##..........##.",
        ".##..........##.",
        ".###........###.",
    ],
    7: [
        "................",
        "................",
        ".....######.....",
        "...##########...",
        "..############..",
        ".##############.",
        "################",
        "################",
        "################",
        "###.#.####.#.###",
        "###..........###",
        ".##..........##.",
        "###..........###",
        "###..........###",
        ".##..........##.",
        "###..........###",
        "###..........###",
        ".##..........##.",
        "###..........###",
        ".#............#.",
    ],
}

PELO_LADO = {
    0: [
        "................",
        "................",
        ".....#####......",
        "...#########....",
        "..###########...",
        "..############..",
        "..############..",
        "..#############.",
        "..##.##.#######.",
        "..#.......#####.",
        "..........####..",
        "..........####..",
        "..........###...",
        "...........#....",
    ],
    1: [
        "................",
        "................",
        ".....#####......",
        "...#########....",
        "..###########...",
        "..############..",
        "..############..",
        "..#############.",
        "..###.##.######.",
        "..##......#####.",
        "..#.......#####.",
        "..........#####.",
        "..........#####.",
        ".........######.",
        ".........######.",
        ".........#####..",
        ".........#####..",
        ".........#####..",
        "..........####..",
        "..........###...",
        "...........#....",
    ],
    2: [
        "..........###...",
        ".........#####..",
        ".....#########..",
        "...##########...",
        "..###########...",
        "..############..",
        "..############..",
        "...###########..",
        "......########..",
        "..........####..",
        "..........###...",
        "..........##....",
    ],
    3: [
        ".......#....#...",
        "......##...##...",
        ".....####.####..",
        "...###########.#",
        "..#############.",
        ".##############.",
        "..############..",
        ".###.#########..",
        "..#.#...######..",
        "..........#####.",
        ".........#####..",
        "..........###...",
    ],
    4: [
        "................",
        "................",
        "................",
        ".....######.....",
        "...#########....",
        "...##########...",
        "....#########...",
        ".......######...",
        "........#####...",
        "..........###...",
        "..........##....",
    ],
    5: [
        "................",
        "................",
        ".....#####......",
        "...#########....",
        "..###########...",
        "..############..",
        "..#############.",
        "..##############",
        "..##.##.########",
        "..#.......######",
        "..........####.#",
        "..........####.#",
        "..........###.##",
        "..............##",
        "..............##",
        "..............##",
        "..............#.",
    ],
    6: [
        "................",
        "................",
        ".....#####......",
        "...#########....",
        "..###########...",
        "..############..",
        "..############..",
        "..#############.",
        "..#############.",
        "..####....#####.",
        "..........#####.",
        "..........#####.",
        ".........######.",
        ".........######.",
        ".........######.",
        ".........######.",
        ".........######.",
        ".........######.",
        ".........######.",
        ".........######.",
        ".........#####..",
    ],
    7: [
        "................",
        "................",
        ".....#####......",
        "...#########....",
        "..###########...",
        "..############..",
        "..#############.",
        "..##############",
        "..###.##.#######",
        "..##......######",
        "..#.......######",
        "..........#####.",
        ".........#######",
        ".........######.",
        "........#######.",
        ".........######.",
        ".........#######",
        ".........######.",
        "..........#####.",
        "..........####..",
    ],
}

# largo de la espalda para cada peinado (fila donde termina)
ESPALDA = {0: 14, 1: 20, 2: 13, 3: 13, 4: 12, 5: 14, 6: 21, 7: 20}


def mascara_pelo(estilo, direccion, col):
    m = np.zeros((AL, AN), bool)
    dy = salto(col)
    if direccion == 2:
        filas = PELO_LADO[estilo]
    else:
        filas = PELO_FRENTE[estilo]
    for y, fila in enumerate(filas):
        for x, ch in enumerate(fila):
            if ch == "#" and 0 <= y + dy < AL:
                m[y + dy, x] = True
    if direccion == 1:
        # de espaldas el pelo tapa toda la cabeza
        cabeza = mascara(plantilla(1, col), "HE")
        for y in range(AL):
            for x in range(AN):
                if cabeza[y, x] and y - dy <= ESPALDA[estilo]:
                    m[y, x] = True
        fin = ESPALDA[estilo]
        if estilo in (1, 6, 7):
            for y in range(12, fin + 1):
                for x in range(1, 15):
                    if estilo != 7 or (x > 1 + (y % 2) and x < 14 - (y % 2)) or x in range(2, 14):
                        if 2 <= x <= 13 or estilo == 7:
                            m[y + dy, x] = True
        if estilo == 5:
            for y in range(13, 21):
                for x in range(7, 10 if y < 18 else 9):
                    m[y + dy, x] = True
            # quitar la cola lateral de la plantilla de frente
            for y in range(AL):
                for x in (14, 15):
                    if y - dy >= 9:
                        m[y, x] = False
        if estilo == 2:
            for y in range(0, 4):
                for x in range(5, 11):
                    if (x - 7.5) ** 2 / 9 + (y - 1.5) ** 2 / 4 <= 1:
                        m[y + dy, x] = True
    return m


def pelo(estilo):
    def dibujar(h, fila, col, g):
        m = mascara_pelo(estilo, fila, col)
        dy = salto(col)
        pintar(h, fila, col, m, TONOS, luz_izq=fila != 2)
        # mechones: lineas de sombra que bajan
        for y in range(AL):
            for x in range(AN):
                if not m[y, x] or fuera(m, x - 1, y) or fuera(m, x + 1, y) or fuera(m, x, y + 1) or fuera(m, x, y - 1):
                    continue
                arriba = y - dy
                if fila == 0 and 6 <= arriba <= 9 and x % 3 == 1:
                    h.px(fila, col, x, y, SOMBRA)
                if fila == 1 and arriba >= 7 and (x % 3 == 0):
                    h.px(fila, col, x, y, SOMBRA)
                if fila == 2 and arriba >= 6 and x >= 9 and (x + arriba) % 3 == 0:
                    h.px(fila, col, x, y, SOMBRA)
                if fila == 2 and arriba == 5 and 4 <= x <= 9:
                    h.px(fila, col, x, y, MEDIO)
        # brillo en forma de arco
        brillo = [(5, 3), (6, 3), (7, 3), (8, 3), (4, 4), (9, 4)] if fila != 2 else [(5, 3), (6, 3), (7, 3), (4, 4), (8, 4)]
        for x, y in brillo:
            if 0 <= y + dy < AL and m[y + dy, x] and not fuera(m, x, y + dy - 1):
                h.px(fila, col, x, y + dy, CLARO)
    return cada_cuadro(dibujar)


# ---------------- accesorios ----------------

def accesorio(n):
    def dibujar(h, fila, col, g):
        dy = salto(col)
        frente, atras, lado = fila == 0, fila == 1, fila == 2

        def p(x, y, c):
            h.px(fila, col, x, y + dy, c)

        if n == 1:
            marco = (46, 42, 56)
            vidrio = (196, 226, 248)
            if frente:
                for x in [3, 4, 5, 6, 9, 10, 11, 12]:
                    p(x, 9, marco)
                for x in [3, 6, 9, 12]:
                    p(x, 10, marco)
                p(4, 10, vidrio)
                p(11, 10, vidrio)
                p(7, 9, marco)
                p(8, 9, marco)
            if lado:
                for x in range(2, 9):
                    p(x, 9, marco)
                p(2, 10, marco)
                p(5, 10, marco)
                p(3, 10, vidrio)
        if n in (2, 9):
            c = (200, 58, 50) if n == 2 else (36, 48, 90)
            c2 = (150, 40, 36) if n == 2 else (20, 26, 50)
            c3 = (230, 96, 86) if n == 2 else (60, 74, 124)
            gorra = {1: (5, 10), 2: (3, 12), 3: (2, 13), 4: (2, 13), 5: (1, 14)}
            for y, (x0, x1) in gorra.items():
                for x in range(x0, x1 + 1):
                    p(x, y, c3 if (y < 3 and x < 9) else (c if y < 5 else c2))
            if n == 9:
                for x in range(2, 14):
                    p(x, 4, (216, 176, 74))
                p(7, 2, (240, 210, 110))
                p(8, 2, (240, 210, 110))
            if frente:
                for x in range(2, 14):
                    p(x, 6, c2)
                if n == 2:
                    p(7, 3, (245, 245, 245))
                    p(8, 3, (245, 245, 245))
            if lado:
                for x in range(0, 6):
                    p(x, 6, c2)
                p(0, 5, c2)
        if n == 3:
            c = (200, 60, 60)
            c2 = (150, 40, 40)
            xs = range(4, 12) if not lado else range(5, 11)
            for x in xs:
                p(x, 16, c)
                p(x, 17, c2 if x % 2 else c)
            if frente:
                p(10, 18, c)
                p(10, 19, c2)
                p(10, 20, c)
            if lado:
                p(10, 18, c)
                p(11, 19, c2)
                p(11, 20, c)
        if n == 4:
            x, y = (11, 4) if not lado else (8, 3)
            if not atras:
                for dx, dyy in [(0, -1), (-1, 0), (1, 0), (0, 1)]:
                    p(x + dx, y + dyy, (240, 110, 140))
                p(x, y, (250, 220, 100))
        if n == 5:
            c = (210, 60, 60)
            c2 = (160, 40, 40)
            for y, (x0, x1) in {1: (5, 10), 2: (3, 12), 3: (2, 13), 4: (2, 13), 5: (2, 13)}.items():
                for x in range(x0, x1 + 1):
                    p(x, y, (250, 250, 250) if (x + y * 2) % 4 == 0 else (c if y < 5 else c2))
            if atras or lado:
                xk = 7 if atras else 12
                p(xk, 6, c)
                p(xk + 1, 6, c)
                p(xk, 7, c2)
                p(xk + 1, 8, c2)
        if n == 6:
            c = (60, 46, 80)
            c2 = (90, 70, 120)
            for x in range(3, 13):
                p(x, 1, c if not lado else c)
                p(x, 2, c2) if False else None
            if not lado:
                for y in range(8, 13):
                    p(0, y, c)
                    p(1, y, c2)
                    p(14, y, c2)
                    p(15, y, c)
                p(1, 10, (190, 120, 230))
                p(14, 10, (190, 120, 230))
            else:
                for y in range(2, 9):
                    p(8, y, c)
                for y in range(8, 13):
                    p(8, y, c)
                    p(9, y, c2)
                p(9, 10, (190, 120, 230))
        if n in (7, 8):
            c = (46, 122, 68) if n == 7 else (244, 242, 236)
            c2 = (30, 90, 48) if n == 7 else (200, 198, 190)
            xs = range(1, 15) if not lado else range(2, 14)
            for x in xs:
                p(x, 6, c)
                p(x, 7, c2)
            if n == 8:
                for x in range(2, 14, 3):
                    p(x, 6, c2)
            if atras:
                p(7, 8, c)
                p(8, 8, c)
                p(6, 9, c2)
                p(9, 9, c2)
            if lado:
                p(13, 7, c)
                p(14, 8, c)
                p(14, 9, c2)
    return cada_cuadro(dibujar)


if __name__ == "__main__":
    capa_piel().guardar("jugador_piel")
    capa_base().guardar("jugador_base")
    capa_pantalon().guardar("jugador_pantalon")
    for e in range(6):
        capa_ropa(e).guardar("jugador_ropa_" + str(e))
    capa_camisa(4).guardar("jugador_camisa_4")
    capa_camisa(5).guardar("jugador_camisa_5")
    for e in range(8):
        pelo(e).guardar("jugador_pelo_" + str(e))
    for n in range(1, 10):
        accesorio(n).guardar("jugador_accesorio_" + str(n))
    print("listo")
