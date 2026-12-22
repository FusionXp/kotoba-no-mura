extends "res://scripts/ventana_base.gd"

const VECINOS = preload("res://datos/vecinos.gd")

var modo = "casa"
var esperado = ""
var marcado = ""
var contacto = ""
var botones_disco = []
var etiqueta_marcado


func iniciar(nuevo_modo, dato):
	modo = nuevo_modo
	armar("くろでんわ  ·  Teléfono", Color(0.14, 0.1, 0.1, 0.97))
	if modo == "cabina":
		etiqueta_titulo.text = "こうしゅうでんわ  ·  Teléfono público"
	etiqueta_grande.position = Vector2(20, 50)
	etiqueta_grande.size = Vector2(330, 80)
	etiqueta_grande.add_theme_font_size_override("font_size", 22)
	etiqueta_grande.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiqueta_texto.position = Vector2(20, 134)
	etiqueta_texto.size = Vector2(330, 60)
	caja_botones.position = Vector2(30, 196)
	boton_salir.text = "Colgar"
	boton_salir.pressed.connect(colgar)
	crear_disco()
	if modo == "entrante":
		contestar(dato)
	elif modo == "cabina":
		guia()
	else:
		menu()


func crear_disco():
	var centro = Vector2(490, 190)
	var disco = Panel.new()
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color("#1c1c22")
	estilo.set_corner_radius_all(95)
	estilo.border_color = Color("#3a3a44")
	estilo.set_border_width_all(4)
	disco.add_theme_stylebox_override("panel", estilo)
	disco.position = centro - Vector2(95, 95)
	disco.size = Vector2(190, 190)
	add_child(disco)
	var medio = Panel.new()
	var estilo2 = StyleBoxFlat.new()
	estilo2.bg_color = Color("#efe6d0")
	estilo2.set_corner_radius_all(30)
	medio.add_theme_stylebox_override("panel", estilo2)
	medio.position = centro - Vector2(30, 30)
	medio.size = Vector2(60, 60)
	add_child(medio)
	etiqueta_marcado = Juego.crear_etiqueta("", 16, Color("#4a2e1e"))
	etiqueta_marcado.position = centro - Vector2(30, 10)
	etiqueta_marcado.size = Vector2(60, 20)
	etiqueta_marcado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(etiqueta_marcado)
	var digitos = [1, 2, 3, 4, 5, 6, 7, 8, 9, 0]
	for i in digitos.size():
		var angulo = deg_to_rad(-60 - i * 28)
		var boton = Juego.crear_boton(str(digitos[i]), 18)
		var estilo3 = StyleBoxFlat.new()
		estilo3.bg_color = Color("#efe6d0")
		estilo3.set_corner_radius_all(14)
		boton.add_theme_stylebox_override("normal", estilo3)
		boton.add_theme_color_override("font_color", Color("#2a2a2a"))
		boton.size = Vector2(28, 28)
		boton.position = centro + Vector2(cos(angulo), -sin(angulo)) * 66 - Vector2(14, 14)
		boton.disabled = true
		boton.pressed.connect(girar.bind(str(digitos[i])))
		add_child(boton)
		botones_disco.append(boton)


func activar_disco(activo):
	for boton in botones_disco:
		boton.disabled = not activo


func menu():
	activar_disco(false)
	contacto = ""
	etiqueta_grande.text = "もしもし？"
	etiqueta_texto.text = "El viejo teléfono negro de tu casa."
	var opciones = ["Llamar a alguien", "Contestadora (" + str(Juego.datos.mensajes.size()) + ")", "Colgar"]
	poner_opciones(opciones, func(i):
		if i == 0:
			guia()
		elif i == 1:
			contestadora()
		else:
			colgar()
	)


func guia():
	activar_disco(false)
	etiqueta_grande.text = "でんわちょう"
	etiqueta_texto.text = "Guía telefónica. Elige a quién llamar."
	var ids = []
	var textos = []
	for id in Juego.datos.telefonos:
		if VECINOS.TELEFONOS.has(id):
			ids.append(id)
			textos.append(VECINOS.TELEFONOS[id].nombre + "  " + VECINOS.TELEFONOS[id].numero)
	if textos.size() > 5:
		textos = textos.slice(0, 5)
		ids = ids.slice(0, 5)
	textos.append("Volver")
	poner_opciones(textos, func(i):
		if i < ids.size():
			preparar_marcado(ids[i])
		elif modo == "cabina":
			colgar()
		else:
			menu()
	)


