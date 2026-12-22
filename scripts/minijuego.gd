extends CanvasLayer

signal terminado

var kanas = []
var rondas = 10
var ronda = 0
var aciertos = 0
var correctos = []
var fallados = []
var kana_actual = ""
var respuesta = ""
var respondido = false
var es_palabra = false
var etiqueta_kana
var etiqueta_puntos
var etiqueta_mensaje
var etiqueta_ayuda
var botones = []
var boton_continuar
var caida
var abandonado = false


func _ready():
	layer = 20


func iniciar(lista, cantidad, titulo):
	kanas = lista
	rondas = cantidad

	var fondo = ColorRect.new()
	fondo.color = Color(0.12, 0.09, 0.22, 0.94)
	fondo.size = Vector2(640, 360)
	add_child(fondo)

	var suelo = ColorRect.new()
	suelo.color = Color("#6b4a2f")
	suelo.position = Vector2(0, 270)
	suelo.size = Vector2(640, 6)
	add_child(suelo)

	var etiqueta_titulo = Juego.crear_etiqueta(titulo, 24)
	etiqueta_titulo.position = Vector2(0, 8)
	etiqueta_titulo.size = Vector2(640, 32)
	etiqueta_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(etiqueta_titulo)

	etiqueta_ayuda = Juego.crear_etiqueta("Elige la respuesta correcta antes de que toque el suelo.", 16, Color("#bfa8e8"))
	etiqueta_ayuda.position = Vector2(0, 40)
	etiqueta_ayuda.size = Vector2(640, 24)
	etiqueta_ayuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(etiqueta_ayuda)

	var boton_salir = Juego.crear_boton("Salir", 14)
	boton_salir.position = Vector2(8, 10)
	boton_salir.size = Vector2(70, 26)
	boton_salir.focus_mode = Control.FOCUS_NONE
	boton_salir.pressed.connect(func():
		abandonado = true
		terminado.emit()
	)
	add_child(boton_salir)

	etiqueta_puntos = Juego.crear_etiqueta("", 16, Color("#f2c14e"))
	etiqueta_puntos.position = Vector2(380, 14)
	etiqueta_puntos.size = Vector2(250, 24)
	etiqueta_puntos.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(etiqueta_puntos)

	etiqueta_mensaje = Juego.crear_etiqueta("", 16)
	etiqueta_mensaje.position = Vector2(0, 240)
	etiqueta_mensaje.size = Vector2(640, 24)
	etiqueta_mensaje.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(etiqueta_mensaje)

	etiqueta_kana = Juego.crear_etiqueta("", 64)
	etiqueta_kana.size = Vector2(320, 80)
	etiqueta_kana.pivot_offset = Vector2(160, 40)
	etiqueta_kana.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_kana.add_theme_constant_override("outline_size", 10)
	etiqueta_kana.add_theme_color_override("font_outline_color", Color("#2b1d4a"))
	add_child(etiqueta_kana)

	for i in 3:
		var boton = Juego.crear_boton("", 24)
		boton.position = Vector2(110 + i * 150, 292)
		boton.size = Vector2(120, 48)
		boton.pressed.connect(elegir.bind(i))
		add_child(boton)
		botones.append(boton)

	boton_continuar = Juego.crear_boton("Continuar", 20)
	boton_continuar.position = Vector2(250, 292)
	boton_continuar.size = Vector2(140, 44)
	boton_continuar.visible = false
	boton_continuar.pressed.connect(func(): terminado.emit())
	add_child(boton_continuar)

	nueva_ronda()


