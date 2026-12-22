extends CanvasLayer

signal cerrado

const OBJETOS = preload("res://datos/objetos.gd")

var productos = []
var conjuntos = []
var etiqueta_info
var etiqueta_monedas
var rejilla
var vendiendo = false
var boton_cambiar


func iniciar(titulo, lista, ropa = []):
	layer = 35
	productos = lista
	conjuntos = ropa
	Juego.crear_fondo_oscuro(self)
	var panel = Juego.crear_panel(Vector2(50, 10), Vector2(540, 340))
	add_child(panel)
	Juego.crear_titulo(panel, titulo, 540)
	etiqueta_monedas = Juego.crear_etiqueta("", 18, Color("#8b5a3c"))
	etiqueta_monedas.position = Vector2(420, 8)
	panel.add_child(etiqueta_monedas)

	var desliza = ScrollContainer.new()
	desliza.position = Vector2(16, 42)
	desliza.size = Vector2(508, 210)
	panel.add_child(desliza)
	rejilla = VBoxContainer.new()
	rejilla.add_theme_constant_override("separation", 4)
	desliza.add_child(rejilla)

	etiqueta_info = Juego.crear_etiqueta("", 16, Color("#4a2e1e"))
	etiqueta_info.position = Vector2(20, 256)
	etiqueta_info.size = Vector2(500, 40)
	etiqueta_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(etiqueta_info)

	boton_cambiar = Juego.crear_boton("Vender", 16)
	boton_cambiar.position = Vector2(140, 300)
	boton_cambiar.size = Vector2(120, 30)
	boton_cambiar.pressed.connect(cambiar_modo)
	panel.add_child(boton_cambiar)
	if conjuntos.size() > 0:
		boton_cambiar.visible = false

	var cerrar = Juego.crear_boton("Salir", 16)
	cerrar.position = Vector2(280, 300)
	cerrar.size = Vector2(120, 30)
	cerrar.pressed.connect(func(): cerrado.emit())
	panel.add_child(cerrar)
	llenar()


func cambiar_modo():
	vendiendo = not vendiendo
	boton_cambiar.text = "Comprar" if vendiendo else "Vender"
	llenar()


func llenar():
	for hijo in rejilla.get_children():
		hijo.queue_free()
	etiqueta_monedas.text = "円 " + str(Juego.datos.monedas)
	var primero = null
	if conjuntos.size() > 0:
		for i in conjuntos.size():
			var c = conjuntos[i]
			var tengo = Juego.datos.conjuntos.has(int(c.indice))
			var texto = c.jp + "  " + c.es + "   " + ("(ya es tuyo)" if tengo else str(c.precio) + " 円")
			var boton = fila(texto, null)
			boton.disabled = tengo
			boton.pressed.connect(comprar_conjunto.bind(i))
			boton.focus_entered.connect(func(): etiqueta_info.text = c.jp + " = " + c.es)
			if primero == null and not tengo:
				primero = boton
	elif vendiendo:
		for id in Juego.datos.inventario:
			var o = OBJETOS.OBJETOS[id]
			if int(o.venta) <= 0:
				continue
			var boton = fila(o.jp + " x" + str(Juego.cantidad(id)) + "   +" + str(o.venta) + " 円", id)
			boton.pressed.connect(vender.bind(id))
			if primero == null:
				primero = boton
		if primero == null:
			etiqueta_info.text = "No tienes nada para vender."
	else:
		for id in productos:
			var o = OBJETOS.OBJETOS[id]
			var texto = o.jp + "   " + str(o.precio) + " 円"
			var tengo = o.tipo == "mueble" and Juego.datos.muebles.has(id)
			if tengo:
				texto = o.jp + "   (ya está en tu casa)"
			var boton = fila(texto, id)
			boton.disabled = tengo
			boton.pressed.connect(comprar.bind(id))
			if primero == null and not tengo:
				primero = boton
	if primero != null:
		primero.grab_focus()


func fila(texto, id):
	var boton = Juego.crear_boton(texto, 16)
	boton.custom_minimum_size = Vector2(500, 28)
	boton.alignment = HORIZONTAL_ALIGNMENT_LEFT
	if id != null:
		boton.icon = Juego.icono(id)
		boton.focus_entered.connect(mostrar.bind(id))
		boton.mouse_entered.connect(mostrar.bind(id))
	rejilla.add_child(boton)
	return boton


func mostrar(id):
	var o = OBJETOS.OBJETOS[id]
	etiqueta_info.text = o.jp + " (" + o.romaji + ") = " + o.es
	Juego.hablar(o.jp)


func comprar(id):
	var o = OBJETOS.OBJETOS[id]
	if not Juego.pagar(int(o.precio)):
		etiqueta_info.text = "お金が たりません… (No te alcanza el dinero.)"
		Juego.sonido("error")
		return
	if o.tipo == "mueble":
		Juego.datos.muebles.append(id)
		etiqueta_info.text = "¡" + o.jp + " irá a tu casa! ありがとうございます。"
	else:
		Juego.dar(id)
		etiqueta_info.text = "Compraste " + o.jp + ". ありがとうございます。"
	llenar()


func vender(id):
	Juego.quitar(id)
	Juego.ganar(int(OBJETOS.OBJETOS[id].venta))
	etiqueta_info.text = "Vendiste " + OBJETOS.OBJETOS[id].jp + "."
	llenar()


func comprar_conjunto(i):
	var c = conjuntos[i]
	if not Juego.pagar(int(c.precio)):
		etiqueta_info.text = "お金が たりません… (No te alcanza el dinero.)"
		Juego.sonido("error")
		return
	Juego.datos.conjuntos.append(int(c.indice))
	etiqueta_info.text = "¡Compraste " + c.jp + "! Póntelo en el armario de tu casa."
	llenar()


func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		cerrado.emit()
