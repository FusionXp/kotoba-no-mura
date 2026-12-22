# Dibuja el gato de la calle y el zorro de la montaña (3 cuadros de 22x22: caminar, caminar, sentado).
# Miran a la derecha; Godot los voltea cuando caminan a la izquierda.
# Uso: python animales.py  (desde esta carpeta)
import numpy as np
from PIL import Image, ImageDraw

OBJETOS = "../../assets/sprites/objetos/"
T = 22


def c(h):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255)


def contorno(im, color):
    a = np.array(im)
    al = a[..., 3] > 0
    borde = np.zeros_like(al)
    borde[1:, :] |= al[:-1, :]
    borde[:-1, :] |= al[1:, :]
    borde[:, 1:] |= al[:, :-1]
    borde[:, :-1] |= al[:, 1:]
    borde &= ~al
    a[borde] = color
    return Image.fromarray(a)


def sombrear(im, sombra):
    # oscurece la fila de abajo de cada parte clara
    a = np.array(im)
    alto, ancho = a.shape[:2]
    nueva = a.copy()
    for y in range(alto - 1):
        for x in range(ancho):
            if a[y, x, 3] > 0 and a[y + 1, x, 3] == 0:
                p = a[y, x, :3].astype(float)
                nueva[y, x, :3] = (p * sombra).astype(np.uint8)
    return Image.fromarray(nueva)


def recortar_a(im, forma):
    a = np.array(im)
    m = np.array(forma)[..., 3] == 0
    a[m] = 0
    return Image.fromarray(a)


def gato_caminando(paso, colores):
    blanco, naranja, negro, ojo, rosa, borde = colores
    im = Image.new("RGBA", (T, T))
    d = ImageDraw.Draw(im)
    # cola levantada
    d.line([(5, 13), (3, 10), (2, 7), (3, 4)], fill=naranja, width=2)
    # patas lejanas (mas oscuras)
    lejos = tuple(int(v * 0.8) for v in blanco[:3]) + (255,)
    for x in ([7, 15] if paso == 0 else [5, 13]):
        d.rectangle([x, 15, x + 1, 19], fill=lejos)
    # cuerpo
    cuerpo = Image.new("RGBA", (T, T))
    dc = ImageDraw.Draw(cuerpo)
    dc.ellipse([4, 9, 16, 16], fill=blanco)
    manchas = Image.new("RGBA", (T, T))
    dm = ImageDraw.Draw(manchas)
    dm.ellipse([3, 8, 10, 14], fill=naranja)
    dm.ellipse([10, 8, 14, 12], fill=negro)
    cuerpo.alpha_composite(recortar_a(manchas, cuerpo))
    im.alpha_composite(cuerpo)
    # patas cercanas
    for x in ([5, 13] if paso == 0 else [7, 15]):
        d.rectangle([x, 15, x + 1, 19], fill=blanco)
    # cabeza
    cabeza = Image.new("RGBA", (T, T))
    dh = ImageDraw.Draw(cabeza)
    dh.polygon([(13, 7), (14, 2), (16, 5)], fill=negro)
    dh.polygon([(17, 5), (19, 2), (20, 7)], fill=blanco)
    dh.ellipse([13, 4, 20, 11], fill=blanco)
    parche = Image.new("RGBA", (T, T))
    dp = ImageDraw.Draw(parche)
    dp.ellipse([12, 3, 16, 8], fill=negro)
    cabeza.alpha_composite(recortar_a(parche, cabeza))
    im.alpha_composite(cabeza)
    d.point([(19, 4)], fill=rosa)
    d.point([(18, 7)], fill=ojo)
    d.point([(15, 7)], fill=ojo)
    d.point([(20, 9)], fill=rosa)
    im = sombrear(im, 0.82)
    return contorno(im, borde)


def gato_sentado(colores):
    blanco, naranja, negro, ojo, rosa, borde = colores
    im = Image.new("RGBA", (T, T))
    d = ImageDraw.Draw(im)
    d.line([(8, 20), (4, 20), (2, 18), (3, 15)], fill=naranja, width=2)
    cuerpo = Image.new("RGBA", (T, T))
    dc = ImageDraw.Draw(cuerpo)
    dc.ellipse([6, 9, 16, 20], fill=blanco)
    manchas = Image.new("RGBA", (T, T))
    dm = ImageDraw.Draw(manchas)
    dm.ellipse([5, 11, 11, 18], fill=naranja)
    cuerpo.alpha_composite(recortar_a(manchas, cuerpo))
    im.alpha_composite(cuerpo)
    d.rectangle([11, 17, 12, 20], fill=blanco)
    d.rectangle([14, 17, 15, 20], fill=blanco)
    cabeza = Image.new("RGBA", (T, T))
    dh = ImageDraw.Draw(cabeza)
    dh.polygon([(9, 6), (9, 1), (13, 4)], fill=negro)
    dh.polygon([(15, 4), (18, 1), (18, 6)], fill=blanco)
    dh.ellipse([8, 3, 18, 11], fill=blanco)
    parche = Image.new("RGBA", (T, T))
    dp = ImageDraw.Draw(parche)
    dp.ellipse([7, 2, 12, 7], fill=negro)
    cabeza.alpha_composite(recortar_a(parche, cabeza))
    im.alpha_composite(cabeza)
    d.point([(17, 3)], fill=rosa)
    d.point([(11, 7), (15, 7)], fill=ojo)
    d.point([(13, 9)], fill=rosa)
    im = sombrear(im, 0.82)
    return contorno(im, borde)


