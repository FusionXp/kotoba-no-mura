extends CanvasLayer

signal elegido(indice)

var botones = []


func iniciar(opciones, pregunta = ""):
	layer = 40
	Juego.crear_fondo_oscuro(self).color = Color(0, 0, 0, 0.3)
	var alto = 24 + opciones.size() * 38
	var y_panel = 300 - alto
	if pregunta != "":
		alto += 34
		y_panel = 300 - alto
	var panel = Juego.crear_panel(Vector2(170, max(8, y_panel)), Vector2(300, alto))
	add_child(panel)
	var y = 12
	if pregunta != "":
		var etiqueta = Juego.crear_etiqueta(pregunta, 16, Color("#4a2e1e"))
		etiqueta.position = Vector2(12, 8)
		etiqueta.size = Vector2(276, 28)
		etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		etiqueta.clip_text = true
		panel.add_child(etiqueta)
		Juego.achicar_texto(etiqueta, 272)
		y = 42
	for i in opciones.size():
		var boton = Juego.crear_boton(opciones[i], 16)
		boton.position = Vector2(14, y + i * 38)
		boton.size = Vector2(272, 32)
		boton.clip_text = true
		boton.pressed.connect(func(): elegido.emit(i))
		panel.add_child(boton)
		Juego.achicar_texto(boton, 256)
		botones.append(boton)
	botones[0].grab_focus()


func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		elegido.emit(botones.size() - 1)
