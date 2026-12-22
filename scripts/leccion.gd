extends CanvasLayer

signal terminado

var lista = []
var indice = 0
var tipo = "kana"
var etiqueta_kana
var etiqueta_romaji
var etiqueta_truco
var etiqueta_palabra
var etiqueta_contador
var boton_anterior
var boton_siguiente
var revisados = {}
var completada = false
signal respondido(texto)


func _ready():
	layer = 20


func iniciar(datos, titulo, nuevo_tipo = "kana"):
	lista = datos
	tipo = nuevo_tipo

	var fondo = ColorRect.new()
	fondo.color = Color(0.12, 0.09, 0.22, 0.9)
	fondo.size = Vector2(640, 360)
	add_child(fondo)

	var panel = Juego.crear_panel(Vector2(60, 20), Vector2(520, 320))
	add_child(panel)

	var etiqueta_titulo = Juego.crear_etiqueta(titulo, 24, Color("#4a2e1e"))
	etiqueta_titulo.position = Vector2(0, 10)
	etiqueta_titulo.size = Vector2(520, 32)
	etiqueta_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(etiqueta_titulo)

	etiqueta_contador = Juego.crear_etiqueta("", 16, Color("#8a7a6a"))
	etiqueta_contador.position = Vector2(440, 16)
	panel.add_child(etiqueta_contador)

	etiqueta_kana = Juego.crear_etiqueta("", 96, Color("#2b1d4a"))
	etiqueta_kana.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_kana.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	panel.add_child(etiqueta_kana)

	etiqueta_romaji = Juego.crear_etiqueta("", 32, Color("#d9472b"))
	etiqueta_romaji.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(etiqueta_romaji)

	etiqueta_truco = Juego.crear_etiqueta("", 16, Color("#4a2e1e"))
	etiqueta_truco.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(etiqueta_truco)

	etiqueta_palabra = Juego.crear_etiqueta("", 16, Color("#3f6b8c"))
	etiqueta_palabra.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(etiqueta_palabra)

	if tipo == "kana":
		etiqueta_kana.position = Vector2(30, 50)
		etiqueta_kana.size = Vector2(170, 120)
		etiqueta_romaji.position = Vector2(30, 176)
		etiqueta_romaji.size = Vector2(170, 40)
		etiqueta_truco.position = Vector2(220, 64)
		etiqueta_truco.size = Vector2(280, 100)
		etiqueta_palabra.position = Vector2(220, 176)
		etiqueta_palabra.size = Vector2(280, 50)
	else:
		etiqueta_kana.position = Vector2(20, 40)
		etiqueta_kana.size = Vector2(480, 96)
		etiqueta_romaji.position = Vector2(20, 146)
		etiqueta_romaji.size = Vector2(480, 30)
		etiqueta_romaji.add_theme_font_size_override("font_size", 20)
		etiqueta_palabra.position = Vector2(20, 178)
		etiqueta_palabra.size = Vector2(480, 30)
		etiqueta_palabra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		etiqueta_palabra.add_theme_font_size_override("font_size", 24)
		etiqueta_truco.position = Vector2(20, 212)
		etiqueta_truco.size = Vector2(480, 40)
		etiqueta_truco.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	boton_anterior = Juego.crear_boton("Anterior")
	boton_anterior.position = Vector2(40, 266)
	boton_anterior.size = Vector2(130, 36)
	boton_anterior.pressed.connect(anterior)
	panel.add_child(boton_anterior)

	var boton_escuchar = Juego.crear_boton("Escuchar")
	boton_escuchar.position = Vector2(195, 266)
	boton_escuchar.size = Vector2(130, 36)
	boton_escuchar.pressed.connect(escuchar)
	panel.add_child(boton_escuchar)

	boton_siguiente = Juego.crear_boton("Siguiente")
	boton_siguiente.position = Vector2(350, 266)
	boton_siguiente.size = Vector2(130, 36)
	boton_siguiente.pressed.connect(siguiente)
	panel.add_child(boton_siguiente)

	var boton_salir = Juego.crear_boton("Salir", 14)
	boton_salir.position = Vector2(12, 12)
	boton_salir.size = Vector2(70, 26)
	boton_salir.focus_mode = Control.FOCUS_NONE
	boton_salir.pressed.connect(func(): terminado.emit())
	panel.add_child(boton_salir)

	mostrar()
	boton_siguiente.grab_focus()


