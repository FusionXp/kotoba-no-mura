extends CanvasLayer

signal elegida(numero)
signal cerrado

const CAFE = Color(0.29, 0.18, 0.118)
const GRIS = Color(0.54, 0.48, 0.42)

var modo = "cargar"
var confirmar = 0
var tarjetas = []


func _ready():
	layer = 30


func iniciar(nuevo_modo):
	modo = nuevo_modo

	var fondo = ColorRect.new()
	fondo.color = Color(0, 0, 0, 0.55)
	fondo.size = Vector2(640, 360)
	add_child(fondo)

	var panel = Juego.crear_panel(Vector2(70, 16), Vector2(500, 328))
	add_child(panel)

	var titulo = Juego.crear_etiqueta("", 24, CAFE)
	titulo.position = Vector2(0, 8)
	titulo.size = Vector2(500, 32)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if modo == "cargar":
		titulo.text = "Cargar partida"
	elif modo == "guardar":
		titulo.text = "Guardar partida"
	else:
		titulo.text = "Nueva partida: elige una ranura"
	panel.add_child(titulo)

	for numero in range(1, Juego.RANURAS + 1):
		tarjetas.append(crear_tarjeta(panel, numero))

	var volver = Juego.crear_boton("Volver", 18)
	volver.position = Vector2(190, 286)
	volver.size = Vector2(120, 32)
	volver.pressed.connect(func(): cerrado.emit())
	panel.add_child(volver)

	actualizar()
	volver.grab_focus()


func crear_tarjeta(panel, numero):
	var boton = Button.new()
	boton.position = Vector2(20, 46 + (numero - 1) * 78)
	boton.size = Vector2(460, 70)
	boton.focus_mode = Control.FOCUS_ALL
	boton.add_theme_stylebox_override("normal", Juego.crear_estilo(Color("#f6e6c8"), Color("#8b5a3c")))
	boton.add_theme_stylebox_override("hover", Juego.crear_estilo(Color("#fbefd8"), Color("#d9472b")))
	boton.add_theme_stylebox_override("pressed", Juego.crear_estilo(Color("#ead2aa"), Color("#d9472b")))
	boton.add_theme_stylebox_override("focus", Juego.crear_estilo(Color(0, 0, 0, 0), Color("#f2c14e")))
	boton.add_theme_stylebox_override("disabled", Juego.crear_estilo(Color("#e8dcc8"), Color("#b8a890")))
	boton.pressed.connect(elegir.bind(numero))
	panel.add_child(boton)

	var personaje = Node2D.new()
	personaje.position = Vector2(36, 67)
	personaje.scale = Vector2(2, 2)
	boton.add_child(personaje)

	var linea1 = Juego.crear_etiqueta("", 20, CAFE)
	linea1.position = Vector2(72, 4)
	boton.add_child(linea1)
	var linea2 = Juego.crear_etiqueta("", 16, GRIS)
	linea2.position = Vector2(72, 28)
	boton.add_child(linea2)
	var linea3 = Juego.crear_etiqueta("", 16, GRIS)
	linea3.position = Vector2(72, 46)
	boton.add_child(linea3)

	return {"boton": boton, "personaje": personaje, "linea1": linea1, "linea2": linea2, "linea3": linea3}


func actualizar():
	for i in tarjetas.size():
		var numero = i + 1
		var tarjeta = tarjetas[i]
		var info = Juego.leer_ranura(numero)
		if info == null:
			tarjeta.personaje.visible = false
			tarjeta.linea1.text = "Ranura " + str(numero) + "  -  Vacía"
			tarjeta.linea2.text = ""
			tarjeta.linea3.text = ""
			tarjeta.boton.disabled = modo == "cargar"
		else:
			tarjeta.personaje.visible = true
			for hijo in tarjeta.personaje.get_children():
				hijo.queue_free()
			Juego.agregar_capas_jugador(tarjeta.personaje, info)
			tarjeta.linea1.text = "Ranura " + str(numero) + "  -  " + str(info.get("nombre", ""))
			var paso = int(info.get("paso", 0))
			tarjeta.linea2.text = "Cap. " + str(Juego.capitulo_de(paso)) + ": " + Juego.texto_objetivo(paso)
			tarjeta.linea2.clip_text = true
			tarjeta.linea2.size = Vector2(380, 20)
			var fecha = str(info.get("guardado", ""))
			if fecha == "":
				tarjeta.linea3.text = ""
			else:
				tarjeta.linea3.text = "Guardado: " + fecha.substr(0, 16)
			tarjeta.boton.disabled = false


func elegir(numero):
	if modo != "cargar" and Juego.existe_ranura(numero) and confirmar != numero:
		confirmar = numero
		tarjetas[numero - 1].linea3.text = "¿Sobrescribir esta partida? Toca otra vez."
		tarjetas[numero - 1].linea3.add_theme_color_override("font_color", Color("#d9472b"))
		return
	elegida.emit(numero)
