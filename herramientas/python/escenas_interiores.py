# Lee scripts/interior.gd y vuelve a escribir los muebles de cada escena de interiores (.tscn),
# para que lo que se ve en el editor sea igual a lo que arma el juego.
# Uso: python escenas_interiores.py  (desde esta carpeta)
import os
import re
from PIL import Image

RAIZ = "../../"
SCRIPT = RAIZ + "scripts/interior.gd"
CARPETA = RAIZ + "escenas/interiores/"
SPRITES = "res://assets/sprites/interiores/"


def sangria(linea):
    return len(linea) - len(linea.lstrip("\t"))


def partir_argumentos(texto):
    partes = []
    nivel = 0
    comillas = False
    actual = ""
    for ch in texto:
        if ch == '"':
            comillas = not comillas
        if not comillas:
            if ch in "([{":
                nivel += 1
            if ch in ")]}":
                nivel -= 1
            if ch == "," and nivel == 0:
                partes.append(actual.strip())
                actual = ""
                continue
        actual += ch
    if actual.strip() != "":
        partes.append(actual.strip())
    return partes


def dentro_parentesis(linea, inicio):
    nivel = 0
    comillas = False
    for i in range(inicio, len(linea)):
        ch = linea[i]
        if ch == '"':
            comillas = not comillas
        if comillas:
            continue
        if ch == "(":
            nivel += 1
        if ch == ")":
            nivel -= 1
            if nivel == 0:
                return linea[inicio + 1:i]
    return ""


def valor(texto, variables):
    texto = texto.strip()
    if texto.startswith("["):
        return lista(texto, variables)
    if texto in variables:
        return variables[texto]
    m = re.match(r"(\w+)\[(\d+)\]", texto)
    if m:
        return variables[m.group(1)][int(m.group(2))]
    return int(float(texto))


def lista(texto, variables):
    texto = texto.strip()
    if not texto.startswith("["):
        return []
    return [valor(v, variables) for v in partir_argumentos(texto[1:-1])]


def leer_funciones(codigo):
    funciones = {}
    lineas = codigo.split("\n")
    i = 0
    while i < len(lineas):
        m = re.match(r"func (\w+)\(", lineas[i])
        if m:
            cuerpo = []
            i += 1
            while i < len(lineas) and not lineas[i].startswith("func ") and not (lineas[i] != "" and sangria(lineas[i]) == 0 and not lineas[i].startswith("\t")):
                cuerpo.append(lineas[i])
                i += 1
            funciones[m.group(1)] = cuerpo
            continue
        i += 1
    return funciones


def bloque(lineas, i):
    base = sangria(lineas[i])
    j = i + 1
    while j < len(lineas) and (lineas[j].strip() == "" or sangria(lineas[j]) > base):
        j += 1
    return lineas[i + 1:j], j


def ejecutar(lineas, variables, cosas):
    lineas = [l for l in lineas if l.strip() != "" and not l.strip().startswith("#")]
    i = 0
    while i < len(lineas):
        l = lineas[i].strip()
        m = re.match(r"for (\w+) in (\[.*\]):", l)
        if m:
            hijos, i = bloque(lineas, i)
            for v in lista(m.group(2), variables):
                nuevas = dict(variables)
                nuevas[m.group(1)] = v
                ejecutar(hijos, nuevas, cosas)
            continue
        if l.startswith("if ") or l.startswith("elif ") or l.startswith("else") or l.startswith("match ") or l.startswith("for "):
            hijos, i = bloque(lineas, i)
            continue
        for tipo in ["objeto", "mirar", "adorno"]:
            m = re.search(r"\b" + tipo + r"\(", l)
            if m and not l.startswith("func"):
                args = partir_argumentos(dentro_parentesis(l, m.end() - 1))
                if not args[0].startswith('"'):
                    break
                nombre = args[0].strip('"')
                x = valor(args[1], variables)
                y = valor(args[2], variables)
                colision = []
                if tipo == "objeto" and len(args) > 4:
                    colision = lista(args[4], variables)
                if tipo == "mirar":
                    colision = lista(args[3], variables)
                z = -1 if tipo == "adorno" else 0
                if "z_index = -1" in " ".join(lineas[i + 1:i + 2]):
                    z = -1
                cosas.append({"nombre": nombre, "x": x, "y": y, "colision": colision, "z": z})
                break
        i += 1


def cosas_de_cada_lugar(codigo):
    funciones = leer_funciones(codigo)
    lugares = {}
    lineas = funciones["_ready"]
    en_match = False
    for i, l in enumerate(lineas):
        if l.strip() == "match lugar:":
            en_match = True
            continue
        if en_match:
            m = re.match(r'\t\t((?:"\w+"(?:, )?)+):$', l)
            if m:
                nombres = re.findall(r'"(\w+)"', m.group(1))
                llamada = lineas[i + 1].strip().rstrip("()")
                for n in nombres:
                    lugares[n] = llamada
            elif sangria(l) <= 1 and l.strip() != "":
                en_match = False
    resultado = {}
    for lugar, funcion in lugares.items():
        cosas = []
        if funcion == "armar_casa_vecino":
            cuerpo = funciones[funcion]
            for i, l in enumerate(cuerpo):
                if l.strip() == '"' + lugar + '":':
                    hijos, _ = bloque(cuerpo, i)
                    ejecutar(hijos, {}, cosas)
        else:
            ejecutar(funciones[funcion], {}, cosas)
        resultado[lugar] = cosas
    return resultado