func nueva_ronda():
	ronda += 1
	respondido = false
	etiqueta_puntos.text = "Ronda " + str(ronda) + "/" + str(rondas) + "  Aciertos: " + str(aciertos)
	etiqueta_mensaje.text = ""

	var dato = kanas[randi() % kanas.size()]
	if kanas.size() > 1:
		while dato.kana == kana_actual:
			dato = kanas[randi() % kanas.size()]
	kana_actual = dato.kana
	es_palabra = dato.has("es")

	var todas = []
	if es_palabra:
		respuesta = dato.es
		for k in kanas:
			if k.has("es") and not todas.has(k.es):
				todas.append(k.es)
		for extra in ["agua", "gato", "casa", "montaña"]:
			if not todas.has(extra):
				todas.append(extra)
	else:
		respuesta = dato.romaji
		todas = ["a", "i", "u", "e", "o"]
		for k in kanas:
			if not k.has("es") and not todas.has(k.romaji):
				todas.append(k.romaji)

	etiqueta_kana.text = kana_actual
	var largo = max(1, kana_actual.length())
	etiqueta_kana.add_theme_font_size_override("font_size", int(min(64, 300 / largo)))
	etiqueta_kana.modulate = Color.WHITE
	etiqueta_kana.scale = Vector2.ONE
	etiqueta_kana.position = Vector2(randf_range(60, 260), 64)

	var opciones = [respuesta]
	todas.shuffle()
	for r in todas:
		if opciones.size() < 3 and not opciones.has(r):
			opciones.append(r)
	opciones.shuffle()

	for i in 3:
		botones[i].text = opciones[i]
		botones[i].disabled = false
		if es_palabra:
			botones[i].position = Vector2(14 + i * 206, 292)
			botones[i].custom_minimum_size = Vector2(196, 48)
			botones[i].size = Vector2(196, 48)
			botones[i].clip_text = true
			Juego.achicar_texto(botones[i], 184, [14, 12, 10])
		else:
			botones[i].position = Vector2(110 + i * 150, 292)
			botones[i].custom_minimum_size = Vector2(120, 48)
			botones[i].size = Vector2(120, 48)
			botones[i].add_theme_font_size_override("font_size", 24)

	caida = create_tween()
	caida.tween_property(etiqueta_kana, "position:y", 188.0, 6.0)
	caida.finished.connect(se_cayo)


func elegir(i):
	if respondido:
		return
	respondido = true
	caida.kill()
	bloquear_botones()
	Juego.hablar(kana_actual)

	if botones[i].text == respuesta:
		aciertos += 1
		if not correctos.has(kana_actual):
			correctos.append(kana_actual)
		Juego.sonido("correcto")
		etiqueta_mensaje.text = "¡Bien! " + explicacion()
		var tween = create_tween()
		tween.tween_property(etiqueta_kana, "scale", Vector2(1.5, 1.5), 0.25)
		tween.parallel().tween_property(etiqueta_kana, "modulate:a", 0.0, 0.4)
	else:
		Juego.sonido("error")
		if not fallados.has(kana_actual):
			fallados.append(kana_actual)
		etiqueta_mensaje.text = "Casi... " + explicacion()
		etiqueta_kana.modulate = Color("#f4a7a0")

	siguiente()


func se_cayo():
	if respondido:
		return
	respondido = true
	bloquear_botones()
	Juego.sonido("error")
	if not fallados.has(kana_actual):
		fallados.append(kana_actual)
	Juego.hablar(kana_actual)
	etiqueta_mensaje.text = "¡Se cayó! " + explicacion()
	siguiente()


func explicacion():
	if es_palabra:
		return kana_actual + " significa «" + respuesta + "»"
	return kana_actual + " se lee «" + respuesta + "»"


func bloquear_botones():
	for boton in botones:
		boton.disabled = true


func siguiente():
	await get_tree().create_timer(1.4).timeout
	if ronda >= rondas:
		terminar()
	else:
		nueva_ronda()


func terminar():
	etiqueta_kana.visible = false
	etiqueta_ayuda.visible = false
	for boton in botones:
		boton.visible = false
	etiqueta_puntos.text = ""

	var mensaje = "¡Acertaste " + str(aciertos) + " de " + str(rondas) + "!"
	if aciertos == rondas:
		mensaje += "  ¡Perfecto!"
		Juego.sonido("logro")
	elif aciertos * 2 >= rondas:
		mensaje += "  ¡Muy bien!"
		Juego.sonido("logro")
	else:
		mensaje += "  Sigue practicando, vas bien."
	etiqueta_mensaje.position = Vector2(0, 150)
	etiqueta_mensaje.add_theme_font_size_override("font_size", 24)
	etiqueta_mensaje.text = mensaje

	boton_continuar.visible = true
	boton_continuar.grab_focus()
