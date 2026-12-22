extends "res://scripts/mapa.gd"

const FORTUNAS = [
	["だいきち", "daikichi", "¡Gran suerte! Hoy todo te saldrá bien."],
	["きち", "kichi", "Buena suerte. Sigue estudiando con calma."],
	["ちゅうきち", "chuukichi", "Suerte mediana. Saluda a tus vecinos."],
	["しょうきち", "shoukichi", "Un poquito de suerte. Bebe algo calientito."],
	["すえきち", "suekichi", "La suerte llegará más tarde. ¡Paciencia!"],
]

var vapor
var munieco


func _ready():
	nombre_mapa = "montana"
	ancho = 640
	alto = 560
	var suelo = get_node_or_null("Suelo")
	if suelo == null:
		suelo = Sprite2D.new()
		suelo.name = "Suelo"
		suelo.texture = load("res://assets/sprites/mapas/montana.png")
		suelo.centered = false
		suelo.z_index = -2
		add_child(suelo)
	crear_bordes()
	# montañas y bosque de arriba, el lago helado y el onsen
	crear_pared(0, 0, 640, 196)
	crear_pared(60, 284, 180, 84)
	crear_pared(84, 270, 132, 112)
	crear_pared(456, 266, 128, 66)

	munieco = get_node_or_null("Escenario/yukidaruma")
	if munieco != null:
		munieco.visible = Juego.hecho_hoy("yukidaruma")

	crear_vapor()
	for luz in [[296, 226], [344, 226], [520, 440]]:
		agregar_luz(luz[0], luz[1], 44)

	preparar("res://assets/audio/musica/montana.wav")
	lugares.append_array([
		{"accion": "salida", "escena": "res://escenas/mapas/colina.tscn", "destino": Vector2(172, 22), "pos": Vector2(320, 552), "radio": 16},
		{"accion": "letrero", "pos": Vector2(300, 536), "radio": 16, "datos": {"jp": "ゆきやま", "romaji": "yukiyama", "es": "Montaña nevada. ゆき = nieve, やま = montaña."}},
		{"accion": "santuario", "pos": Vector2(320, 214), "radio": 20},
		{"accion": "jizo", "pos": Vector2(226, 242), "radio": 22},
		{"accion": "lago", "pos": Vector2(150, 396), "radio": 22},
		{"accion": "onsen", "pos": Vector2(520, 350), "radio": 26},
		{"accion": "munieco", "pos": Vector2(110, 474), "radio": 20},
		{"accion": "cabana", "pos": Vector2(540, 478), "radio": 20},
		{"accion": "mirar", "pos": Vector2(430, 204), "radio": 30, "datos": ["やま", "yama", "Las montañas (やま) están blancas de nieve (ゆき). Hace mucho frío: さむい！"]},
		{"accion": "mirar", "pos": Vector2(60, 214), "radio": 26, "datos": ["もり", "mori", "Un bosque (もり) de pinos cubiertos de nieve. Todo está en silencio."]},
		{"accion": "mirar", "pos": Vector2(600, 540), "radio": 22, "datos": ["つらら", "tsurara", "Carámbanos (つらら) colgando de las ramas. Brillan con el sol."]},
		{"accion": "mirar", "pos": Vector2(200, 438), "radio": 24, "datos": ["かまくら", "kamakura", "Una casita de nieve (かまくら). Adentro hay una velita y hace calor."]},
		{"accion": "mirar", "pos": Vector2(236, 448), "radio": 16, "datos": ["そり", "sori", "Un trineo (そり). ¡La bajada de la colina es perfecta para usarlo!"]},
		{"accion": "mirar", "pos": Vector2(376, 304), "radio": 18, "datos": ["ゆきうさぎ", "yuki usagi", "Conejitos de nieve con ojos de bayas rojas y orejas de hojas."]},
		{"accion": "mirar", "pos": Vector2(386, 242), "radio": 20, "datos": ["えま", "ema", "Tablillas de madera (えま) con deseos: 'aprobar el examen', 'salud para mi familia'."]},
		{"accion": "mirar", "pos": Vector2(450, 476), "radio": 22, "datos": ["あまざけ", "amazake", "Un puesto de あまざけ: una bebida dulce y caliente de arroz. ¡あったかい!"]},
		{"accion": "mirar", "pos": Vector2(376, 450), "radio": 16, "datos": ["あったかい", "attakai", "Una máquina con bebidas calientes. Los botones rojos dicen あったかい (calientito)."]},
	])


func crear_vapor():
	var gradiente = Gradient.new()
	gradiente.set_color(0, Color(1, 1, 1, 0.55))
	gradiente.set_color(1, Color(1, 1, 1, 0))
	var textura = GradientTexture2D.new()
	textura.gradient = gradiente
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(1.0, 0.5)
	textura.width = 16
	textura.height = 16
	vapor = CPUParticles2D.new()
	vapor.texture = textura
	vapor.position = Vector2(520, 300)
	vapor.z_index = 20
	vapor.amount = 26
	vapor.lifetime = 3.5
	vapor.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	vapor.emission_rect_extents = Vector2(50, 20)
	vapor.direction = Vector2(0, -1)
	vapor.spread = 20.0
	vapor.initial_velocity_min = 6.0
	vapor.initial_velocity_max = 14.0
	vapor.gravity = Vector2(4, -2)
	vapor.scale_amount_min = 1.0
	vapor.scale_amount_max = 2.5
	add_child(vapor)


