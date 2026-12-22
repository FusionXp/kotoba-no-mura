extends CanvasLayer

signal terminado(resultado)

const CURSO = preload("res://datos/lecciones/curso.gd")
const ESCRITURA = preload("res://datos/escritura.gd")

var titulo
var texto_arriba
var texto_abajo
var botones
var lienzo
var guia
var trazos = []
var trazo_actual = null
var dibujando = false
var items = []
var indice = 0
var modo = ""
var leccion_actual = ""
var aciertos = 0
var frase_armada = []
var frase_correcta = []
var etiqueta_armada


func iniciar():
	layer = 25
	var fondo = ColorRect.new()
	fondo.color = Color("#f6efdc")
	fondo.size = Vector2(640, 360)
	add_child(fondo)
	for y in range(0, 360, 24):
		var linea = ColorRect.new()
		linea.color = Color(0.85, 0.55, 0.5, 0.18)
		linea.position = Vector2(0, y)
		linea.size = Vector2(640, 1)
		add_child(linea)
	titulo = Juego.crear_etiqueta("つくえ · Escritorio", 22, Color("#4a2e1e"))
	titulo.position = Vector2(0, 8)
	titulo.size = Vector2(640, 30)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(titulo)
	texto_arriba = Juego.crear_etiqueta("", 18, Color("#4a2e1e"))
	texto_arriba.position = Vector2(20, 40)
	texto_arriba.size = Vector2(600, 50)
	texto_arriba.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto_arriba.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(texto_arriba)
	texto_abajo = Juego.crear_etiqueta("", 16, Color("#8b5a3c"))
	texto_abajo.position = Vector2(20, 270)
	texto_abajo.size = Vector2(600, 40)
	texto_abajo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto_abajo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(texto_abajo)
	botones = HBoxContainer.new()
	botones.position = Vector2(20, 316)
	botones.size = Vector2(600, 34)
	botones.alignment = BoxContainer.ALIGNMENT_CENTER
	botones.add_theme_constant_override("separation", 8)
	add_child(botones)
	menu()


func poner_botones(lista):
	for hijo in botones.get_children():
		hijo.queue_free()
	var primero = null
	for b in lista:
		var boton = Juego.crear_boton(b[0], 16)
		boton.custom_minimum_size = Vector2(110, 32)
		boton.pressed.connect(b[1])
		botones.add_child(boton)
		if primero == null:
			primero = boton
	if primero != null:
		primero.grab_focus()


func limpiar_zona():
	if lienzo != null:
		lienzo.queue_free()
		lienzo = null
	for hijo in get_children():
		if hijo.has_meta("temporal"):
			hijo.queue_free()


func menu():
	limpiar_zona()
	modo = ""
	titulo.text = "つくえ · Escritorio"
	texto_arriba.text = "¿Qué quieres practicar hoy?"
	texto_abajo.text = "Escribir a mano es la mejor forma de recordar las letras."
	var caja = VBoxContainer.new()
	caja.set_meta("temporal", true)
	caja.position = Vector2(200, 96)
	caja.size = Vector2(240, 160)
	caja.add_theme_constant_override("separation", 6)
	add_child(caja)
	var opciones = [
		["Trazar letras (con guía)", func(): elegir_leccion("trazar")],
		["Escribir de memoria", func(): elegir_leccion("memoria")],
		["Partículas は・を・に・で", empezar_particulas],
		["Ordenar frases", empezar_frases],
	]
	for o in opciones:
		var boton = Juego.crear_boton(o[0], 16)
		boton.custom_minimum_size = Vector2(240, 34)
		boton.pressed.connect(o[1])
		caja.add_child(boton)
	caja.get_child(0).grab_focus()
	poner_botones([["Salir", func(): terminado.emit(aciertos)]])


func lecciones_de_letras():
	var lista = []
	for id in Juego.datos.lecciones:
		if CURSO.LECCIONES.has(id) and (CURSO.LECCIONES[id].tipo == "kana" or id.begins_with("kanji")):
			lista.append(id)
	return lista


