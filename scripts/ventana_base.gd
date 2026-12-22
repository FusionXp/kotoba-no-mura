extends CanvasLayer

signal terminado(resultado)

var panel
var etiqueta_titulo
var etiqueta_grande
var etiqueta_texto
var caja_botones
var boton_salir


func armar(titulo, color_fondo = Color(0.1, 0.12, 0.22, 0.95)):
	layer = 25
	var fondo = ColorRect.new()
	fondo.color = color_fondo
	fondo.size = Vector2(640, 360)
	add_child(fondo)
	etiqueta_titulo = Juego.crear_etiqueta(titulo, 22)
	etiqueta_titulo.position = Vector2(0, 10)
	etiqueta_titulo.size = Vector2(640, 30)
	etiqueta_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(etiqueta_titulo)
	etiqueta_grande = Juego.crear_etiqueta("", 40)
	etiqueta_grande.position = Vector2(20, 60)
	etiqueta_grande.size = Vector2(600, 60)
	etiqueta_grande.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_grande.add_theme_constant_override("outline_size", 8)
	etiqueta_grande.add_theme_color_override("font_outline_color", Color("#2b1d4a"))
	add_child(etiqueta_grande)
	etiqueta_texto = Juego.crear_etiqueta("", 16)
	etiqueta_texto.position = Vector2(40, 124)
	etiqueta_texto.size = Vector2(560, 70)
	etiqueta_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(etiqueta_texto)
	caja_botones = VBoxContainer.new()
	caja_botones.position = Vector2(170, 196)
	caja_botones.size = Vector2(300, 120)
	caja_botones.add_theme_constant_override("separation", 6)
	add_child(caja_botones)
	boton_salir = Juego.crear_boton("Salir", 16)
	boton_salir.position = Vector2(540, 320)
	boton_salir.size = Vector2(84, 28)
	add_child(boton_salir)


func poner_opciones(textos, funcion):
	for hijo in caja_botones.get_children():
		hijo.queue_free()
	var primero = null
	for i in textos.size():
		var boton = Juego.crear_boton(textos[i], 18)
		boton.custom_minimum_size = Vector2(300, 32)
		boton.clip_text = true
		boton.pressed.connect(funcion.bind(i))
		caja_botones.add_child(boton)
		Juego.achicar_texto(boton, 284, [18, 16, 14, 12])
		if primero == null:
			primero = boton


func limpiar_opciones():
	for hijo in caja_botones.get_children():
		hijo.queue_free()


func mezclar(correcta, incorrectas):
	var lista = [correcta]
	lista.append_array(incorrectas)
	lista.shuffle()
	return lista


func esperar(segundos):
	await get_tree().create_timer(segundos).timeout