func preparar_marcado(id):
	contacto = id
	esperado = VECINOS.TELEFONOS[id].numero
	marcado = ""
	etiqueta_marcado.text = ""
	var leido = []
	for d in esperado:
		leido.append(VECINOS.NUMEROS_JP[int(d)])
	var texto = "・".join(leido)
	etiqueta_grande.text = texto
	etiqueta_texto.text = "Gira el disco con este número (lo escuchas en japonés)."
	if Juego.ayuda_nivel("") == 0:
		etiqueta_texto.text += "\n(" + esperado + ")"
	Juego.hablar(texto.replace("・", "、"))
	poner_opciones(["Escuchar otra vez", "Volver"], func(i):
		if i == 0:
			Juego.hablar(texto.replace("・", "、"))
		else:
			guia()
	)
	activar_disco(true)


func girar(digito):
	Juego.sonido("disco")
	marcado += digito
	etiqueta_marcado.text = marcado
	if not esperado.begins_with(marcado):
		activar_disco(false)
		etiqueta_grande.text = "おかけに なった でんわばんごうは つかわれて おりません。"
		etiqueta_texto.text = "Número equivocado (まちがいでんわ). Vuelve a intentarlo."
		Juego.hablar("おかけになったでんわばんごうは、つかわれておりません")
		await esperar(2.5)
		preparar_marcado(contacto)
		return
	if marcado == esperado:
		activar_disco(false)
		llamar()


func llamar():
	if modo == "cabina" and not Juego.pagar(10):
		etiqueta_texto.text = "No tienes 10 円."
		return
	limpiar_opciones()
	etiqueta_grande.text = "プルルル…"
	etiqueta_texto.text = "Llamando..."
	Juego.sonido("telefono")
	await esperar(2.0)
	var horario = VECINOS.TELEFONOS[contacto].horario
	var h = float(Juego.datos.hora) / 60.0
	if h < horario[0] or h >= horario[1]:
		etiqueta_grande.text = "…"
		etiqueta_texto.text = VECINOS.NO_CONTESTA.get(contacto, "Nadie contesta. Contesta entre las " + str(horario[0]) + ":00 y las " + str(horario[1]) + ":00.")
		poner_opciones(["Colgar"], func(_i): fin_llamada())
		return
	if contacto == "ramen":
		pedir_ramen()
	else:
		var lista = VECINOS.LLAMADAS[contacto]
		var llamada = lista[randi() % lista.size()]
		conversar(contacto, llamada.lineas, llamada.opciones, "", null)


func mostrar_linea(id, l):
	etiqueta_grande.text = l[0]
	Juego.hablar(l[0])
	var nivel = Juego.ayuda_nivel(id)
	if nivel == 0:
		etiqueta_texto.text = l[1] + "\n" + l[2]
	elif nivel == 1:
		etiqueta_texto.text = l[2]
	else:
		etiqueta_texto.text = "(Solo voz. Pulsa «Traducción» si no entiendes.)"