func elegir_leccion(nuevo_modo):
	var lista = lecciones_de_letras()
	if lista.size() == 0:
		texto_abajo.text = "Primero aprende alguna letra con Hige."
		return
	limpiar_zona()
	modo = nuevo_modo
	texto_arriba.text = "¿Qué letras quieres escribir?"
	texto_abajo.text = ""
	var desliza = ScrollContainer.new()
	desliza.set_meta("temporal", true)
	desliza.position = Vector2(180, 90)
	desliza.size = Vector2(280, 170)
	add_child(desliza)
	var caja = VBoxContainer.new()
	caja.add_theme_constant_override("separation", 5)
	desliza.add_child(caja)
	for id in lista:
		var practicas = int(Juego.datos.practicas.get(id, 0))
		var boton = Juego.crear_boton(CURSO.LECCIONES[id].titulo + ("  ★" if practicas > 0 else ""), 16)
		boton.custom_minimum_size = Vector2(264, 32)
		boton.pressed.connect(empezar_letras.bind(id))
		caja.add_child(boton)
	caja.get_child(0).grab_focus()
	poner_botones([["Volver", menu]])


func empezar_letras(id):
	limpiar_zona()
	leccion_actual = id
	items = CURSO.LECCIONES[id].items.duplicate()
	items.shuffle()
	items = items.slice(0, min(5, items.size()))
	indice = 0
	aciertos = 0
	crear_lienzo()
	mostrar_letra()


func crear_lienzo():
	lienzo = Panel.new()
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color("#fffdf6")
	estilo.border_color = Color("#c0392b")
	estilo.set_border_width_all(2)
	lienzo.add_theme_stylebox_override("panel", estilo)
	lienzo.position = Vector2(240, 92)
	lienzo.size = Vector2(160, 160)
	lienzo.clip_contents = true
	add_child(lienzo)
	for k in [1, 2]:
		var cruz = ColorRect.new()
		cruz.color = Color(0.75, 0.25, 0.2, 0.25)
		if k == 1:
			cruz.position = Vector2(79, 0)
			cruz.size = Vector2(2, 160)
		else:
			cruz.position = Vector2(0, 79)
			cruz.size = Vector2(160, 2)
		cruz.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lienzo.add_child(cruz)
	guia = Label.new()
	guia.size = Vector2(160, 160)
	guia.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	guia.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	guia.add_theme_font_size_override("font_size", 120)
	guia.add_theme_color_override("font_color", Color(0.4, 0.4, 0.5, 0.28))
	guia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lienzo.add_child(guia)
	lienzo.gui_input.connect(al_dibujar)


func mostrar_letra():
	borrar()
	var item = items[indice]
	titulo.text = ("Trazar" if modo == "trazar" else "De memoria") + "  ·  " + str(indice + 1) + " de " + str(items.size())
	if modo == "trazar":
		guia.text = item.kana
		guia.add_theme_color_override("font_color", Color(0.4, 0.4, 0.5, 0.28))
		texto_arriba.text = "Pasa el mouse (o el dedo) sobre la letra gris: " + item.kana + " = " + item.romaji
	else:
		guia.text = ""
		texto_arriba.text = "Escucha y escribe la letra que suena como «" + item.romaji + "»"
	texto_abajo.text = item.get("truco", "")
	Juego.hablar(item.kana)
	poner_botones([["Listo", revisar], ["Borrar", borrar], ["Escuchar", func(): Juego.hablar(item.kana)], ["Salir", menu]])


func al_dibujar(evento):
	if evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT:
		if evento.pressed:
			dibujando = true
			trazo_actual = Line2D.new()
			trazo_actual.width = 9.0
			trazo_actual.default_color = Color("#1e1a24")
			trazo_actual.joint_mode = Line2D.LINE_JOINT_ROUND
			trazo_actual.begin_cap_mode = Line2D.LINE_CAP_ROUND
			trazo_actual.end_cap_mode = Line2D.LINE_CAP_ROUND
			trazo_actual.add_point(evento.position)
			lienzo.add_child(trazo_actual)
			trazos.append(trazo_actual)
		else:
			dibujando = false
	elif evento is InputEventMouseMotion and dibujando:
		if trazo_actual.get_point_count() == 0 or trazo_actual.get_point_position(trazo_actual.get_point_count() - 1).distance_to(evento.position) > 2:
			trazo_actual.add_point(evento.position)


