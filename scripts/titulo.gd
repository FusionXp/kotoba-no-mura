extends Node2D

const RUTA = "res://assets/sprites/titulo/"
const RECORRIDO = 960.0

var capas = []
var pan = 1.0
var tiempo = 0.0
var raton = Vector2.ZERO
var estrellas = []
var nubes = []
var nieblas = []
var farolillos = []
var luna
var halo
var tren
var vagones = []
var ruedas = []
var brillo_tren
var chispas
var velocidad_tren = 0.0
var giro_ruedas = 0.0
var reflejo
var hierba
var rama
var petalos
var letras = []
var letras_listas = false
var linea_titulo
var subtitulo
var subtitulo2
var menu
var boton_nueva
var boton_continuar
var panel_creditos
var cinematica
var cinematica_terminada = false
var capa_menu
var cortina


func _ready():
	Juego.reloj_activo = false
	Juego.musica("res://assets/audio/musica/titulo.wav")
	Juego.ambiente("res://assets/audio/ambiente/grillos.wav")
	capa_menu = $Interfaz
	preparar_paisaje()
	preparar_textos()
	preparar_menu()
	crear_panel_creditos(capa_menu)
	cortina = $Interfaz/Cortina
	cortina.color.a = 1.0
	capa_menu.move_child(cortina, capa_menu.get_child_count() - 1)
	empezar_cinematica()


func factor_de(nombre):
	var factores = {"Cielo": 0.25, "Halo": 0.3, "Luna": 0.3, "MontanasLejos": 0.55, "MontanasCerca": 0.75, "Pueblito": 0.85, "Tren": 0.88, "Campos": 1.0, "Reflejo": 1.0, "Hierba": 1.2, "Rama": 1.35}
	if nombre.begins_with("Nube"):
		return 0.35
	if nombre.begins_with("Niebla"):
		return 0.62
	if nombre.begins_with("Farolillo"):
		return 0.85
	return factores.get(nombre, 1.0)


func material_suma():
	var mezcla = CanvasItemMaterial.new()
	mezcla.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return mezcla


func preparar_paisaje():
	$Paisaje.scale = Vector2(1.05, 1.05)
	$Paisaje.position = Vector2(-16, -9)
	for nodo in $Paisaje.get_children():
		var nombre = String(nodo.name)
		capas.append({"nodo": nodo, "base": nodo.position, "factor": factor_de(nombre)})
		if nombre.begins_with("Nube"):
			nubes.append(nodo)
		elif nombre.begins_with("Niebla"):
			nieblas.append(nodo)
		elif nombre.begins_with("Farolillo"):
			farolillos.append(nodo.get_node("Brillo"))
	halo = $Paisaje/Halo
	luna = $Paisaje/Luna
	tren = $Paisaje/Tren
	tren.position.x = -380
	armar_tren()
	reflejo = $Paisaje/Reflejo
	hierba = $Paisaje/Hierba
	rama = $Paisaje/Rama
	for estrella in $Paisaje/Cielo/Estrellas.get_children():
		estrellas.append({"nodo": estrella, "fase": randf() * TAU, "velocidad": randf_range(1.0, 3.0)})

	var luciernagas = CPUParticles2D.new()
	luciernagas.texture = load(RUTA + "luciernaga.png")
	luciernagas.amount = 26
	luciernagas.lifetime = 6.0
	luciernagas.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	luciernagas.emission_rect_extents = Vector2(320, 30)
	luciernagas.direction = Vector2(0, -1)
	luciernagas.spread = 180.0
	luciernagas.gravity = Vector2(0, -3)
	luciernagas.initial_velocity_min = 3.0
	luciernagas.initial_velocity_max = 10.0
	luciernagas.color_ramp = rampa_suave(Color(1, 1, 0.7))
	luciernagas.material = material_suma()
	var nodo_luciernagas = Node2D.new()
	nodo_luciernagas.name = "Luciernagas"
	nodo_luciernagas.position = Vector2(320, 300)
	nodo_luciernagas.add_child(luciernagas)
	$Paisaje.add_child(nodo_luciernagas)
	$Paisaje.move_child(nodo_luciernagas, hierba.get_index())
	capas.append({"nodo": nodo_luciernagas, "base": Vector2(320, 300), "factor": 1.0})

	petalos = CPUParticles2D.new()
	petalos.texture = load(RUTA + "petalo.png")
	petalos.amount = 34
	petalos.lifetime = 9.0
	petalos.position = Vector2(140, 40)
	petalos.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	petalos.emission_rect_extents = Vector2(120, 30)
	petalos.direction = Vector2(1, 0.35)
	petalos.spread = 25.0
	petalos.gravity = Vector2(0, 7)
	petalos.initial_velocity_min = 18.0
	petalos.initial_velocity_max = 36.0
	petalos.angular_velocity_min = -120.0
	petalos.angular_velocity_max = 120.0
	petalos.scale_amount_min = 1.4
	petalos.scale_amount_max = 2.4
	petalos.color_ramp = rampa_suave(Color(1, 1, 1))
	petalos.emitting = false
	add_child(petalos)