def numero(v):
    return str(float(v))


def leer_escena(ruta):
    texto = open(ruta, encoding="utf-8").read()
    secciones = re.split(r"\n(?=\[)", texto.strip())
    return secciones


def escena_nueva(lugar):
    return [
        "[gd_scene load_steps=3 format=3]",
        '[ext_resource type="Script" path="res://scripts/interior.gd" id="1_r"]',
        '[ext_resource type="Texture2D" path="' + SPRITES + lugar + '.png" id="2_r"]',
        '[node name="Interior" type="Node2D"]\nscript = ExtResource("1_r")\ny_sort_enabled = true\nlugar = "' + lugar + '"',
        '[node name="Fondo" type="Sprite2D" parent="."]\nz_index = -2\ntexture = ExtResource("2_r")\ncentered = false',
        '[node name="Escenario" type="Node2D" parent="."]\ny_sort_enabled = true',
    ]


def escribir(lugar, cosas):
    ruta = CARPETA + lugar + ".tscn"
    if os.path.exists(ruta):
        secciones = leer_escena(ruta)
    else:
        secciones = escena_nueva(lugar)
    externos = []
    nodos = []
    for s in secciones:
        if s.startswith("[ext_resource"):
            externos.append(s.strip())
        elif s.startswith("[node"):
            padre = re.search(r'parent="([^"]*)"', s.split("\n")[0])
            if padre and padre.group(1).startswith("Escenario"):
                continue
            nodos.append(s.strip())
    usados = set()
    for n in nodos:
        usados |= set(re.findall(r'ExtResource\("([^"]+)"\)', n))
    ids = {}
    salida_ext = []
    for e in externos:
        viejo = re.search(r'id="([^"]+)"', e).group(1)
        if viejo not in usados:
            continue
        nuevo = str(len(salida_ext) + 1) + "_r"
        ids[viejo] = nuevo
        salida_ext.append(re.sub(r'id="[^"]+"', 'id="' + nuevo + '"', e))
    nodos = [re.sub(r'ExtResource\("([^"]+)"\)', lambda m: 'ExtResource("' + ids[m.group(1)] + '")', n) for n in nodos]

    texturas = {}
    formas = {}
    salida_sub = []
    nodos_nuevos = []
    for c in cosas:
        nombre = c["nombre"]
        if nombre not in texturas:
            nuevo = str(len(salida_ext) + 1) + "_r"
            texturas[nombre] = nuevo
            salida_ext.append('[ext_resource type="Texture2D" path="' + SPRITES + nombre + '.png" id="' + nuevo + '"]')
        alto = Image.open(RAIZ + "assets/sprites/interiores/" + nombre + ".png").height
        clave = nombre + "_" + str(c["x"]) + "_" + str(c["y"])
        texto = '[node name="' + clave + '" type="Sprite2D" parent="Escenario"]\n'
        if c["z"] != 0:
            texto += "z_index = " + str(c["z"]) + "\n"
        texto += "position = Vector2(" + numero(c["x"]) + ", " + numero(c["y"]) + ")\n"
        texto += 'texture = ExtResource("' + texturas[nombre] + '")\n'
        texto += "offset = Vector2(0.0, " + numero(-alto / 2.0 + 2) + ")"
        nodos_nuevos.append(texto)
        if len(c["colision"]) == 4:
            cx, cy, w, h = c["colision"]
            tam = (w, h)
            if tam not in formas:
                formas[tam] = "RectangleShape2D_" + str(len(formas) + 1)
                salida_sub.append('[sub_resource type="RectangleShape2D" id="' + formas[tam] + '"]\nsize = Vector2(' + numero(w) + ", " + numero(h) + ")")
            nodos_nuevos.append('[node name="Colision" type="StaticBody2D" parent="Escenario/' + clave + '"]')
            nodos_nuevos.append('[node name="Forma" type="CollisionShape2D" parent="Escenario/' + clave + '/Colision"]\n'
                                + "position = Vector2(" + numero(cx + w / 2.0) + ", " + numero(cy + h / 2.0) + ")\n"
                                + 'shape = SubResource("' + formas[tam] + '")')
    pasos = len(salida_ext) + len(salida_sub) + 1
    partes = ["[gd_scene load_steps=" + str(pasos) + " format=3]", "\n".join(salida_ext)]
    if salida_sub:
        partes.append("\n\n".join(salida_sub))
    partes.append("\n\n".join(nodos + nodos_nuevos))
    open(ruta, "w", encoding="utf-8").write("\n\n".join(partes) + "\n")
    return len(cosas)


if __name__ == "__main__":
    codigo = open(SCRIPT, encoding="utf-8").read()
    todo = cosas_de_cada_lugar(codigo)
    for lugar, cosas in sorted(todo.items()):
        print(lugar, escribir(lugar, cosas))
