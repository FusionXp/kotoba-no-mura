extends CanvasLayer

signal cerrado

const CURSO = preload("res://datos/lecciones/curso.gd")
const VECINOS = preload("res://datos/vecinos.gd")
const ORDEN = ["hige", "kenta", "hana", "tanaka", "daisuke", "yuki", "mori", "rei", "minori", "shiori", "ishida", "emi", "ryou"]

var mapa
var lista
var pagina


func iniciar(nuevo_mapa):
	mapa = nuevo_mapa
	layer = 30
	Juego.crear_fondo_oscuro(self)
	var panel = Juego.crear_panel(Vector2(30, 10), Vector2(580, 340))
	add_child(panel)
	Juego.crear_titulo(panel, "Diario de " + Juego.datos.nombre, 580)

	var desliza = ScrollContainer.new()
	desliza.position = Vector2(14, 42)
	desliza.size = Vector2(170, 248)
	panel.add_child(desliza)
	lista = VBoxContainer.new()
	lista.add_theme_constant_override("separation", 4)
	desliza.add_child(lista)

	pagina = Juego.crear_etiqueta("", 16, Color("#4a2e1e"))
	pagina.position = Vector2(198, 42)
	pagina.size = Vector2(368, 248)
	pagina.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(pagina)

	var resumen = boton_lista("Resumen")
	resumen.pressed.connect(mostrar_resumen)
	resumen.focus_entered.connect(mostrar_resumen)
	for id in ORDEN:
		var nivel = nivel_de(id)
		if nivel <= 0:
			continue
		var boton = boton_lista(mapa.nombre_de(id).split(" ")[0] + " " + "♥".repeat(nivel))
		boton.pressed.connect(mostrar_vecino.bind(id))
		boton.focus_entered.connect(mostrar_vecino.bind(id))

	var cerrar = Juego.crear_boton("Cerrar", 16)
	cerrar.position = Vector2(230, 298)
	cerrar.size = Vector2(120, 32)
	cerrar.pressed.connect(func(): cerrado.emit())
	panel.add_child(cerrar)
	resumen.grab_focus()
	mostrar_resumen()


func boton_lista(texto):
	var boton = Juego.crear_boton(texto, 16)
	boton.custom_minimum_size = Vector2(160, 28)
	boton.alignment = HORIZONTAL_ALIGNMENT_LEFT
	boton.clip_text = true
	lista.add_child(boton)
	return boton


func nivel_de(id):
	var nivel = Juego.amistad_de(id)
	if id == "hige" and int(Juego.datos.paso) >= 2:
		nivel = max(nivel, 1)
	return nivel


func mostrar_resumen():
	var palabras = 0
	for id in Juego.datos.lecciones:
		palabras += CURSO.LECCIONES[id].items.size()
	var texto = "Capítulo " + str(Juego.capitulo_de(int(Juego.datos.paso))) + " · Día " + str(Juego.datos.dia) + " · " + Juego.nombre_estacion()
	texto += "\nVienes de " + Juego.datos.pais + ". Tu nombre: " + Juego.nombre_en_katakana(Juego.datos.nombre)
	texto += "\n\nLecciones: " + str(Juego.datos.lecciones.size()) + " de " + str(CURSO.ORDEN.size())
	texto += "\nLetras y palabras aprendidas: " + str(palabras)
	texto += "\nHuerto: " + mapa.resumen_huerto()
	texto += "\nCasa: " + ["en ruinas", "piso arreglado", "techo nuevo", "con segundo piso", "¡terminada!"][min(4, int(Juego.datos.casa))]
	texto += "\nDinero: " + str(Juego.datos.monedas) + " 円"
	if Juego.datos.pareja != "":
		texto += "\n\nPareja: " + mapa.nombre_de(Juego.datos.pareja) + " ♥"
	texto += "\n\nObjetivo: " + Juego.texto_objetivo(int(Juego.datos.paso))
	pagina.text = texto


func mostrar_vecino(id):
	var nivel = nivel_de(id)
	var texto = mapa.nombre_de(id) + "   Amistad " + "♥".repeat(nivel) + "♡".repeat(5 - nivel)
	if Juego.es_romance(id) and Juego.ROMANCE.NPCS[id].pareja:
		texto += "\nCitas: " + "♥".repeat(int(Juego.datos.corazones.get(id, 0))) + "♡".repeat(3 - int(Juego.datos.corazones.get(id, 0)))
	texto += "\n"
	var notas = VECINOS.DIARIO.get(id, [])
	for i in notas.size():
		if i < nivel:
			texto += "\n・" + notas[i]
		else:
			texto += "\n・???"
	if VECINOS.GUSTOS.has(id) and nivel >= 3:
		var nombres = []
		for o in VECINOS.GUSTOS[id].encanta:
			nombres.append(Juego.OBJETOS.OBJETOS[o].jp)
		texto += "\n\nLe encanta: " + "、".join(nombres)
	if Juego.datos.telefonos.has(id):
		texto += "\nTeléfono: " + VECINOS.TELEFONOS[id].numero
	pagina.text = texto


func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		cerrado.emit()