func usar_lugar_extra(lugar):
	match lugar.accion:
		"mirar":
			await decir([Juego.linea("", lugar.datos[0], lugar.datos[1], lugar.datos[2])])
		"santuario":
			await rezar()
		"jizo":
			await ver_jizo()
		"lago":
			await pescar_en_hielo()
		"onsen":
			await banarse()
		"munieco":
			await hacer_munieco()
		"cabana":
			await ver_cabana()


func rezar():
	await decir([Juego.linea("", "やまの じんじゃ", "yama no jinja", "Un santuario pequeño de la montaña (じんじゃ). Protege a los que suben.")])
	if Juego.hecho_hoy("omikuji"):
		await narrar("Ya sacaste tu おみくじ hoy. Vuelve mañana.")
		return
	var i = await elegir(["Sacar una おみくじ (10 円)", "Solo rezar", "Irse"], "じんじゃ")
	if i == 2:
		return
	Juego.sonido("campana")
	if i == 1:
		await decir([Juego.linea("", "パン パン", "pan pan", "Aplaudes dos veces y rezas en silencio. Te sientes en paz.")])
		return
	if not Juego.pagar(10):
		await narrar("No tienes 10 円.")
		return
	Juego.marcar_hoy("omikuji")
	var f = FORTUNAS[randi() % FORTUNAS.size()]
	await decir([
		Juego.linea("", "おみくじ", "omikuji", "Sacas un papelito de la suerte (おみくじ)..."),
		Juego.linea("", f[0], f[1], f[2]),
	])


func ver_jizo():
	if not Juego.hecho_hoy("jizo"):
		Juego.marcar_hoy("jizo")
		await decir([
			Juego.linea("", "かさじぞう", "kasa jizou", "Tres estatuas de おじぞうさま con sombreros de paja (かさ)."),
			Juego.narrar("Dice un cuento viejo que un abuelo pobre les puso sus sombreros para que no tuvieran frío. Esa noche, los jizo le dejaron regalos en su puerta."),
			Juego.narrar("Les sacudes la nieve de los sombreros. Encuentras 30 円 en la nieve. ¿Será un regalo?"),
		])
		Juego.ganar(30)
		return
	await decir([Juego.linea("", "おじぞうさま", "ojizousama", "Los jizo sonríen con sus sombreros de paja (かさ).")])


func pescar_en_hielo():
	await decir([Juego.linea("", "わかさぎつり", "wakasagi tsuri", "Un agujero en el hielo (こおり). Aquí se pescan わかさぎ, unos pececitos de invierno.")])
	if not Juego.tiene("cana"):
		await narrar("Necesitas una caña de pescar (つりざお).")
		return
	await usar_ventana("res://scripts/pesca.gd", [items_de(Juego.datos.lecciones), "hielo"])


func banarse():
	if Juego.hecho_hoy("onsen"):
		await narrar("Ya te bañaste hoy. Tu piel sigue calientita.")
		return
	var i = await elegir(["Entrar al onsen", "Solo mirar"], "おんせん")
	if i != 0:
		await decir([Juego.linea("", "おんせん", "onsen", "Agua caliente que sale de la montaña. Sale vapor (ゆげ) por todos lados.")])
		return
	Juego.marcar_hoy("onsen")
	Juego.datos.hora = min(1440.0, float(Juego.datos.hora) + 60)
	await decir([
		Juego.linea("", "かけゆ", "kakeyu", "Primero te echas agua para lavarte (かけゆ). En Japón no se entra sucio al onsen."),
		Juego.linea("", "あったかい…", "attakai...", "El agua está calientita (あったかい)."),
		Juego.linea("", "きもちいい！", "kimochi ii!", "¡Qué rico se siente! Así se dice: きもちいい."),
	])
	if vecinos.has("yuki") and vecinos.yuki.nodo.visible:
		await decir(convertir([["yuki", "おんせん、さいこう だね！", "onsen, saikou da ne!", "¡El onsen es lo máximo!, ¿verdad?", "feliz"]]))
		Juego.sumar_amistad("yuki", 1)
	actualizar_hud()


func hacer_munieco():
	if Juego.hecho_hoy("yukidaruma"):
		await decir([Juego.linea("", "ゆきだるま", "yukidaruma", "Tu muñeco de nieve (ゆきだるま) te saluda con su bufanda roja.")])
		return
	await decir([Juego.linea("", "ゆきだるま", "yukidaruma", "¡Hay nieve perfecta para hacer un muñeco de nieve (ゆきだるま)!")])
	var partes = [
		["からだ", "karada", "¿Qué haces primero? Busca: cuerpo", ["からだ", "あたま", "て"]],
		["あたま", "atama", "Ahora pon la... cabeza", ["め", "あたま", "はな"]],
		["め", "me", "Ponle los... ojos (dos piedritas)", ["くち", "て", "め"]],
		["はな", "hana", "Y la... nariz (una zanahoria)", ["はな", "みみ", "あし"]],
	]
	for p in partes:
		var opciones = p[3]
		var i = await elegir(opciones, p[2])
		if opciones[i] != p[0]:
			Juego.sonido("error")
			await decir([Juego.linea("", p[0], p[1], "Casi. La respuesta era " + p[0] + " (" + p[1] + ").")])
		else:
			Juego.sonido("correcto")
	Juego.marcar_hoy("yukidaruma")
	if munieco != null:
		munieco.visible = true
	await decir([Juego.linea("", "できた！", "dekita!", "¡Listo! Hiciste un ゆきだるま. Aprendiste: からだ, あたま, め, はな.")])


func ver_cabana():
	await decir([Juego.linea("", "やまごや", "yamagoya", "Una cabaña de montaña (やまごや). Afuera hay un puesto sin vendedor: se deja el dinero en una cajita.")])
	await abrir_tienda("むじんはんばいじょ", ["amazake", "te", "onigiri"])