func rampa_suave(color):
	var rampa = Gradient.new()
	rampa.set_color(0, Color(color, 0))
	rampa.set_color(1, Color(color, 0))
	rampa.add_point(0.15, Color(color, 1))
	rampa.add_point(0.8, Color(color, 1))
	return rampa


func preparar_textos():
	letras = [$Interfaz/Letra1, $Interfaz/Letra2, $Interfaz/Letra3, $Interfaz/Letra4]
	for letra in letras:
		letra.modulate.a = 0.0
		letra.position.y = 20
	linea_titulo = $Interfaz/Linea
	linea_titulo.position.x = 320
	linea_titulo.size.x = 0
	subtitulo = $Interfaz/Subtitulo
	subtitulo.modulate.a = 0.0
	subtitulo.position.y = 96
	subtitulo2 = $Interfaz/Subtitulo2
	subtitulo2.modulate.a = 0.0


func preparar_menu():
	menu = $Interfaz/Menu
	menu.visible = false
	boton_nueva = $Interfaz/Menu/NuevaPartida
	boton_continuar = $Interfaz/Menu/CargarPartida
	var acciones = {"NuevaPartida": nueva_partida, "CargarPartida": continuar, "Opciones": abrir_opciones, "Creditos": abrir_creditos, "Salir": salir}
	for boton in menu.get_children():
		Juego.estilizar_boton(boton, 16)
		boton.pressed.connect(acciones[String(boton.name)])
	boton_continuar.disabled = not Juego.existe_partida()
	if OS.has_feature("web"):
		$Interfaz/Menu/Salir.visible = false


