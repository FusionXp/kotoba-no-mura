extends Node2D

const CURSO = preload("res://datos/lecciones/curso.gd")

var etiqueta
var ya_salio = false


func _ready():
	Juego.reloj_activo = false
	Juego.musica("res://assets/audio/musica/titulo.wav")
	for nombre in ["cielo", "montanas_lejos", "montanas_cerca", "campos"]:
		var sprite = Sprite2D.new()
		sprite.texture = load("res://assets/sprites/titulo/" + nombre + ".png")
		sprite.centered = false
		sprite.scale = Vector2(2, 2)
		if nombre == "cielo":
			sprite.position.y = -240
		add_child(sprite)

	var petalos = CPUParticles2D.new()
	petalos.texture = load("res://assets/sprites/titulo/petalo.png")
	petalos.amount = 40
	petalos.lifetime = 10.0
	petalos.position = Vector2(360, -10)
	petalos.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	petalos.emission_rect_extents = Vector2(380, 4)
	petalos.direction = Vector2(-0.5, 1)
	petalos.gravity = Vector2(0, 6)
	petalos.initial_velocity_min = 20.0
	petalos.initial_velocity_max = 40.0
	petalos.scale_amount_min = 1.5
	petalos.scale_amount_max = 2.5
	add_child(petalos)

	var capa = CanvasLayer.new()
	add_child(capa)
	var fondo = ColorRect.new()
	fondo.color = Color(0.07, 0.05, 0.12, 0.55)
	fondo.size = Vector2(640, 360)
	capa.add_child(fondo)

	etiqueta = Juego.crear_etiqueta("", 20)
	etiqueta.position = Vector2(40, 60)
	etiqueta.size = Vector2(560, 220)
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	etiqueta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiqueta.add_theme_constant_override("outline_size", 8)
	etiqueta.add_theme_color_override("font_outline_color", Color("#2b1d4a"))
	etiqueta.modulate.a = 0.0
	capa.add_child(etiqueta)

	contar_final()


func contar_final():
	var palabras = 0
	for id in Juego.datos.lecciones:
		palabras += CURSO.LECCIONES[id].items.size()
	var nombre = Juego.datos.nombre
	var textos = [
		"あけましておめでとう、" + nombre + "。",
		"Llegaste a Kotobamura sin entender ni una palabra.",
		"Hoy hablas con Kenta, Hana, Tanaka, Daisuke, Yuki y Mori.",
		"Aprendiste " + str(palabras) + " letras y palabras en " + str(Juego.datos.lecciones.size()) + " lecciones.",
		"Tu casa ya no está sola. El pueblo volvió a tener vida.",
		"Y todo empezó con cinco vocales: あ い う え お.",
	]
	var romance = preload("res://datos/romance.gd")
	if Juego.datos.pareja != "":
		textos.append_array(romance.FINALES[Juego.datos.pareja].con)
	else:
		textos.append("Elegiste la amistad: todo el pueblo es tu familia.")
	for id in romance.FINALES:
		if id != Juego.datos.pareja:
			textos.append(romance.FINALES[id].sin)
	textos.append_array([
		"言葉の村\nKotoba no Mura\n\nCreado por Joel Serrano",
		"Fuente: DotGothic16 (SIL Open Font License)\nHecho con Godot Engine",
		"おわり\n\nPuedes seguir jugando: llegó gente nueva al pueblo y empieza el nivel N4.",
	])
	await get_tree().create_timer(1.0).timeout
	for texto in textos:
		etiqueta.text = texto
		var tween = create_tween()
		tween.tween_property(etiqueta, "modulate:a", 1.0, 1.0)
		tween.tween_interval(3.2)
		tween.tween_property(etiqueta, "modulate:a", 0.0, 0.8)
		await tween.finished
	volver()


func _unhandled_input(event):
	if event is InputEventKey and event.is_pressed() and event.keycode == KEY_ESCAPE:
		volver()


func volver():
	if ya_salio:
		return
	ya_salio = true
	Juego.datos.escena = "res://escenas/mapas/pueblo.tscn"
	Juego.datos.x = 100.0
	Juego.datos.y = 300.0
	Juego.cambiar_escena("res://escenas/mapas/pueblo.tscn")
