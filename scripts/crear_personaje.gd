extends Node2D

const CAFE = Color(0.29, 0.18, 0.118)
const GRIS = Color(0.54, 0.48, 0.42)

var panel
var campo_nombre
var etiqueta_katakana
var boton_empezar
var grupos = {}
var selectores = {}
var personaje
var capas = []
var tiempo = 0.0
var cuadro = 0
var direccion = 0


func _ready():
	Juego.musica("res://assets/audio/musica/titulo.wav")
	crear_fondo()

	var capa = CanvasLayer.new()
	add_child(capa)
	panel = Juego.crear_panel(Vector2(12, 10), Vector2(388, 340))
	capa.add_child(panel)

	var titulo = Juego.crear_etiqueta("Crea tu personaje", 24, CAFE)
	titulo.position = Vector2(16, 4)
	panel.add_child(titulo)

	var pregunta = Juego.crear_etiqueta("¿Cómo te llamas?", 16, CAFE)
	pregunta.position = Vector2(16, 34)
	panel.add_child(pregunta)

	campo_nombre = Juego.crear_campo_texto()
	campo_nombre.position = Vector2(16, 54)
	campo_nombre.size = Vector2(190, 30)
	campo_nombre.max_length = 12
	campo_nombre.placeholder_text = "Tu nombre"
	campo_nombre.text = Juego.datos.nombre
	campo_nombre.text_changed.connect(nombre_cambiado)
	campo_nombre.text_submitted.connect(func(_texto): empezar())
	panel.add_child(campo_nombre)

	var en_japones = Juego.crear_etiqueta("En japonés:", 16, GRIS)
	en_japones.position = Vector2(222, 34)
	panel.add_child(en_japones)

	etiqueta_katakana = Juego.crear_etiqueta("", 24, Color("#d9472b"))
	etiqueta_katakana.position = Vector2(222, 54)
	panel.add_child(etiqueta_katakana)

	crear_fila_colores("Piel", 96, Juego.colores_piel, "piel")
	crear_selector("Peinado", 130, Juego.peinados, "peinado")
	crear_fila_colores("Pelo", 164, Juego.colores_pelo, "pelo")
	crear_selector("Ropa", 198, Juego.estilos_ropa, "estilo_ropa")
	crear_fila_colores("Color", 232, Juego.colores_ropa, "ropa")
	crear_fila_colores("Pantalón", 266, Juego.colores_pantalon, "pantalon")
	crear_selector("Accesorio", 300, Juego.accesorios, "accesorio")

	crear_vista_previa(capa)

	var pregunta_pais = Juego.crear_etiqueta("¿De dónde vienes?", 16, Color("#fff3d6"))
	pregunta_pais.add_theme_constant_override("outline_size", 6)
	pregunta_pais.add_theme_color_override("font_outline_color", Color("#2b1d4a"))
	pregunta_pais.position = Vector2(420, 232)
	capa.add_child(pregunta_pais)

	var lista_paises = Juego.crear_lista(Juego.paises)
	lista_paises.position = Vector2(420, 254)
	lista_paises.size = Vector2(200, 30)
	lista_paises.selected = max(0, Juego.paises.find(Juego.datos.pais))
	lista_paises.item_selected.connect(pais_elegido)
	capa.add_child(lista_paises)

	boton_empezar = Juego.crear_boton("¡Empezar!", 20)
	boton_empezar.position = Vector2(420, 302)
	boton_empezar.size = Vector2(200, 40)
	boton_empezar.pressed.connect(empezar)
	capa.add_child(boton_empezar)

	nombre_cambiado(campo_nombre.text)
	campo_nombre.grab_focus()


func crear_fondo():
	for nombre in ["cielo", "montanas_lejos", "campos"]:
		var sprite = Sprite2D.new()
		sprite.texture = load("res://assets/sprites/titulo/" + nombre + ".png")
		sprite.centered = false
		sprite.scale = Vector2(2, 2)
		add_child(sprite)


func crear_vista_previa(capa):
	var marco = Juego.crear_panel(Vector2(420, 10), Vector2(200, 214))
	capa.add_child(marco)
	var etiqueta = Juego.crear_etiqueta("Vista previa", 16, CAFE)
	etiqueta.position = Vector2(0, 6)
	etiqueta.size = Vector2(200, 24)
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	marco.add_child(etiqueta)
	var fondo = ColorRect.new()
	fondo.color = Color("#6ab04c")
	fondo.position = Vector2(12, 32)
	fondo.size = Vector2(176, 170)
	marco.add_child(fondo)
	var suelo = Node2D.new()
	suelo.position = Vector2(520, 200)
	suelo.scale = Vector2(5, 5)
	capa.add_child(suelo)
	var sombra = Sprite2D.new()
	sombra.texture = load("res://assets/sprites/personajes/sombra.png")
	sombra.position = Vector2(0, -1)
	suelo.add_child(sombra)
	personaje = Node2D.new()
	suelo.add_child(personaje)
	actualizar_vista()


