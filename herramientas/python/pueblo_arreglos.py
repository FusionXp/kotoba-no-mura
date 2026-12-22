# Arreglos del suelo del pueblo: anden mas grande frente a la caseta de la estacion.
# Uso: python pueblo_arreglos.py original.png  (desde esta carpeta)
import sys
from PIL import Image, ImageDraw

SALIDA = "../../assets/sprites/mapas/suelo.png"


def anden(img):
    baldosas = img.crop((404, 64, 545, 96))
    bordillo = img.crop((404, 96, 545, 101))
    img.paste(baldosas, (404, 96))
    img.paste(bordillo, (404, 128))
    d = ImageDraw.Draw(img)
    d.rectangle((400, 96, 403, 132), fill=(110, 110, 120))
    d.line((399, 101, 399, 132), fill=(30, 50, 20))
    d.rectangle((404, 96, 404, 96), fill=(169, 169, 179))


if __name__ == "__main__":
    img = Image.open(sys.argv[1]).convert("RGB")
    anden(img)
    img.save(SALIDA)
    print("listo")