func borrar():
	for t in trazos:
		t.queue_free()
	trazos.clear()


func puntos_dibujados():
	var puntos = []
	for t in trazos:
		var n = t.get_point_count()
		for i in n:
			var a = t.get_point_position(i)
			var b = a
			if i + 1 < n:
				b = t.get_point_position(i + 1)
			var pasos = max(1, int(a.distance_to(b) / 2))
			for k in pasos + 1:
				puntos.append(a.lerp(b, float(k) / pasos))
	return puntos


func mascara_de(texto):
	var vista = SubViewport.new()
	vista.size = Vector2i(160, 160)
	vista.transparent_bg = true
	vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var etiqueta = Label.new()
	etiqueta.text = texto
	etiqueta.size = Vector2(160, 160)
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	etiqueta.add_theme_font_size_override("font_size", 120)
	etiqueta.add_theme_color_override("font_color", Color.WHITE)
	vista.add_child(etiqueta)
	add_child(vista)
	for k in 3:
		await RenderingServer.frame_post_draw
	var imagen = vista.get_texture().get_image()
	vista.queue_free()
	var celdas = {}
	for y in 40:
		for x in 40:
			var lleno = false
			for dy in [1, 3]:
				for dx in [1, 3]:
					if imagen.get_pixel(x * 4 + dx, y * 4 + dy).a > 0.4:
						lleno = true
			if lleno:
				celdas[Vector2i(x, y)] = true
	return celdas


func cerca_de(celdas, celda, radio = 2):
	for dy in range(-radio, radio + 1):
		for dx in range(-radio, radio + 1):
			if celdas.has(celda + Vector2i(dx, dy)):
				return true
	return false


func caja_de(lista):
	var menor = Vector2(9999, 9999)
	var mayor = Vector2(-9999, -9999)
	for p in lista:
		menor.x = min(menor.x, p.x)
		menor.y = min(menor.y, p.y)
		mayor.x = max(mayor.x, p.x)
		mayor.y = max(mayor.y, p.y)
	return [menor, mayor]


func ajustar_dibujo(puntos, letra):
	var centros = []
	for celda in letra:
		centros.append(Vector2(celda.x * 4 + 2, celda.y * 4 + 2))
	var caja_letra = caja_de(centros)
	var caja_dibujo = caja_de(puntos)
	var tam_letra = caja_letra[1] - caja_letra[0] + Vector2(4, 4)
	var tam_dibujo = caja_dibujo[1] - caja_dibujo[0] + Vector2(4, 4)
	var escala = Vector2(tam_letra.x / tam_dibujo.x, tam_letra.y / tam_dibujo.y)
	var media = sqrt(escala.x * escala.y)
	escala.x = clamp(escala.x, media / 1.6, media * 1.6)
	escala.y = clamp(escala.y, media / 1.6, media * 1.6)
	var celdas = {}
	for p in puntos:
		var q = caja_letra[0] + (p - caja_dibujo[0]) * escala
		for dx in [-4, 0, 4]:
			for dy in [-4, 0, 4]:
				var celda = Vector2i(int(q.x + dx) / 4, int(q.y + dy) / 4)
				if celda.x >= 0 and celda.y >= 0 and celda.x < 40 and celda.y < 40:
					celdas[celda] = true
	var area_letra = tam_letra.x * tam_letra.y
	var area_dibujo = tam_dibujo.x * tam_dibujo.y
	return {"celdas": celdas, "tamano": area_dibujo / max(1.0, area_letra), "caja": caja_letra}


