extends CanvasLayer

signal terminado

const CAFE = Color(0.29, 0.18, 0.118)
const ROJIZO = Color(0.66, 0.26, 0.17)
const MORADO = Color(0.12, 0.16, 0.27)
const CREMA = Color(1.0, 0.95, 0.84)
const GRIS = Color(0.54, 0.48, 0.42)
const CARAS = ["normal", "feliz", "triste", "sorprendido"]
const CARA_HABLANDO = 4
const CARA_PARPADEO = 5

var lineas = []
var indice = 0
var ultimo_toque = 0
var letras = 0.0
var escribiendo = false
var texturas = {}

var caja
var panel_retrato
var retrato
var etiqueta_placa
var etiqueta_nombre
var etiqueta_jp
var etiqueta_romaji
var etiqueta_es
var flecha
var romaji_real = ""
var cara_actual = 0
var tiempo_cara = 0.0
var tiempo_parpadeo = 3.0
var es_real = ""
var oculto = false


func _ready():
	layer = 10
	texturas["kenta"] = load("res://assets/sprites/retratos/kenta.png")
	texturas["hige"] = load("res://assets/sprites/retratos/hige.png")

	caja = crear_marco("res://assets/sprites/ui/marco_dialogo.png", 10)
	caja.position = Vector2(6, 222)
	add_child(caja)

	panel_retrato = crear_marco("res://assets/sprites/ui/marco_retrato.png", 12)
	panel_retrato.position = Vector2(6, 180)
	panel_retrato.size = Vector2(168, 174)
	add_child(panel_retrato)

	retrato = Sprite2D.new()
	retrato.hframes = 6
	retrato.scale = Vector2(2, 2)
	retrato.position = Vector2(84, 84)
	panel_retrato.add_child(retrato)

	var placa = crear_marco("res://assets/sprites/ui/placa_nombre.png", 6)
	placa.position = Vector2(20, 148)
	placa.size = Vector2(128, 24)
	panel_retrato.add_child(placa)

	etiqueta_placa = Juego.crear_etiqueta("", 16, CREMA)
	etiqueta_placa.size = Vector2(128, 24)
	etiqueta_placa.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_placa.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	placa.add_child(etiqueta_placa)

	etiqueta_nombre = Juego.crear_etiqueta("", 16, ROJIZO)
	caja.add_child(etiqueta_nombre)
	etiqueta_jp = Juego.crear_etiqueta("", 24, MORADO)
	caja.add_child(etiqueta_jp)
	etiqueta_romaji = Juego.crear_etiqueta("", 16, GRIS)
	caja.add_child(etiqueta_romaji)
	etiqueta_es = Juego.crear_etiqueta("", 16, CAFE)
	etiqueta_es.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caja.add_child(etiqueta_es)

	flecha = Juego.crear_etiqueta("▼", 16, ROJIZO)
	caja.add_child(flecha)
	var parpadeo = create_tween().set_loops()
	parpadeo.tween_property(flecha, "modulate:a", 0.2, 0.5)
	parpadeo.tween_property(flecha, "modulate:a", 1.0, 0.5)

	ocultar()


func crear_marco(ruta, margen):
	var marco = NinePatchRect.new()
	marco.texture = load(ruta)
	marco.patch_margin_left = margen
	marco.patch_margin_top = margen
	marco.patch_margin_right = margen
	marco.patch_margin_bottom = margen
	marco.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE_FIT
	marco.axis_stretch_vertical = NinePatchRect.AXIS_STRETCH_MODE_TILE_FIT
	marco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return marco


func ocultar():
	caja.visible = false
	panel_retrato.visible = false


func retrato_de(quien):
	if quien.find("Kenta") != -1 or quien == "???":
		return "kenta"
	if quien.find("Hige") != -1 or quien == "Gato":
		return "hige"
	return ""


func mostrar(nuevas_lineas):
	lineas = nuevas_lineas
	indice = 0
	Juego.ocupado = true
	ultimo_toque = Time.get_ticks_msec()
	mostrar_linea()


