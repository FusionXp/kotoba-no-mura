extends CanvasLayer

signal elegido(id)

const OBJETOS = preload("res://datos/objetos.gd")

var etiqueta_info
var tipos = []


func iniciar(titulo, tipos_permitidos = []):
	layer = 35
	tipos = tipos_permitidos
	Juego.crear_fondo_oscuro(self)
	var panel = Juego.crear_panel(Vector2(70, 14), Vector2(500, 332))
	add_child(panel)
	Juego.crear_titulo(panel, titulo, 500)
	var monedas = Juego.crear_etiqueta("円 " + str(Juego.datos.monedas), 16, Color("#8b5a3c"))
	monedas.position = Vector2(390, 10)
	panel.add_child(monedas)

	var desliza = ScrollContainer.new()
	desliza.position = Vector2(16, 42)
	desliza.size = Vector2(468, 200)
	panel.add_child(desliza)
	var rejilla = GridContainer.new()
	rejilla.columns = 2
	rejilla.add_theme_constant_override("h_separation", 6)
	rejilla.add_theme_constant_override("v_separation", 4)
	desliza.add_child(rejilla)

	var primero = null
	for id in Juego.datos.inventario:
		if not OBJETOS.OBJETOS.has(id):
			continue
		var o = OBJETOS.OBJETOS[id]
		if tipos.size() > 0 and not tipos.has(o.tipo):
			continue
		var boton = Juego.crear_boton(o.jp + " x" + str(Juego.cantidad(id)), 16)
		boton.icon = Juego.icono(id)
		boton.expand_icon = false
		boton.custom_minimum_size = Vector2(228, 30)
		boton.alignment = HORIZONTAL_ALIGNMENT_LEFT
		boton.clip_text = true
		boton.focus_entered.connect(mostrar.bind(id))
		boton.mouse_entered.connect(mostrar.bind(id))
		if tipos.size() > 0:
			boton.pressed.connect(func(): elegido.emit(id))
		rejilla.add_child(boton)
		if primero == null:
			primero = boton

	etiqueta_info = Juego.crear_etiqueta("", 16, Color("#4a2e1e"))
	etiqueta_info.position = Vector2(20, 248)
	etiqueta_info.size = Vector2(460, 40)
	etiqueta_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(etiqueta_info)
	if primero == null:
		etiqueta_info.text = "No tienes nada aquí todavía."

	var cerrar = Juego.crear_boton("Cerrar", 16)
	cerrar.position = Vector2(190, 292)
	cerrar.size = Vector2(120, 30)
	cerrar.pressed.connect(func(): elegido.emit(""))
	panel.add_child(cerrar)
	if primero != null:
		primero.grab_focus()
	else:
		cerrar.grab_focus()


func mostrar(id):
	var o = OBJETOS.OBJETOS[id]
	etiqueta_info.text = o.jp + "  (" + o.romaji + ")  =  " + o.es
	Juego.hablar(o.jp)


func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		elegido.emit("")