func revisar():
	if trazos.size() == 0:
		texto_abajo.text = "Primero dibuja la letra."
		return
	var item = items[indice]
	poner_botones([])
	texto_abajo.text = "Revisando..."
	var letra = await mascara_de(item.kana)
	if letra.size() == 0:
		texto_abajo.text = "No pude revisar esta letra. ¡Cuenta como bien hecha!"
		aciertos += 1
		poner_botones([["Siguiente", siguiente_letra]])
		return
	var ajuste = ajustar_dibujo(puntos_dibujados(), letra)
	var dibujo = ajuste.celdas
	var cubiertas = 0
	var cuadrantes = [[0, 0], [0, 0], [0, 0], [0, 0]]
	var centro = (ajuste.caja[0] + ajuste.caja[1]) / 8.0
	for celda in letra:
		var q = 0
		if celda.x >= centro.x:
			q += 1
		if celda.y >= centro.y:
			q += 2
		cuadrantes[q][1] += 1
		if cerca_de(dibujo, celda):
			cubiertas += 1
			cuadrantes[q][0] += 1
	var dentro = 0
	for celda in dibujo:
		if cerca_de(letra, celda):
			dentro += 1
	var cobertura = float(cubiertas) / max(1, letra.size())
	var precision = float(dentro) / max(1, dibujo.size())
	guia.text = item.kana
	guia.add_theme_color_override("font_color", Color(0.85, 0.2, 0.15, 0.35))

	var consejos = []
	if modo == "trazar" and ajuste.tamano < 0.35:
		consejos.append("hazla más grande, sobre la letra gris")
	var nombres = ["arriba a la izquierda", "arriba a la derecha", "abajo a la izquierda", "abajo a la derecha"]
	var peor = -1
	var peor_valor = 1.0
	for q in 4:
		if cuadrantes[q][1] > 3:
			var valor = float(cuadrantes[q][0]) / cuadrantes[q][1]
			if valor < peor_valor:
				peor_valor = valor
				peor = q
	if peor >= 0 and peor_valor < 0.5:
		consejos.append("te faltó un trazo " + nombres[peor])
	if precision < 0.6:
		consejos.append("hay trazos de más o un poco fuera de la forma")

	var estrellas = 0
	if cobertura >= 0.4 and precision >= 0.45:
		estrellas = 1
	if cobertura >= 0.6 and precision >= 0.6:
		estrellas = 2
	if cobertura >= 0.78 and precision >= 0.75:
		estrellas = 3
	if estrellas > 0:
		aciertos += 1
		Juego.sonido("correcto")
		var frases = ["", "¡Se entiende!", "¡Bien escrito!", "¡Excelente!"]
		texto_arriba.text = frases[estrellas] + " " + item.kana + " (" + item.romaji + ")  " + "★".repeat(estrellas) + "☆".repeat(3 - estrellas)
		if consejos.size() > 0:
			texto_abajo.text = "Consejo: " + consejos[0] + "."
		else:
			texto_abajo.text = "Forma muy parecida a la letra. ¡Sigue así!"
		poner_botones([["Siguiente", siguiente_letra], ["Repetir", mostrar_letra]])
	else:
		Juego.sonido("error")
		texto_arriba.text = "Todavía no se parece mucho. Mira la letra roja."
		if consejos.size() > 0:
			texto_abajo.text = "Consejo: " + ", y ".join(consejos) + "."
		else:
			texto_abajo.text = "Intenta copiar la forma de la letra roja."
		poner_botones([["Otra vez", mostrar_letra], ["Saltar", siguiente_letra]])


func siguiente_letra():
	indice += 1
	if indice < items.size():
		mostrar_letra()
		return
	terminar_practica(leccion_actual)


func terminar_practica(id):
	limpiar_zona()
	if id != "":
		Juego.datos.practicas[id] = int(Juego.datos.practicas.get(id, 0)) + 1
	var premio = aciertos * 10
	Juego.ganar(premio)
	titulo.text = "おつかれさま！"
	texto_arriba.text = "Terminaste la práctica: " + str(aciertos) + " bien.  +" + str(premio) + " 円"
	texto_abajo.text = "Practicar un poquito cada día es mejor que mucho de una vez."
	poner_botones([["Seguir practicando", menu], ["Salir", func(): terminado.emit(aciertos)]])


# ---------------- partículas ----------------

func empezar_particulas():
	limpiar_zona()
	modo = "particulas"
	items = ESCRITURA.PARTICULAS.duplicate()
	items.shuffle()
	items = items.slice(0, 6)
	indice = 0
	aciertos = 0
	leccion_actual = ""
	mostrar_particula()