func conversar(id, lineas, opciones, final, entrante):
	for l in lineas:
		mostrar_linea(id, l)
		var paso = [0]
		poner_opciones(["Siguiente  →", "Escuchar otra vez", "Traducción"], func(i):
			if i == 0:
				paso[0] = 1
			elif i == 1:
				Juego.hablar(l[0])
			else:
				etiqueta_texto.text = l[1] + "\n" + l[2]
		)
		while paso[0] == 0:
			await esperar(0.1)
	etiqueta_texto.text = "¿Qué respondes?"
	var mezcla = opciones.duplicate()
	mezcla.shuffle()
	var textos = []
	for o in mezcla:
		var t = o[0]
		if Juego.ayuda_nivel(id) == 0:
			t += "  (" + o[1] + ")"
		textos.append(t)
	var elegido = [-1]
	poner_opciones(textos, func(i): elegido[0] = i)
	while elegido[0] < 0:
		await esperar(0.1)
	limpiar_opciones()
	var bien = mezcla[elegido[0]][2]
	Juego.hablar(mezcla[elegido[0]][0])
	if bien:
		Juego.sonido("correcto")
		etiqueta_grande.text = "じゃあ、またね！"
		etiqueta_texto.text = "¡Buena conversación!"
		if not Juego.hecho_hoy("tel_" + id):
			Juego.marcar_hoy("tel_" + id)
			Juego.sumar_amistad(id, 2)
		if entrante != null:
			etiqueta_texto.text = entrante.final
			if entrante.has("regalo"):
				Juego.dar(entrante.regalo)
			if entrante.has("monedas"):
				Juego.ganar(int(entrante.monedas))
	else:
		Juego.sonido("error")
		etiqueta_grande.text = "え…？ なに？"
		etiqueta_texto.text = "No te entendió muy bien... (la buena era: " + opciones[0][0] + ")"
	poner_opciones(["Colgar"], func(_i): fin_llamada())


func contestar(e):
	contacto = e.id
	etiqueta_texto.text = "Descuelgas el teléfono: «もしもし»"
	Juego.hablar("もしもし")
	await esperar(1.2)
	conversar(e.id, e.lineas, e.opciones, e.final, e)


func pedir_ramen():
	etiqueta_grande.text = "まいど！ らーめんや です。ごちゅうもんは？"
	Juego.hablar(etiqueta_grande.text)
	etiqueta_texto.text = "«¡Gracias por llamar! Restaurante de ramen. ¿Qué va a pedir?»" if Juego.ayuda_nivel("") < 2 else ""
	var textos = []
	for r in VECINOS.RAMEN:
		textos.append(r.jp + "  " + str(r.precio) + "円")
	textos.append("まちがえました (me equivoqué)")
	poner_opciones(textos, func(i):
		if i >= VECINOS.RAMEN.size():
			fin_llamada()
			return
		var r = VECINOS.RAMEN[i]
		if Juego.pagar(int(r.precio)):
			Juego.dar(r.objeto)
			etiqueta_grande.text = "ありがとうございます！ すぐ おとどけします。"
			etiqueta_texto.text = "¡Te trajeron " + r.es.to_lower() + "! Está en tu bolsa."
		else:
			etiqueta_texto.text = "No tienes suficiente dinero."
		Juego.hablar(etiqueta_grande.text)
		poner_opciones(["Colgar"], func(_j): fin_llamada())
	)


func contestadora():
	if Juego.datos.mensajes.size() == 0:
		etiqueta_texto.text = "No hay mensajes nuevos."
		return
	var id = Juego.datos.mensajes.pop_front()
	if not VECINOS.MENSAJES.has(id):
		menu()
		return
	var m = VECINOS.MENSAJES[id]
	etiqueta_grande.text = "ピー。"
	await esperar(0.8)
	Juego.hablar(m.jp)
	etiqueta_grande.text = m.jp if Juego.ayuda_nivel(id) == 0 else "(Escucha el mensaje)"
	etiqueta_texto.text = "Anota lo importante: " + m.pregunta
	var mezcla = m.opciones.duplicate()
	mezcla.shuffle()
	var textos = ["Escuchar otra vez"]
	for o in mezcla:
		textos.append(o[0])
	poner_opciones(textos, func(i):
		if i == 0:
			Juego.hablar(m.jp)
			return
		limpiar_opciones()
		etiqueta_grande.text = m.jp
		if mezcla[i - 1][1]:
			Juego.sonido("correcto")
			Juego.ganar(30)
			etiqueta_texto.text = "¡Bien anotado! (" + m.es + ")"
		else:
			Juego.sonido("error")
			etiqueta_texto.text = "No era eso. Decía: " + m.es
		poner_opciones(["Seguir"], func(_j): menu())
	)


func fin_llamada():
	if modo == "casa":
		menu()
	else:
		colgar()


func colgar():
	terminado.emit(true)


func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		colgar()
