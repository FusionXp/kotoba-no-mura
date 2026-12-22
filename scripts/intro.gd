extends Node2D

var etiqueta
var ya_salio = false


func _ready():
	Juego.reproductor_musica.stop()
	var capa = CanvasLayer.new()
	add_child(capa)

	var fondo = ColorRect.new()
	fondo.color = Color("#120e20")
	fondo.size = Vector2(640, 360)
	capa.add_child(fondo)

	etiqueta = Juego.crear_etiqueta("", 20)
	etiqueta.position = Vector2(60, 100)
	etiqueta.size = Vector2(520, 160)
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	etiqueta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiqueta.modulate.a = 0.0
	capa.add_child(etiqueta)

	var aviso = Juego.crear_etiqueta("Toca o pulsa una tecla para saltar", 16, Color(1, 1, 1, 0.4))
	aviso.position = Vector2(0, 336)
	aviso.size = Vector2(632, 20)
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	capa.add_child(aviso)

	contar_historia()


func contar_historia():
	var nombre = Juego.datos.nombre
	var textos = [
		"Siempre soñaste con vivir en Japón, " + nombre + ".",
		"Un día encontraste un anuncio en internet:\n«Se vende casa en Kotobamura. Precio: casi nada.»",
		"No sabes japonés. No conoces a nadie.\nPero compraste la casa de todas formas.",
		"Dejaste " + Juego.datos.pais + " y tomaste un avión... y luego un tren muy, muy largo.",
		"ことばむら\nKotobamura - Primavera, día 1",
	]
	await get_tree().create_timer(0.5).timeout
	Juego.sonido("tren")
	for texto in textos:
		etiqueta.text = texto
		var tween = create_tween()
		tween.tween_property(etiqueta, "modulate:a", 1.0, 0.8)
		tween.tween_interval(2.8)
		tween.tween_property(etiqueta, "modulate:a", 0.0, 0.6)
		await tween.finished
	ir_al_pueblo()


func _unhandled_input(event):
	if event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch:
		if event.is_pressed():
			get_viewport().set_input_as_handled()
			ir_al_pueblo()


func ir_al_pueblo():
	if ya_salio:
		return
	ya_salio = true
	Juego.cambiar_escena("res://escenas/mapas/pueblo.tscn")
