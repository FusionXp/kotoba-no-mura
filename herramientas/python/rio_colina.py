# Agua que se mueve en el rio de la colina: dibuja las texturas y agrega los nodos a colina.tscn.
# Uso: python rio_colina.py  (desde esta carpeta, una sola vez)
import re
from PIL import Image

MAPAS = "../../assets/sprites/mapas/"
ESCENA = "../../escenas/mapas/colina.tscn"
X0 = 568
ANCHO = 36
TRAMOS = [[0, 196], [242, 89], [381, 179]]
CASCADA = [196, 46]


def textura_rio():
    fondo = Image.open(MAPAS + "colina.png").convert("RGBA")
    fila = [fondo.getpixel((X0 + x, 100)) for x in range(ANCHO)]
    img = Image.new("RGBA", (ANCHO, 64))
    for y in range(64):
        for x in range(ANCHO):
            img.putpixel((x, y), fila[x])
    brillo = (191, 228, 250, 255)
    for x, y, largo in [(4, 3, 3), (20, 10, 4), (10, 22, 3), (27, 30, 3), (6, 41, 4), (18, 50, 3), (28, 57, 2), (13, 60, 2)]:
        for i in range(largo):
            img.putpixel((x + i, y), brillo)
    img.save(MAPAS + "rio_colina.png")


def textura_cascada():
    img = Image.new("RGBA", (ANCHO, 32))
    for y in range(32):
        for x in range(ANCHO):
            if (x * 7 + y * 3) % 11 < 4:
                c = (250, 252, 255, 255)
            elif (x + y) % 5 == 0:
                c = (162, 205, 230, 255)
            else:
                c = (218, 236, 248, 255)
            img.putpixel((x, y), c)
    img.save(MAPAS + "cascada_colina.png")


def agregar_nodos():
    texto = open(ESCENA, encoding="utf-8").read()
    if "rio_colina.png" in texto:
        print("la escena ya tiene el rio")
        return
    ids = [int(n) for n in re.findall(r'id="(\d+)_r"', texto)]
    id_rio = str(max(ids) + 1) + "_r"
    id_cascada = str(max(ids) + 2) + "_r"
    externos = ('[ext_resource type="Texture2D" path="res://assets/sprites/mapas/rio_colina.png" id="' + id_rio + '"]\n'
                + '[ext_resource type="Texture2D" path="res://assets/sprites/mapas/cascada_colina.png" id="' + id_cascada + '"]\n')
    sub = ('[sub_resource type="Shader" id="Shader_rio"]\n'
           + 'code = "shader_type canvas_item;\\nuniform float velocidad = 0.25;\\nvoid fragment() {\\n\\tvec2 uv = UV;\\n\\tuv.y -= TIME * velocidad;\\n\\tuv.x += sin(uv.y * 25.0 + TIME * 2.0) * 0.006;\\n\\tCOLOR = texture(TEXTURE, uv);\\n}\\n"\n\n'
           + '[sub_resource type="ShaderMaterial" id="ShaderMaterial_rio"]\nshader = SubResource("Shader_rio")\nshader_parameter/velocidad = 0.25\n\n'
           + '[sub_resource type="ShaderMaterial" id="ShaderMaterial_cascada"]\nshader = SubResource("Shader_rio")\nshader_parameter/velocidad = 1.6\n\n')
    nodos = ""
    for i, (y, alto) in enumerate(TRAMOS):
        nodos += ('[node name="Rio' + str(i + 1) + '" type="Sprite2D" parent="."]\nz_index = -1\ntexture_repeat = 2\n'
                  + 'material = SubResource("ShaderMaterial_rio")\nposition = Vector2(' + str(float(X0)) + ', ' + str(float(y)) + ')\n'
                  + 'texture = ExtResource("' + id_rio + '")\ncentered = false\nregion_enabled = true\n'
                  + 'region_rect = Rect2(0, 0, ' + str(ANCHO) + ', ' + str(alto) + ')\n\n')
    nodos += ('[node name="Cascada" type="Sprite2D" parent="."]\nz_index = -1\ntexture_repeat = 2\n'
              + 'material = SubResource("ShaderMaterial_cascada")\nposition = Vector2(' + str(float(X0)) + ', ' + str(float(CASCADA[0])) + ')\n'
              + 'texture = ExtResource("' + id_cascada + '")\ncentered = false\nregion_enabled = true\n'
              + 'region_rect = Rect2(0, 0, ' + str(ANCHO) + ', ' + str(CASCADA[1]) + ')\n\n')
    primera_sub = texto.index("[sub_resource")
    texto = texto[:primera_sub] + externos + "\n" + sub + texto[primera_sub:]
    escenario = texto.index('[node name="Escenario"')
    texto = texto[:escenario] + nodos + texto[escenario:]
    pasos = int(re.search(r"load_steps=(\d+)", texto).group(1)) + 5
    texto = re.sub(r"load_steps=\d+", "load_steps=" + str(pasos), texto, count=1)
    open(ESCENA, "w", encoding="utf-8").write(texto)
    print("listo")


if __name__ == "__main__":
    textura_rio()
    textura_cascada()
    agregar_nodos()
