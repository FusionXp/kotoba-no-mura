# Arma el sprite de Kenta (16x24 por cuadro) con las capas nuevas, mas bajito porque es niño.
import numpy as np
from PIL import Image

CARPETA = "../../assets/sprites/personajes/"
CAPAS = [("jugador_piel", "#f2c9a0"), ("jugador_base", "#ffffff"), ("jugador_pantalon", "#c8902a"),
         ("jugador_ropa_0", "#3a7ac8"), ("jugador_pelo_3", "#2a2224")]
FILAS = list(range(1, 16)) + [16, 18, 20, 22, 23, 25, 27, 29, 30]


def teñir(nombre, color):
    a = np.array(Image.open(CARPETA + nombre + ".png").convert("RGBA")).astype(float)
    c = [int(color[i:i + 2], 16) for i in (1, 3, 5)]
    a[..., :3] *= np.array(c) / 255.0
    return Image.fromarray(a.astype(np.uint8))


junto = Image.new("RGBA", (80, 128))
for nombre, color in CAPAS:
    junto.alpha_composite(teñir(nombre, color))
a = np.array(junto)
salida = np.zeros((96, 80, 4), np.uint8)
for fila in range(4):
    for i, y in enumerate(FILAS):
        salida[fila * 24 + i] = a[fila * 32 + y]
Image.fromarray(salida, "RGBA").save(CARPETA + "kenta.png")
print("listo")