func tamano_para(texto, ancho, maximo):
	var largo = max(1, texto.length())
	return int(min(maximo, ancho / largo))


func mostrar():
	var dato = lista[indice]
	etiqueta_kana.text = dato.kana
	etiqueta_romaji.text = dato.romaji
	if tipo == "kana":
		etiqueta_truco.text = dato.truco
		etiqueta_palabra.text = "Ejemplo: " + dato.palabra + " (" + dato.palabra_romaji + ") = " + dato.palabra_es
	else:
		etiqueta_kana.add_theme_font_size_override("font_size", tamano_para(dato.kana, 440, 60))
		etiqueta_palabra.text = dato.es
		etiqueta_truco.text = dato.truco
	etiqueta_contador.text = str(indice + 1) + " / " + str(lista.size())
	boton_anterior.disabled = indice == 0
	if indice == lista.size() - 1:
		boton_siguiente.text = "¡Listo!"
	else:
		boton_siguiente.text = "Siguiente"
	escuchar()


func escuchar():
	Juego.hablar(lista[indice].kana)


func anterior():
	if indice > 0:
		indice -= 1
		mostrar()


func siguiente():
	if indice >= 1 and not revisados.has(indice):
		revisados[indice] = true
		await preguntar(indice)
		if indice >= 2:
			await preguntar(randi() % indice)
	if indice < lista.size() - 1:
		indice += 1
		mostrar()
	else:
		completada = true
		terminado.emit()


func preguntar(i):
	var dato = lista[i]
	var campo = "romaji"
	if tipo != "kana":
		campo = "es"
	var opciones = [dato[campo]]
	var vistos = lista.slice(0, indice + 1)
	vistos.shuffle()
	for otro in vistos:
		if opciones.size() >= 3:
			break
		if not opciones.has(otro[campo]):
			opciones.append(otro[campo])
	opciones.shuffle()
	var pista = ""
	while true:
		var elegido = await mostrar_pregunta(dato.kana, opciones, pista)
		if elegido == dato[campo]:
			Juego.sonido("correcto")
			return
		Juego.sonido("error")
		opciones.shuffle()
		var truco = dato.get("truco", "")
		if truco == "":
			truco = "Escúchala otra vez y piensa en el ejemplo."
		pista = "No era eso. Pista: " + truco


func mostrar_pregunta(kana, opciones, pista):
	var capa = Control.new()
	capa.size = Vector2(640, 360)
	add_child(capa)
	var fondo = ColorRect.new()
	fondo.color = Color(0.12, 0.09, 0.22, 0.85)
	fondo.size = Vector2(640, 360)
	capa.add_child(fondo)
	var panel = Juego.crear_panel(Vector2(140, 50), Vector2(360, 260))
	capa.add_child(panel)
	var pregunta = Juego.crear_etiqueta("¿Cómo se lee?" if tipo == "kana" else "¿Qué significa?", 18, Color("#4a2e1e"))
	pregunta.position = Vector2(0, 10)
	pregunta.size = Vector2(360, 26)
	pregunta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(pregunta)
	var letra = Juego.crear_etiqueta(kana, tamano_para(kana, 320, 64), Color("#2a1a10"))
	letra.position = Vector2(0, 36)
	letra.size = Vector2(360, 76)
	letra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(letra)
	var ayuda = Juego.crear_etiqueta(pista, 14, Color("#a83020"))
	ayuda.position = Vector2(12, 112)
	ayuda.size = Vector2(336, 36)
	ayuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ayuda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(ayuda)
	var primero = null
	for k in opciones.size():
		var boton = Juego.crear_boton(opciones[k], 16)
		boton.position = Vector2(60, 150 + k * 34)
		boton.size = Vector2(240, 30)
		boton.clip_text = true
		boton.pressed.connect(func(): respondido.emit(opciones[k]))
		panel.add_child(boton)
	Juego.hablar(kana)
	var elegido = await respondido
	capa.queue_free()
	return elegido
