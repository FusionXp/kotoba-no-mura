extends CanvasLayer

signal cerrado

const CAFE = Color(0.29, 0.18, 0.118)
const GRIS = Color(0.54, 0.48, 0.42)

var etiqueta_musica
var etiqueta_efectos
var boton_voz
var boton_completa
var lista_resoluciones


func _ready():
	layer = 30

	var fondo = ColorRect.new()
	fondo.color = Color(0, 0, 0, 0.55)
	fondo.size = Vector2(640, 360)
	add_child(fondo)

	var panel = Juego.crear_panel(Vector2(110, 22), Vector2(420, 316))
	add_child(panel)

	var titulo = Juego.crear_etiqueta("Opciones", 24, CAFE)
	titulo.position = Vector2(0, 8)
	titulo.size = Vector2(420, 32)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(titulo)

	etiqueta_musica = crear_fila_volumen(panel, "Música", 52, Juego.volumen_musica, cambiar_musica)
	etiqueta_efectos = crear_fila_volumen(panel, "Efectos", 88, Juego.volumen_efectos, cambiar_efectos)

	boton_voz = Juego.crear_boton("")
	boton_voz.position = Vector2(110, 124)
	boton_voz.size = Vector2(200, 30)
	boton_voz.pressed.connect(cambiar_voz)
	panel.add_child(boton_voz)

	if not OS.has_feature("web"):
		var texto_resolucion = Juego.crear_etiqueta("Resolución", 16, CAFE)
		texto_resolucion.position = Vector2(30, 170)
		panel.add_child(texto_resolucion)

		var nombres = []
		for resolucion in Juego.resoluciones_disponibles():
			nombres.append(str(resolucion.x) + " x " + str(resolucion.y))
		lista_resoluciones = Juego.crear_lista(nombres)
		lista_resoluciones.position = Vector2(150, 166)
		lista_resoluciones.size = Vector2(160, 30)
		lista_resoluciones.selected = clamp(Juego.indice_resolucion, 0, nombres.size() - 1)
		lista_resoluciones.item_selected.connect(cambiar_resolucion)
		panel.add_child(lista_resoluciones)

		boton_completa = Juego.crear_boton("")
		boton_completa.position = Vector2(110, 208)
		boton_completa.size = Vector2(200, 30)
		boton_completa.pressed.connect(cambiar_completa)
		panel.add_child(boton_completa)

	var nota = Juego.crear_etiqueta("La voz usa la voz japonesa de tu sistema.", 16, GRIS)
	nota.position = Vector2(0, 248)
	nota.size = Vector2(420, 20)
	nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(nota)

	var volver = Juego.crear_boton("Volver", 18)
	volver.position = Vector2(150, 274)
	volver.size = Vector2(120, 32)
	volver.pressed.connect(cerrar)
	panel.add_child(volver)

	actualizar_textos()
	volver.grab_focus()


func crear_fila_volumen(panel, texto, y, valor, funcion):
	var etiqueta = Juego.crear_etiqueta(texto, 16, CAFE)
	etiqueta.position = Vector2(30, y)
	panel.add_child(etiqueta)

	var barra = Juego.crear_barra(valor * 100)
	barra.position = Vector2(120, y + 6)
	barra.size = Vector2(200, 16)
	barra.value_changed.connect(funcion)
	panel.add_child(barra)

	var porcentaje = Juego.crear_etiqueta("", 16, CAFE)
	porcentaje.position = Vector2(334, y)
	panel.add_child(porcentaje)
	return porcentaje


func cambiar_musica(valor):
	Juego.volumen_musica = valor / 100.0
	Juego.aplicar_volumen()
	actualizar_textos()


func cambiar_efectos(valor):
	Juego.volumen_efectos = valor / 100.0
	Juego.sonido("boton")
	actualizar_textos()


func cambiar_voz():
	Juego.voz_activada = not Juego.voz_activada
	actualizar_textos()
	Juego.hablar("こんにちは")


func cambiar_resolucion(indice):
	Juego.indice_resolucion = indice
	Juego.pantalla_completa = false
	Juego.aplicar_video()
	actualizar_textos()


func cambiar_completa():
	Juego.pantalla_completa = not Juego.pantalla_completa
	Juego.aplicar_video()
	actualizar_textos()


func actualizar_textos():
	etiqueta_musica.text = str(int(round(Juego.volumen_musica * 100))) + "%"
	etiqueta_efectos.text = str(int(round(Juego.volumen_efectos * 100))) + "%"
	if Juego.voz_activada:
		boton_voz.text = "Voz japonesa: Sí"
	else:
		boton_voz.text = "Voz japonesa: No"
	if boton_completa != null:
		if Juego.pantalla_completa:
			boton_completa.text = "Pantalla completa: Sí"
		else:
			boton_completa.text = "Pantalla completa: No"


func cerrar():
	Juego.guardar_opciones()
	cerrado.emit()
