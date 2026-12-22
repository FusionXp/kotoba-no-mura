extends "res://scripts/ventana_base.gd"

const PECES = ["ayu", "ayu", "masu", "masu", "koi", "kani", "unagi", "akikan"]
const PECES_HIELO = ["wakasagi", "wakasagi", "wakasagi", "wakasagi", "masu"]

var palabras = []
var estado = "listo"
var atrapados = 0
var boya
var agua
var correcta = ""
var en_hielo = false


func iniciar(lista, lugar = "rio"):
	en_hielo = lugar == "hielo"
	for item in lista:
		if item.has("es"):
			palabras.append(item)
	if palabras.size() < 4:
		palabras = lista
	if en_hielo:
		armar("Pesca en el hielo  ·  わかさぎつり", Color(0.3, 0.5, 0.68, 0.97))
	else:
		armar("Pesca en el río  ·  つり", Color(0.16, 0.38, 0.6, 0.97))
	agua = ColorRect.new()
	agua.color = Color(0.25, 0.55, 0.8)
	if en_hielo:
		agua.color = Color(0.7, 0.86, 0.95)
	agua.position = Vector2(0, 230)
	agua.size = Vector2(640, 130)
	add_child(agua)
	move_child(agua, 1)
	boya = Juego.crear_etiqueta("●", 24, Color("#e8453a"))
	boya.position = Vector2(308, 236)
	boya.visible = false
	add_child(boya)
	boton_salir.pressed.connect(salir)
	listo()


func listo():
	estado = "listo"
	boya.visible = false
	etiqueta_grande.text = ""
	etiqueta_texto.text = "Pulsa el botón (o E / Espacio) para lanzar el anzuelo.\nCuando veas ¡！, ¡tira rápido!"
	poner_opciones(["Lanzar  ·  なげる"], func(_i): lanzar())


func lanzar():
	estado = "esperando"
	limpiar_opciones()
	Juego.sonido("agua")
	Juego.datos.hora = min(1440.0, float(Juego.datos.hora) + 10)
	boya.visible = true
	etiqueta_texto.text = "Esperando... (no tires antes de tiempo)"
	var espera = randf_range(1.5, 4.0)
	var tween = create_tween().set_loops(int(espera / 0.8) + 1)
	tween.tween_property(boya, "position:y", 240.0, 0.4)
	tween.tween_property(boya, "position:y", 236.0, 0.4)
	await esperar(espera)
	tween.kill()
	if estado != "esperando":
		return
	estado = "pica"
	Juego.sonido("pica")
	etiqueta_grande.text = "！"
	boya.position.y = 246
	await esperar(0.9)
	if estado == "pica":
		estado = "nada"
		etiqueta_grande.text = ""
		etiqueta_texto.text = "Se escapó... Hay que tirar más rápido."
		await esperar(1.2)
		listo()


func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		salir()
		return
	if not event.is_action_pressed("ui_accept"):
		return
	if estado == "esperando":
		get_viewport().set_input_as_handled()
		estado = "nada"
		etiqueta_texto.text = "¡Muy pronto! El pez se asustó."
		await esperar(1.0)
		listo()
	elif estado == "pica":
		get_viewport().set_input_as_handled()
		preguntar()


func preguntar():
	estado = "pregunta"
	var item = palabras[randi() % palabras.size()]
	etiqueta_grande.text = item.kana
	Juego.hablar(item.kana)
	etiqueta_texto.text = "¡Algo picó! ¿Qué significa esta palabra?"
	var campo = "es" if item.has("es") else "romaji"
	correcta = item[campo]
	var otras = []
	while otras.size() < 2:
		var otro = palabras[randi() % palabras.size()]
		var texto = otro.get(campo, otro.romaji)
		if texto != correcta and not otras.has(texto):
			otras.append(texto)
	var opciones = mezclar(correcta, otras)
	poner_opciones(opciones, func(i): responder(opciones[i]))


func responder(texto):
	limpiar_opciones()
	if texto == correcta:
		var pez = PECES[randi() % PECES.size()]
		if en_hielo:
			pez = PECES_HIELO[randi() % PECES_HIELO.size()]
		Juego.dar(pez)
		atrapados += 1
		Juego.sonido("correcto")
		var o = Juego.OBJETOS.OBJETOS[pez]
		etiqueta_grande.text = o.jp
		etiqueta_texto.text = "¡Atrapaste: " + o.jp + " (" + o.es + ")!"
		Juego.hablar(o.jp)
	else:
		Juego.sonido("error")
		etiqueta_texto.text = "Se escapó... La respuesta era: " + correcta
	await esperar(1.6)
	listo()


func salir():
	estado = "fin"
	terminado.emit(atrapados)