func empezar_cinematica():
	cinematica = create_tween()
	cinematica.tween_property(cortina, "color:a", 0.0, 2.0).set_trans(Tween.TRANS_SINE)
	cinematica.parallel().tween_property(self, "pan", 0.0, 7.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_delay(0.8)
	cinematica.parallel().tween_callback(estrella_fugaz).set_delay(2.0)
	cinematica.parallel().tween_callback(empezar_petalos).set_delay(4.5)
	cinematica.parallel().tween_callback(Juego.sonido.bind("tren")).set_delay(5.0)
	cinematica.parallel().tween_callback(arrancar_tren).set_delay(5.0)
	for i in letras.size():
		var espera = 6.2 + i * 0.3
		letras[i].scale = Vector2(1.6, 1.6)
		cinematica.parallel().tween_property(letras[i], "modulate:a", 1.0, 0.6).set_delay(espera)
		cinematica.parallel().tween_property(letras[i], "scale", Vector2.ONE, 0.8).set_delay(espera).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		cinematica.parallel().tween_property(letras[i], "position:y", 10.0, 0.8).set_delay(espera).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	cinematica.parallel().tween_property(linea_titulo, "position:x", 200.0, 0.9).set_delay(7.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	cinematica.parallel().tween_property(linea_titulo, "size:x", 240.0, 0.9).set_delay(7.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	cinematica.parallel().tween_property(subtitulo, "modulate:a", 1.0, 0.9).set_delay(7.9)
	cinematica.parallel().tween_property(subtitulo, "position:y", 88.0, 0.9).set_delay(7.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	cinematica.parallel().tween_property(subtitulo2, "modulate:a", 1.0, 0.9).set_delay(8.4)
	cinematica.parallel().tween_callback(brillo_titulo).set_delay(8.8)
	cinematica.tween_callback(mostrar_menu)


func armar_tren():
	tren.texture = null
	brillo_tren = Sprite2D.new()
	brillo_tren.texture = load(RUTA + "tren_brillo.png")
	brillo_tren.centered = false
	brillo_tren.position = Vector2(0, 17)
	brillo_tren.scale = Vector2(171.0 / 64.0, 1.0)
	brillo_tren.material = material_suma()
	tren.add_child(brillo_tren)
	var piezas = ["tren_vagon", "tren_vagon2", "tren_frente"]
	for i in piezas.size():
		var vagon = Sprite2D.new()
		vagon.texture = load(RUTA + piezas[i] + ".png")
		vagon.centered = false
		vagon.position = Vector2(i * 57, -3)
		tren.add_child(vagon)
		vagones.append(vagon)
		for x in [4, 39]:
			var rueda = Sprite2D.new()
			rueda.texture = load(RUTA + "tren_ruedas.png")
			rueda.hframes = 2
			rueda.centered = false
			rueda.position = Vector2(i * 57 + x, 15)
			tren.add_child(rueda)
			ruedas.append(rueda)
	# chispitas del cable sobre el pantografo
	chispas = CPUParticles2D.new()
	chispas.texture = load(RUTA + "estrella.png")
	chispas.position = Vector2(140, -3)
	chispas.amount = 5
	chispas.lifetime = 0.35
	chispas.one_shot = true
	chispas.explosiveness = 0.9
	chispas.emitting = false
	chispas.direction = Vector2(-1, -0.5)
	chispas.spread = 50.0
	chispas.initial_velocity_min = 10.0
	chispas.initial_velocity_max = 25.0
	chispas.gravity = Vector2(0, 30)
	chispas.color = Color(0.8, 0.9, 1.0)
	chispas.material = material_suma()
	tren.add_child(chispas)
	tren.move_child(tren.get_node("LuzTren"), -1)


func arrancar_tren():
	tren.position.x = -380
	velocidad_tren = 260.0
	var tween = create_tween()
	tween.tween_property(self, "velocidad_tren", 80.0, 3.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "velocidad_tren", 250.0, 3.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)


func mover_tren(delta):
	tren.position.x += velocidad_tren * delta
	giro_ruedas += delta * velocidad_tren / 40.0
	# cada vagon rebota un poquito, como cuando pasa por las juntas de la via
	for i in vagones.size():
		vagones[i].position.y = -3 + round(sin(giro_ruedas * 2.5 - i * 1.4) * 0.55)
	var cuadro = int(giro_ruedas * 2.0) % 2
	for rueda in ruedas:
		rueda.frame = cuadro
	brillo_tren.modulate.a = 0.75 + 0.25 * sin(tiempo * 11.0)
	var luz = tren.get_node("LuzTren")
	luz.modulate.a = 0.85 + 0.15 * sin(tiempo * 7.0)
	luz.position.y = -6 + vagones[2].position.y + 3
	if randf() < 0.02:
		chispas.restart()


func estrella_fugaz():
	var linea = Line2D.new()
	linea.width = 2.0
	linea.default_color = Color(1, 1, 1, 0.9)
	var gradiente = Gradient.new()
	gradiente.set_color(0, Color(1, 1, 1, 0))
	gradiente.set_color(1, Color(1, 1, 1, 1))
	linea.gradient = gradiente
	linea.add_point(Vector2(0, 0))
	linea.add_point(Vector2(46, 18))
	linea.position = Vector2(120, 60)
	add_child(linea)
	var tween = create_tween()
	tween.tween_property(linea, "position", Vector2(420, 180), 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(linea, "modulate:a", 0.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(linea.queue_free)


func brillo_titulo():
	for i in letras.size():
		var tween = create_tween()
		tween.tween_interval(i * 0.08)
		tween.tween_property(letras[i], "modulate", Color(1.6, 1.45, 1.1), 0.18)
		tween.tween_property(letras[i], "modulate", Color.WHITE, 0.5)
	letras_listas = true


func empezar_petalos():
	petalos.emitting = true


func mostrar_menu():
	if cinematica_terminada:
		return
	cinematica_terminada = true
	letras_listas = true
	petalos.emitting = true
	menu.visible = true
	menu.modulate.a = 1.0
	menu.position.y = 166
	var tween = create_tween()
	tween.tween_property(menu, "position:y", 150.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var botones = menu.get_children()
	for i in botones.size():
		botones[i].modulate.a = 0.0
		var t = create_tween()
		t.tween_interval(i * 0.09)
		t.tween_property(botones[i], "modulate:a", 1.0, 0.4)
	boton_nueva.grab_focus()


func _unhandled_input(event):
	if event is InputEventMouseMotion:
		raton = (event.position - Vector2(320, 180)) / Vector2(320, 180)


func _process(delta):
	tiempo += delta
	if velocidad_tren > 0.0 and tren.position.x < 820.0:
		mover_tren(delta)
	for capa in capas:
		var f = capa.factor
		var y = capa.base.y + pan * RECORRIDO * f + sin(tiempo * 0.4) * 1.5 * f
		var x = capa.base.x - raton.x * 6.0 * f
		if capa.nodo == tren:
			x = tren.position.x
		capa.nodo.position = Vector2(x, y - raton.y * 3.0 * f)

	for e in estrellas:
		e.nodo.modulate.a = 0.35 + 0.65 * abs(sin(tiempo * e.velocidad + e.fase))
	for nube in nubes:
		for capa in capas:
			if capa.nodo == nube:
				capa.base.x += 5 * delta
				if capa.base.x > 680:
					capa.base.x = -140
	for capa in capas:
		if nieblas.has(capa.nodo):
			capa.base.x -= 8 * delta
			if capa.base.x < -640:
				capa.base.x += 1280
	halo.modulate.a = 0.85 + 0.15 * sin(tiempo * 1.3)
	for i in farolillos.size():
		farolillos[i].modulate.a = 0.75 + 0.25 * sin(tiempo * 6.0 + i * 1.7) * sin(tiempo * 2.3 + i)
	reflejo.scale.x = 2.0 + 0.25 * sin(tiempo * 2.0)
	reflejo.modulate.a = 0.75 + 0.25 * sin(tiempo * 3.1)
	hierba.skew = sin(tiempo * 1.1) * 0.05
	rama.rotation = sin(tiempo * 0.8) * 0.025
	if letras_listas:
		for i in letras.size():
			letras[i].position.y = 10.0 + sin(tiempo * 1.6 + i * 0.7) * 2.0


func crear_panel_creditos(capa):
	panel_creditos = Juego.crear_panel(Vector2(130, 158), Vector2(380, 194))
	panel_creditos.visible = false
	capa.add_child(panel_creditos)

	var texto = "Kotoba no Mura - versión 0.1\n"
	texto += "Creado por Joel Serrano\n"
	texto += "Fuente: DotGothic16\n"
	texto += "(SIL Open Font License)\n"
	texto += "Hecho con Godot Engine\n"
	texto += "¡Gracias por jugar!"
	var etiqueta = Juego.crear_etiqueta(texto, 16, Color("#4a2e1e"))
	etiqueta.position = Vector2(10, 10)
	etiqueta.size = Vector2(360, 136)
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel_creditos.add_child(etiqueta)

	var volver = Juego.crear_boton("Volver")
	volver.position = Vector2(140, 154)
	volver.size = Vector2(100, 30)
	volver.pressed.connect(cerrar_paneles)
	panel_creditos.add_child(volver)


func nueva_partida():
	abrir_ranuras("nueva")


func continuar():
	abrir_ranuras("cargar")


func abrir_ranuras(modo):
	menu.visible = false
	var ranuras = preload("res://scripts/panel_ranuras.gd").new()
	capa_menu.add_child(ranuras)
	ranuras.iniciar(modo)
	ranuras.cerrado.connect(func():
		ranuras.queue_free()
		menu.visible = true
		boton_nueva.grab_focus()
	)
	ranuras.elegida.connect(func(numero):
		if modo == "nueva":
			Juego.ranura_actual = numero
			Juego.datos = Juego.datos_nuevos()
			Juego.cambiar_escena("res://escenas/ui/crear_personaje.tscn")
		elif Juego.cargar(numero):
			Juego.cambiar_escena(Juego.datos.escena)
	)


func abrir_opciones():
	menu.visible = false
	var opciones = preload("res://scripts/panel_opciones.gd").new()
	capa_menu.add_child(opciones)
	opciones.cerrado.connect(func():
		opciones.queue_free()
		menu.visible = true
		boton_nueva.grab_focus()
	)


func abrir_creditos():
	menu.visible = false
	panel_creditos.visible = true


func cerrar_paneles():
	panel_creditos.visible = false
	menu.visible = true
	boton_nueva.grab_focus()


func salir():
	get_tree().quit()