func crear_fila_colores(texto, y, colores, clave):
	var etiqueta = Juego.crear_etiqueta(texto, 16, CAFE)
	etiqueta.position = Vector2(16, y)
	panel.add_child(etiqueta)
	var botones = []
	for i in colores.size():
		var boton = Button.new()
		boton.position = Vector2(118 + i * 40, y + 2)
		boton.size = Vector2(22, 20)
		boton.focus_mode = Control.FOCUS_NONE
		boton.pressed.connect(elegir_color.bind(clave, i))
		panel.add_child(boton)
		botones.append(boton)
	grupos[clave] = {"botones": botones, "colores": colores}
	marcar(clave)


func crear_selector(texto, y, opciones, clave):
	var etiqueta = Juego.crear_etiqueta(texto, 16, CAFE)
	etiqueta.position = Vector2(16, y)
	panel.add_child(etiqueta)

	var anterior = Juego.crear_boton("<", 14)
	anterior.position = Vector2(118, y)
	anterior.size = Vector2(30, 24)
	anterior.focus_mode = Control.FOCUS_NONE
	anterior.pressed.connect(cambiar_opcion.bind(clave, -1))
	panel.add_child(anterior)

	var valor = Juego.crear_etiqueta("", 16, CAFE)
	valor.position = Vector2(152, y)
	valor.size = Vector2(150, 24)
	valor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(valor)

	var siguiente = Juego.crear_boton(">", 14)
	siguiente.position = Vector2(306, y)
	siguiente.size = Vector2(30, 24)
	siguiente.focus_mode = Control.FOCUS_NONE
	siguiente.pressed.connect(cambiar_opcion.bind(clave, 1))
	panel.add_child(siguiente)

	selectores[clave] = {"etiqueta": valor, "opciones": opciones}
	valor.text = opciones[int(Juego.datos[clave]) % opciones.size()]


func cambiar_opcion(clave, paso):
	var selector = selectores[clave]
	var total = selector.opciones.size()
	var nuevo = (int(Juego.datos[clave]) + paso + total) % total
	Juego.datos[clave] = nuevo
	selector.etiqueta.text = selector.opciones[nuevo]
	actualizar_vista()


func estilo_color(color, elegido):
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = color
	estilo.set_corner_radius_all(4)
	estilo.set_border_width_all(2)
	estilo.border_color = Color("#5a3a26")
	if elegido:
		estilo.border_color = Color("#d9472b")
		estilo.set_border_width_all(3)
		estilo.set_expand_margin_all(3)
	return estilo


func marcar(clave):
	var grupo = grupos[clave]
	for i in grupo.botones.size():
		var elegido = i == int(Juego.datos[clave])
		var boton = grupo.botones[i]
		boton.add_theme_stylebox_override("normal", estilo_color(grupo.colores[i], elegido))
		boton.add_theme_stylebox_override("hover", estilo_color(grupo.colores[i].lightened(0.15), elegido))
		boton.add_theme_stylebox_override("pressed", estilo_color(grupo.colores[i], true))


func elegir_color(clave, i):
	Juego.datos[clave] = i
	Juego.sonido("boton")
	marcar(clave)
	actualizar_vista()


func actualizar_vista():
	for hijo in personaje.get_children():
		hijo.queue_free()
	capas = Juego.agregar_capas_jugador(personaje, Juego.datos)


func nombre_cambiado(texto):
	Juego.datos.nombre = texto.strip_edges()
	etiqueta_katakana.text = Juego.nombre_en_katakana(Juego.datos.nombre)
	boton_empezar.disabled = Juego.datos.nombre == ""


func pais_elegido(indice):
	Juego.datos.pais = Juego.paises[indice]


func empezar():
	if Juego.datos.nombre == "":
		return
	Juego.datos.paso = 0
	Juego.guardar()
	Juego.cambiar_escena("res://escenas/ui/intro.tscn")


func _process(delta):
	tiempo += delta
	if tiempo > 0.13:
		tiempo = 0.0
		cuadro = (cuadro + 1) % 16
		if cuadro == 0:
			direccion = (direccion + 1) % 4
	var cuadro_real = [1, 2, 3, 4][cuadro % 4]
	for capa in capas:
		capa.frame = direccion * 5 + cuadro_real