def hoja(colores, sentado_extra=None):
    h = Image.new("RGBA", (T * 3, T))
    h.alpha_composite(gato_caminando(0, colores), (0, 0))
    h.alpha_composite(gato_caminando(1, colores), (T, 0))
    h.alpha_composite(gato_sentado(colores), (T * 2, 0))
    return h


def perro_caminando(paso):
    naranja, crema, oscuro, negro, borde = c("#d8843a"), c("#f6e6c8"), c("#b0642a"), c("#2a2020"), c("#3a2214")
    im = Image.new("RGBA", (T, T))
    d = ImageDraw.Draw(im)
    # cola enroscada arriba de la espalda
    d.ellipse([2, 6, 8, 12], fill=naranja)
    d.ellipse([4, 8, 6, 10], fill=crema)
    # patas lejanas
    for x in ([6, 14] if paso == 0 else [4, 12]):
        d.rectangle([x, 15, x + 1, 19], fill=oscuro)
    # cuerpo
    cuerpo = Image.new("RGBA", (T, T))
    dc = ImageDraw.Draw(cuerpo)
    dc.ellipse([3, 9, 16, 16], fill=naranja)
    panza = Image.new("RGBA", (T, T))
    dp = ImageDraw.Draw(panza)
    dp.ellipse([6, 13, 15, 18], fill=crema)
    cuerpo.alpha_composite(recortar_a(panza, cuerpo))
    im.alpha_composite(cuerpo)
    # patas cercanas con calcetines claros
    for x in ([4, 12] if paso == 0 else [6, 14]):
        d.rectangle([x, 15, x + 1, 19], fill=naranja)
        d.rectangle([x, 18, x + 1, 19], fill=crema)
    # cabeza
    cabeza = Image.new("RGBA", (T, T))
    dh = ImageDraw.Draw(cabeza)
    dh.polygon([(13, 6), (14, 1), (16, 5)], fill=naranja)
    dh.polygon([(17, 5), (19, 1), (20, 6)], fill=naranja)
    dh.ellipse([12, 4, 20, 12], fill=naranja)
    dh.ellipse([16, 8, 21, 12], fill=crema)
    im.alpha_composite(cabeza)
    d.point([(14, 3), (18, 3)], fill=c("#f0a0a0"))
    d.point([(16, 7)], fill=negro)
    d.point([(21, 9)], fill=negro)
    d.point([(19, 11)], fill=c("#d86070"))
    im = sombrear(im, 0.85)
    return contorno(im, borde)


def perro_sentado():
    naranja, crema, oscuro, negro, borde = c("#d8843a"), c("#f6e6c8"), c("#b0642a"), c("#2a2020"), c("#3a2214")
    im = Image.new("RGBA", (T, T))
    d = ImageDraw.Draw(im)
    d.ellipse([3, 14, 9, 20], fill=naranja)
    d.ellipse([5, 16, 7, 18], fill=crema)
    cuerpo = Image.new("RGBA", (T, T))
    dc = ImageDraw.Draw(cuerpo)
    dc.ellipse([6, 9, 16, 21], fill=naranja)
    pecho = Image.new("RGBA", (T, T))
    dp = ImageDraw.Draw(pecho)
    dp.ellipse([10, 10, 17, 20], fill=crema)
    cuerpo.alpha_composite(recortar_a(pecho, cuerpo))
    im.alpha_composite(cuerpo)
    d.rectangle([12, 17, 13, 20], fill=crema)
    d.rectangle([15, 17, 16, 20], fill=crema)
    cabeza = Image.new("RGBA", (T, T))
    dh = ImageDraw.Draw(cabeza)
    dh.polygon([(9, 6), (10, 1), (13, 4)], fill=naranja)
    dh.polygon([(15, 4), (18, 1), (18, 6)], fill=naranja)
    dh.ellipse([8, 2, 18, 11], fill=naranja)
    dh.ellipse([11, 6, 17, 11], fill=crema)
    im.alpha_composite(cabeza)
    d.point([(11, 3), (17, 3)], fill=c("#f0a0a0"))
    d.point([(11, 6), (15, 6)], fill=negro)
    d.point([(13, 8)], fill=negro)
    d.point([(13, 10)], fill=c("#d86070"))
    im = sombrear(im, 0.85)
    return contorno(im, borde)


def hoja_perro():
    h = Image.new("RGBA", (T * 3, T))
    h.alpha_composite(perro_caminando(0), (0, 0))
    h.alpha_composite(perro_caminando(1), (T, 0))
    h.alpha_composite(perro_sentado(), (T * 2, 0))
    return h


GATO = (c("#f8f4ee"), c("#e8a050"), c("#3a3034"), c("#6ab04a"), c("#e8a0a8"), c("#2e2226"))
ZORRO = (c("#e07a34"), c("#f8f0e6"), c("#c8642a"), c("#2a1e1a"), c("#2a1e1a"), c("#4a2414"))

if __name__ == "__main__":
    hoja(GATO).save(OBJETOS + "gato_calle.png")
    hoja(ZORRO).save(OBJETOS + "kitsune.png")
    hoja_perro().save(OBJETOS + "perro.png")
    print("listo")