func mostrar_linea():
	var linea = lineas[indice]
	var cual = linea.get("retrato", retrato_de(linea.quien))
	if cual != "" and not texturas.has(cual):
		texturas[cual] = load("res://assets/sprites/retratos/" + cual + ".png")
	caja.visible = true

	if cual == "":
		panel_retrato.visible = false
		caja.position = Vector2(6, 222)
		caja.size = Vector2(628, 132)
	else:
		panel_retrato.visible = true
		caja.position = Vector2(180, 222)
		caja.size = Vector2(454, 132)
		retrato.texture = texturas[cual]
		cara_actual = CARAS.find(linea.get("cara", "normal"))
		if cara_actual == -1:
			cara_actual = 0
		retrato.frame = cara_actual
		etiqueta_placa.text = linea.quien
		var salto = create_tween()
		salto.tween_property(retrato, "position:y", 80.0, 0.08)
		salto.tween_property(retrato, "position:y", 84.0, 0.12)

	var ancho = caja.size.x - 34
	var y = 12
	etiqueta_nombre.text = ""
	if cual == "" and linea.quien != "":
		etiqueta_nombre.text = linea.quien
		etiqueta_nombre.position = Vector2(16, 6)
		y = 26

	romaji_real = linea.romaji
	es_real = linea.es
	oculto = false
	var nivel = 0
	if linea.jp != "":
		nivel = Juego.ayuda_nivel(cual)
	if linea.get("sin_ayuda", false):
		nivel = 3
	var romaji = linea.romaji
	var es = linea.es
	if nivel >= 1:
		romaji = ""
	if nivel >= 2:
		es = "[T] Ver traducción"
		oculto = true
	if nivel >= 3:
		es = ""
	etiqueta_es.modulate = Color(1, 1, 1, 0.55) if oculto else Color.WHITE

	etiqueta_jp.text = linea.jp
	etiqueta_jp.position = Vector2(16, y)
	var extra_jp = ajustar_tamano(etiqueta_jp, linea.jp, 24, 16, ancho)
	etiqueta_romaji.text = romaji
	etiqueta_romaji.position = Vector2(16, y + 32 + extra_jp)
	var extra_romaji = ajustar_tamano(etiqueta_romaji, romaji, 16, 12, ancho)

	var y_es = y
	if linea.jp != "":
		y_es = y + 32 + extra_jp
	if romaji != "":
		y_es = y + 54 + extra_jp + extra_romaji
	etiqueta_es.text = es
	etiqueta_es.position = Vector2(16, y_es)
	etiqueta_es.size = Vector2(ancho, 124 - y_es)

	flecha.position = Vector2(caja.size.x - 26, 102)
	letras = 0.0
	escribiendo = true
	etiqueta_es.visible_characters = 0
	flecha.visible = false

	Juego.sonido("texto")
	Juego.hablar(linea.jp, cual)


func ajustar_tamano(etiqueta, texto, grande, chico, ancho):
	# si el texto no cabe, usa la letra mas chica; si tampoco cabe, lo baja a otra linea
	# devuelve cuanto alto extra ocupa
	var fuente = etiqueta.get_theme_font("font")
	var tamano = grande
	if fuente.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, grande).x > ancho:
		tamano = chico
	etiqueta.add_theme_font_size_override("font_size", tamano)
	etiqueta.clip_text = false
	etiqueta.autowrap_mode = TextServer.AUTOWRAP_OFF
	etiqueta.size = Vector2(ancho, 0)
	if fuente.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamano).x > ancho:
		etiqueta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		etiqueta.size = Vector2(ancho, 0)
		return tamano + 4
	return 0


func _process(delta):
	animar_cara(delta)
	if not escribiendo:
		return
	letras += delta * 55.0
	etiqueta_es.visible_characters = int(letras)
	if letras >= etiqueta_es.get_total_character_count():
		terminar_de_escribir()


func animar_cara(delta):
	# mueve la boca mientras habla y parpadea de vez en cuando
	if not panel_retrato.visible:
		return
	tiempo_cara += delta
	tiempo_parpadeo -= delta
	var cuadro = cara_actual
	var hablando = escribiendo or Juego.esta_hablando()
	if hablando and cara_actual != 1 and int(tiempo_cara * 8.0) % 2 == 1:
		cuadro = CARA_HABLANDO
	if tiempo_parpadeo < 0.0 and cara_actual != 1:
		cuadro = CARA_PARPADEO
		if tiempo_parpadeo < -0.12:
			tiempo_parpadeo = randf_range(2.0, 4.5)
	retrato.frame = cuadro


func terminar_de_escribir():
	escribiendo = false
	etiqueta_es.visible_characters = -1
	flecha.visible = true


func revelar():
	if not oculto:
		return
	oculto = false
	etiqueta_romaji.text = romaji_real
	if romaji_real != "":
		etiqueta_es.position.y = etiqueta_romaji.position.y + 22
	etiqueta_es.text = es_real
	etiqueta_es.modulate = Color.WHITE
	etiqueta_es.visible_characters = -1


func _unhandled_input(event):
	if not caja.visible:
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_T:
		revelar()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.pressed and oculto and etiqueta_es.get_global_rect().has_point(event.position):
		revelar()
		get_viewport().set_input_as_handled()
		return
	var toco = false
	if event.is_action_pressed("ui_accept"):
		toco = true
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		toco = true
	if not toco:
		return
	get_viewport().set_input_as_handled()
	if Time.get_ticks_msec() - ultimo_toque < 150:
		return
	ultimo_toque = Time.get_ticks_msec()
	if escribiendo:
		terminar_de_escribir()
	else:
		avanzar()


func avanzar():
	indice += 1
	if indice < lineas.size():
		mostrar_linea()
	else:
		ocultar()
		Juego.liberar()
		Juego.callar()
		terminado.emit()