func mostrar_particula():
	limpiar_zona()
	var p = items[indice]
	titulo.text = "Partículas  ·  " + str(indice + 1) + " de " + str(items.size())
	texto_arriba.text = "Completa la frase:"
	var frase = Juego.crear_etiqueta(p[0], 32, Color("#2a1a10"))
	frase.set_meta("temporal", true)
	frase.position = Vector2(20, 110)
	frase.size = Vector2(600, 60)
	frase.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(frase)
	texto_abajo.text = p[3] if Juego.ayuda_nivel("") < 2 else ""
	var opciones = p[2].duplicate()
	opciones.shuffle()
	var lista = []
	for o in opciones:
		lista.append([o, responder_particula.bind(o)])
	poner_botones(lista)


func responder_particula(opcion):
	var p = items[indice]
	if opcion == p[1]:
		aciertos += 1
		Juego.sonido("correcto")
		texto_arriba.text = "¡Correcto!  " + completar(p[0], p[1])
	else:
		Juego.sonido("error")
		texto_arriba.text = "Era así:  " + completar(p[0], p[1])
	texto_abajo.text = p[3] + "  ·  " + p[4]
	poner_botones([["Siguiente", siguiente_particula]])


func completar(frase, respuesta):
	var partes = respuesta.split("・")
	for parte in partes:
		var lugar = frase.find("＿")
		if lugar >= 0:
			frase = frase.substr(0, lugar) + parte + frase.substr(lugar + 1)
	return frase


func siguiente_particula():
	indice += 1
	if indice < items.size():
		mostrar_particula()
	else:
		terminar_practica("")


# ---------------- ordenar frases ----------------

func empezar_frases():
	limpiar_zona()
	modo = "frases"
	items = ESCRITURA.FRASES.duplicate()
	items.shuffle()
	items = items.slice(0, 5)
	indice = 0
	aciertos = 0
	leccion_actual = ""
	mostrar_frase()


func mostrar_frase():
	limpiar_zona()
	var f = items[indice]
	frase_correcta = f[0]
	frase_armada = []
	titulo.text = "Ordenar frases  ·  " + str(indice + 1) + " de " + str(items.size())
	texto_arriba.text = "Toca las piezas en orden para decir:\n«" + f[1] + "»"
	texto_abajo.text = ""
	var armada = Juego.crear_etiqueta("", 26, Color("#2a1a10"))
	armada.set_meta("temporal", true)
	etiqueta_armada = armada
	armada.position = Vector2(20, 110)
	armada.size = Vector2(600, 50)
	armada.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(armada)
	var piezas = HBoxContainer.new()
	piezas.set_meta("temporal", true)
	piezas.position = Vector2(20, 190)
	piezas.size = Vector2(600, 40)
	piezas.alignment = BoxContainer.ALIGNMENT_CENTER
	piezas.add_theme_constant_override("separation", 8)
	add_child(piezas)
	var mezcladas = f[0].duplicate()
	while mezcladas == f[0]:
		mezcladas.shuffle()
	for pieza in mezcladas:
		var boton = Juego.crear_boton(pieza, 18)
		boton.custom_minimum_size = Vector2(60, 36)
		boton.pressed.connect(tocar_pieza.bind(boton, pieza))
		piezas.add_child(boton)
	piezas.get_child(0).grab_focus()
	poner_botones([["Empezar de nuevo", mostrar_frase], ["Salir", menu]])


func tocar_pieza(boton, pieza):
	boton.disabled = true
	frase_armada.append(pieza)
	etiqueta_armada.text = " ".join(frase_armada)
	Juego.hablar(pieza)
	if frase_armada.size() < frase_correcta.size():
		return
	if frase_armada == frase_correcta:
		aciertos += 1
		Juego.sonido("correcto")
		texto_abajo.text = "¡Perfecto! " + " ".join(frase_correcta)
		Juego.hablar("".join(frase_correcta))
	else:
		Juego.sonido("error")
		texto_abajo.text = "El orden correcto es: " + " ".join(frase_correcta) + "  (en japonés el verbo va al final)"
	poner_botones([["Siguiente", siguiente_frase]])


func siguiente_frase():
	indice += 1
	if indice < items.size():
		mostrar_frase()
	else:
		terminar_practica("")


func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		terminado.emit(aciertos)
