extends "res://scripts/mapa.gd"

const LETREROS = [
	{"x": 17, "y": 5, "jp": "えき", "romaji": "eki", "es": "Estación de tren."},
	{"x": 10, "y": 16, "jp": "いえ", "romaji": "ie", "es": "Casa. ¡Esta palabra solo usa vocales! い + え"},
	{"x": 33, "y": 15, "jp": "あお", "romaji": "ao", "es": "Azul, como el agua del río. あ + お"},
	{"x": 16, "y": 19, "jp": "じんじゃ", "romaji": "jinja", "es": "Santuario. Está al final del camino."},
	{"x": 21, "y": 20, "jp": "たんぼ", "romaji": "tanbo", "es": "Arrozal. Aquí crece el arroz."},
	{"x": 30, "y": 16, "jp": "はな", "romaji": "hana", "es": "Una placa con el nombre de quien vive aquí."},
	{"x": 21, "y": 15, "jp": "うえ", "romaji": "ue", "es": "Arriba. ↑ Por aquí se va a la estación (えき)."},
	{"x": 18, "y": 30, "jp": "ひろば", "romaji": "hiroba", "es": "Plaza. El corazón del pueblo."},
	{"x": 8, "y": 33, "jp": "りんご", "romaji": "ringo", "es": "Manzana. El puesto vende fruta fresca."},
	{"x": 13, "y": 33, "jp": "さかな", "romaji": "sakana", "es": "Pescado. Lo pescan en el río."},
	{"x": 21, "y": 33, "jp": "だんご", "romaji": "dango", "es": "Bolitas dulces de arroz en un palito."},
	{"x": 25, "y": 30, "jp": "いけ", "romaji": "ike", "es": "Estanque. ¡Mira, hay peces koi! い + け"},
	{"x": 17, "y": 36, "jp": "ねこ", "romaji": "neko", "es": "Gato. Es un maneki-neko: un gato de la suerte."},
	{"x": 4, "y": 33, "jp": "あい", "romaji": "ai", "es": "Amor. Alguien plantó flores en forma de corazón. あ + い"},
	{"x": 14, "y": 41, "jp": "がっこう", "romaji": "gakkou", "es": "Escuela. Pronto habrá clases otra vez..."},
	{"x": 25, "y": 40, "jp": "たけ", "romaji": "take", "es": "Bambú. Crece muy rápido y muy alto."},
	{"x": 40, "y": 15, "jp": "はなばたけ", "romaji": "hanabatake", "es": "Campo de flores. はな (flor) + はたけ (campo)."},
	{"x": 40, "y": 24, "jp": "かわ", "romaji": "kawa", "es": "Río. Un buen lugar para pescar."},
	{"x": 46, "y": 30, "jp": "もり", "romaji": "mori", "es": "Bosque. Se escuchan pájaros cantando."},
	{"x": 33, "y": 37, "jp": "はし", "romaji": "hashi", "es": "Puente. Cruza el río hacia el bosque."},
	{"x": 10, "y": 21, "jp": "じぞう", "romaji": "jizou", "es": "Jizo: una estatua que protege a los niños y a los viajeros."},
	{"x": 18, "y": 41, "jp": "じてんしゃ", "romaji": "jitensha", "es": "Bicicleta. じてん (girar) + しゃ (vehículo)."},
	{"x": 13, "y": 46, "jp": "こうてい", "romaji": "koutei", "es": "Patio de la escuela."},
	{"x": 5, "y": 50, "jp": "ぶらんこ", "romaji": "buranko", "es": "Columpio. ¡Parece divertido!"},
]

const ESTADOS_PLANTA = ["semilla", "brote", "planta grande", "flor", "marchita"]

var kenta
var hige
var plantas = {}
var tiempo_hige = 0.0
var tren_local
var estado_tren = ""
var tren_hora = -1
var tiempo_tren = 0.0
var velocidad_tren = 0.0
var pasajeros = []

const HORAS_TREN = [495, 1060]
const PARADA_TREN = 380.0
const ROPA_PASAJEROS = ["#3d6fb0", "#8a3a3a", "#4a7a4a", "#6a5a8a", "#c49a3a", "#2a2a3a", "#a05a3a"]
const PELO_PASAJEROS = ["#2a2420", "#1e1a24", "#5a3a24", "#8a8480", "#3a2a2a"]


func _ready():
	nombre_mapa = "pueblo"
	ancho = 800
	alto = 832
	$Suelo.modulate = color_de_estacion("suelo")
	kenta = $Kenta
	hige = $Hige
	configurar_objetos()
	crear_adornos()
	poner_festival()
	actualizar_plantas()
	if Juego.festival_hoy().size() > 0 and float(Juego.datos.hora) >= 1020.0:
		preparar("res://assets/audio/musica/festival.wav")
	elif Juego.es_de_noche():
		preparar("res://assets/audio/musica/pueblo_noche.wav")
	else:
		preparar("res://assets/audio/musica/pueblo.wav")
	crear_lugares()
	crear_tren()


func configurar_objetos():
	for objeto in $Objetos.get_children():
		var tipo = objeto.get_meta("tipo", "")
		if tipo == "casa_rota" and int(Juego.datos.casa) >= 4:
			objeto.texture = load("res://assets/sprites/objetos/casa_nueva.png")
		if tipo == "sakura":
			objeto.modulate = color_de_estacion("sakura")
			if Juego.estacion() == 0:
				crear_petalos(objeto.position + Vector2(0, -30))
		elif tipo == "arbol" or tipo == "arbusto" or tipo == "bambu":
			objeto.modulate = color_de_estacion("arbol")
		if tipo == "farola" or tipo == "toro":
			agregar_luz(objeto.position.x, objeto.position.y - 24)

const OBJ = "res://assets/sprites/objetos/"
const PALABRAS_FESTIVAL = {
	"hanami": [["さくら", "sakura", "cerezo"], ["はなみ", "hanami", "ver las flores"], ["おべんとう", "obentou", "comida en caja"]],
	"tanabata": [["ほし", "hoshi", "estrella"], ["ねがい", "negai", "deseo"], ["たんざく", "tanzaku", "tira de papel"]],
	"tsukimi": [["つき", "tsuki", "luna"], ["まんげつ", "mangetsu", "luna llena"], ["だんご", "dango", "bolitas de arroz"]],
	"yukimi": [["ゆき", "yuki", "nieve"], ["ゆきだるま", "yukidaruma", "muñeco de nieve"], ["さむい", "samui", "hace frío"]],
}
const REGALO_FESTIVAL = {"hanami": "dango_hana", "tanabata": "omamori", "tsukimi": "dango", "yukimi": "te"}


func poner_festival():
	var f = Juego.festival_hoy()
	if f.is_empty():
		return
	poner_sprite(OBJ + "guirnalda.png", 300, 556)
	match f.id:
		"hanami":
			poner_sprite(OBJ + "manta_hanami.png", 300, 640)
			poner_sprite(OBJ + "manta_hanami.png", 372, 650)
		"tanabata":
			poner_sprite(OBJ + "bambu_tanabata.png", 230, 622, 2, [-4, -3, 8, 3])
		"tsukimi":
			poner_sprite(OBJ + "ofrenda_tsukimi.png", 230, 622, 2, [-14, -4, 28, 4])
		"yukimi":
			poner_sprite(OBJ + "yukidaruma.png", 230, 622, 2, [-8, -3, 16, 3])
			poner_sprite(OBJ + "yukidaruma.png", 400, 634, 2, [-8, -3, 16, 3])
	lugares.append({"accion": "festival", "pos": Vector2(230, 618), "radio": 30})


func usar_festival():
	var f = Juego.festival_hoy()
	var h = float(Juego.datos.hora) / 60.0
	if h < 17.0:
		await decir([Juego.linea("", f.jp, "", "Hoy es " + f.es + ". La fiesta empieza a las 17:00 en la plaza.")])
		return
	if Juego.hecho_hoy("festival"):
		await narrar("La gente ríe y conversa bajo los farolillos. ¡Qué noche tan bonita!")
		return
	Juego.marcar_hoy("festival")
	var palabras = PALABRAS_FESTIVAL[f.id]
	var lineas = [Juego.linea("", f.jp, "", "¡Bienvenido a " + f.es + "! Aprende estas palabras de la fiesta:")]
	for w in palabras:
		lineas.append(Juego.linea("", w[0], w[1], w[2]))
	await decir(lineas)
	if f.id == "tanabata":
		var deseos = ["にほんごが じょうずに なりますように", "みんなが げんきで いますように", "いつか とうきょうに いけますように"]
		var d = await elegir(deseos, "Escribe tu deseo en el たんざく")
		var es = ["Que mi japonés mejore.", "Que todos estén bien.", "Poder ir a Tokio algún día."]
		await decir([Juego.linea("", deseos[d], "", "Cuelgas el papel en el bambú: '" + es[d] + "' ～ように = ojalá que...")])
	var pregunta = palabras[randi() % palabras.size()]
	var opciones = []
	for x in palabras:
		opciones.append(x[2])
	opciones.shuffle()
	var r = await elegir(opciones, "¿Qué significa " + pregunta[0] + "?")
	if opciones[r] == pregunta[2]:
		Juego.sonido("correcto")
		await narrar("¡Correcto! Te regalan algo especial de la fiesta.")
		Juego.dar(REGALO_FESTIVAL[f.id])
		Juego.ganar(200)
	else:
		Juego.sonido("error")
		await narrar(pregunta[0] + " significa '" + pregunta[2] + "'. Igual te regalan algo por venir.")
		Juego.dar(REGALO_FESTIVAL[f.id])
	Juego.datos.festivales[f.id] = int(Juego.datos.festivales.get(f.id, 0)) + 1
	for id in ["hana", "tanaka", "yuki", "daisuke", "mori", "emi"]:
		Juego.sumar_amistad(id, 2)
	Juego.guardar()


func crear_adornos():
	if Juego.estacion() == 3:
		return
	var mariposas = CPUParticles2D.new()
	mariposas.texture = load("res://assets/sprites/objetos/mariposa.png")
	mariposas.position = Vector2(704, 150)
	mariposas.z_index = 40
	mariposas.amount = 6
	mariposas.lifetime = 6.0
	mariposas.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	mariposas.emission_rect_extents = Vector2(70, 70)
	mariposas.direction = Vector2(1, -0.3)
	mariposas.spread = 180.0
	mariposas.gravity = Vector2(0, 0)
	mariposas.initial_velocity_min = 6.0
	mariposas.initial_velocity_max = 14.0
	mariposas.color_ramp = crear_rampa_mariposas()
	add_child(mariposas)


func crear_rampa_mariposas():
	var rampa = Gradient.new()
	rampa.set_color(0, Color(1, 1, 1, 0))
	rampa.set_color(1, Color(1, 1, 1, 0))
	rampa.add_point(0.2, Color(1, 0.85, 0.95, 1))
	rampa.add_point(0.8, Color(1, 1, 0.8, 1))
	return rampa


func crear_petalos(posicion):
	var petalos = CPUParticles2D.new()
	petalos.texture = load("res://assets/sprites/objetos/petalo.png")
	petalos.position = posicion
	petalos.z_index = 50
	petalos.amount = 4
	petalos.lifetime = 5.0
	petalos.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	petalos.emission_rect_extents = Vector2(14, 8)
	petalos.direction = Vector2(1, 0.4)
	petalos.spread = 30.0
	petalos.gravity = Vector2(0, 8)
	petalos.initial_velocity_min = 4.0
	petalos.initial_velocity_max = 12.0
	petalos.angular_velocity_min = -60.0
	petalos.angular_velocity_max = 60.0
	add_child(petalos)


func crear_lugares():
	lugares.append_array([
		{"accion": "kenta", "pos": kenta.position, "radio": 24},
		{"accion": "hige", "pos": hige.position, "radio": 22},
		{"accion": "puerta", "pos": Vector2(96, 266), "radio": 18},
		{"accion": "konbini", "pos": Vector2(232, 266), "radio": 18},
		{"accion": "hana", "pos": Vector2(432, 266), "radio": 18},
		{"accion": "huerto", "pos": Vector2(88, 328), "radio": 44},
		{"accion": "santuario", "pos": Vector2(224, 432), "radio": 20},
		{"accion": "escuela", "pos": Vector2(120, 744), "radio": 20},
		{"accion": "estacion", "pos": Vector2(476, 136), "radio": 18},
		{"accion": "cabina", "pos": Vector2(240, 100), "radio": 16},
		{"accion": "interior", "lugar": "biblioteca", "pos": Vector2(466, 782), "radio": 18},
		{"accion": "interior", "lugar": "municipio", "pos": Vector2(724, 798), "radio": 18},
		{"accion": "interior", "lugar": "tienda_ropa", "pos": Vector2(731, 274), "radio": 16},
		{"accion": "letrero", "pos": Vector2(778, 268), "radio": 14, "datos": {"jp": "のうじょう →", "romaji": "noujou", "es": "Hacia la granja de la familia Ishida."}},
		{"accion": "salida", "escena": "res://escenas/mapas/granja.tscn", "destino": Vector2(24, 228), "pos": Vector2(790, 288), "radio": 16},
		{"accion": "salida", "escena": "res://escenas/mapas/colina.tscn", "destino": Vector2(20, 354), "pos": Vector2(792, 624), "radio": 16},
		{"accion": "pesca", "pos": Vector2(548, 380), "radio": 14},
		{"accion": "pesca", "pos": Vector2(548, 540), "radio": 14},
		{"accion": "pesca", "pos": Vector2(634, 428), "radio": 16},
		{"accion": "pesca", "pos": Vector2(636, 720), "radio": 14},
	])
	for letrero in LETREROS:
		var posicion = Vector2(letrero.x * 16 + 8, letrero.y * 16 + 14)
		lugares.append({"accion": "letrero", "pos": posicion, "radio": 18, "datos": letrero})


func animar(delta):
	mover_tren(delta)
	mover_pasajeros(delta)
	tiempo_hige += delta
	if tiempo_hige > 0.7:
		tiempo_hige = 0.0
		hige.frame = 1 - hige.frame


# ---------------- el tren local ----------------

func crear_tren():
	tren_local = Sprite2D.new()
	tren_local.texture = load("res://assets/sprites/objetos/tren_local.png")
	tren_local.offset = Vector2(0, -20)
	tren_local.position = Vector2(-200, 46)
	tren_local.visible = false
	add_child(tren_local)


func mover_tren(delta):
	var hora = float(Juego.datos.hora)
	if estado_tren == "":
		for h in HORAS_TREN:
			if hora >= h - 2 and hora < h + 4 and tren_hora != h:
				tren_hora = h
				estado_tren = "llegando"
				tren_local.position.x = ancho + 110
				tren_local.visible = true
				Juego.sonido("tren")
				Juego.sonido("anuncio")
		return
	if estado_tren == "llegando":
		# frena poco a poco hasta parar en el anden
		var falta = tren_local.position.x - PARADA_TREN
		var velocidad = max(18.0, falta * 1.2)
		tren_local.position.x -= velocidad * delta
		if tren_local.position.x <= PARADA_TREN:
			tren_local.position.x = PARADA_TREN
			estado_tren = "parado"
			tiempo_tren = 0.0
			bajar_pasajeros()
	elif estado_tren == "parado":
		tiempo_tren += delta
		if tiempo_tren > 9.0:
			estado_tren = "saliendo"
			velocidad_tren = 0.0
			Juego.sonido("tren")
	elif estado_tren == "saliendo":
		velocidad_tren = min(220.0, velocidad_tren + 45.0 * delta)
		tren_local.position.x -= velocidad_tren * delta
		if tren_local.position.x < -110:
			tren_local.visible = false
			estado_tren = ""


func bajar_pasajeros():
	var cantidad = 2 + randi() % 3
	var puertas = [301, 361, 399, 459]
	for i in cantidad:
		var estilo = {
			"piel": ["#f2d0b0", "#e8b990", "#c68a5e", "#f6dcc8"][randi() % 4],
			"pelo": PELO_PASAJEROS[randi() % PELO_PASAJEROS.size()],
			"peinado": randi() % 8,
			"estilo_ropa": [0, 1, 3, 5][randi() % 4],
			"ropa": ROPA_PASAJEROS[randi() % ROPA_PASAJEROS.size()],
			"pantalon": "#2a2a32",
			"accesorio": [0, 0, 1, 3][randi() % 4],
		}
		var nodo = Node2D.new()
		var x = puertas[i % puertas.size()]
		nodo.position = Vector2(x, 54)
		add_child(nodo)
		agregar_sombra(nodo)
		var capas = Juego.agregar_capas_npc(nodo, estilo)
		var camino = [Vector2(x, 62 + i * 4), Vector2(320, 70 + i * 4), Vector2(320, 120), Vector2(320 + randf_range(-6, 6), 250)]
		pasajeros.append({"nodo": nodo, "capas": capas, "camino": camino, "espera": i * 0.7, "paso": 0.0})


func mover_pasajeros(delta):
	for p in pasajeros:
		if p.espera > 0:
			p.espera -= delta
			continue
		if p.camino.size() == 0:
			continue
		var diferencia = p.camino[0] - p.nodo.position
		if diferencia.length() < 1.5:
			p.camino.pop_front()
			if p.camino.size() == 0:
				var tween = create_tween()
				tween.tween_property(p.nodo, "modulate:a", 0.0, 0.6)
				tween.tween_callback(p.nodo.queue_free)
			continue
		p.nodo.position += diferencia.normalized() * 32.0 * delta
		var fila = 0
		if abs(diferencia.x) > abs(diferencia.y):
			fila = 3 if diferencia.x > 0 else 2
		elif diferencia.y < 0:
			fila = 1
		p.paso += delta * 8.0
		for capa in p.capas:
			capa.frame = fila * 5 + 1 + int(p.paso) % 4
	for i in range(pasajeros.size() - 1, -1, -1):
		if pasajeros[i].camino.size() == 0 and pasajeros[i].espera <= 0:
			pasajeros.remove_at(i)


func mirar_a(id):
	if id == "kenta":
		mirar_al_jugador(kenta)
	else:
		super(id)


func mirar_al_jugador(sprite):
	var diferencia = jugador.position - sprite.position
	var fila = 0
	if abs(diferencia.x) > abs(diferencia.y):
		if diferencia.x > 0:
			fila = 3
		else:
			fila = 2
	else:
		if diferencia.y > 0:
			fila = 0
		else:
			fila = 1
	sprite.frame = fila * 5


func nombre_kenta():
	if int(Juego.datos.amistad_kenta) >= 2:
		return "けんた (Kenta)"
	return "???"


func hablar_con_kenta():
	mirar_al_jugador(kenta)
	var nombre = nombre_kenta()
	var paso = int(Juego.datos.paso)

	if paso == 0:
		await decir([
			Juego.narrar("Un niño te mira con curiosidad."),
			Juego.linea(nombre, "こんにちは！", "konnichiwa!", "¡Hola!", "feliz"),
			Juego.linea(nombre, "だれ？", "dare?", "¿Quién eres?"),
			Juego.narrar("No entiendes casi nada... Le muestras el papel con la dirección de tu casa nueva."),
			Juego.linea(nombre, "あ！ あの いえ！ あっち！", "a! ano ie! atchi!", "¡Ah! ¡Esa casa! ¡Por allá!", "feliz"),
			Juego.narrar("El niño señala a la izquierda, por la calle."),
		])
		Juego.datos.paso = 1
		Juego.datos.amistad_kenta = 1
		guardar_partida()
		actualizar_objetivo()

	elif paso == 1:
		await decir([Juego.linea(nombre, "あっち！ あっち！", "atchi! atchi!", "¡Por allá! ¡Por allá!")])

	elif paso == 2:
		await decir([
			Juego.linea(nombre, "あ！ また きた！", "a! mata kita!", "¡Ah! ¡Volviste!", "feliz"),
			Juego.linea(nombre, "これ、よめる？", "kore, yomeru?", "¿Puedes leer esto?"),
		])
		var resultado = await jugar_minijuego(CURSO.LECCIONES.vocales.items, 5, "El reto del niño")
		if resultado.aciertos >= 3:
			Juego.datos.amistad_kenta = 2
			Juego.sonido("logro")
			await decir([
				Juego.linea("???", "すごい！", "sugoi!", "¡Genial!", "feliz"),
				Juego.linea("???", "ぼく、けんた！ よろしく！", "boku, kenta! yoroshiku!", "¡Yo soy Kenta! ¡Mucho gusto!", "feliz"),
				Juego.narrar("Aprendiste un nombre: けんた (Kenta). Amistad con Kenta: nivel 2."),
				Juego.linea("けんた (Kenta)", "ともだち！", "tomodachi!", "¡Amigos!", "feliz"),
				Juego.narrar("¡Capítulo 1 completado! Habla con Hige para seguir aprendiendo."),
			])
			Juego.datos.amistad["kenta"] = 2
			Juego.datos.paso = 3
			guardar_partida()
			actualizar_objetivo()
		else:
			await decir([Juego.linea(nombre, "うーん… もう いっかい！", "uun... mou ikkai!", "Mmm... ¡Otra vez!")])

	else:
		await hablar_con_vecino("kenta")


func hablar_con_hige():
	var paso = int(Juego.datos.paso)

	if paso == 0:
		await decir([Juego.narrar("Un gato gris duerme frente a la casa. Ronca muy bajito: «nyaa... zzz».")])

	elif paso == 1:
		var nombre = Juego.datos.nombre
		await decir([
			Juego.narrar("Un gato gris duerme frente a la puerta. De pronto, abre un ojo."),
			Juego.linea("Gato", "にゃ？", "nya?", "¿Eh?"),
			Juego.linea(HIGE, "", "", "¡Vaya! ¡Por fin llegó alguien! Y hablas español... yo también, un poquito.", "feliz"),
			Juego.linea(HIGE, "ひげ", "hige", "Me llamo Hige. Significa «bigote». Bonito, ¿verdad?"),
			Juego.linea(HIGE, Juego.nombre_en_katakana(nombre), "", "Así que te llamas " + nombre + ". En japonés tu nombre se escribe así."),
			Juego.linea(HIGE, "", "", "¿Vienes desde " + Juego.datos.pais + "? ¡Qué lejos! Esta casa era de un viejo amigo mío..."),
			Juego.linea(HIGE, "", "", "Si quieres vivir aquí, vas a necesitar hablar con la gente. Empecemos por lo más básico."),
			Juego.linea(HIGE, "", "", "Las vocales japonesas suenan igual que en español: a, i, u, e, o. ¡Ya tienes ventaja!"),
		])
		await mostrar_leccion("vocales")
		await jugar_minijuego(CURSO.LECCIONES.vocales.items, 10, "Kana que caen")
		completar_leccion("vocales")
		Juego.sonido("logro")
		await decir([
			Juego.linea(HIGE, "", "", "¡Nada mal! Cada letra que aprendes es una semilla. Las planté en tu huerto, frente a la casa.", "feliz"),
			Juego.linea(HIGE, "", "", "Si las repasas cada día, crecen. Si las olvidas, se marchitan."),
			Juego.linea(HIGE, "", "", "Ahora vuelve con el niño de la estación. Seguro que ahora le entiendes un poquito más."),
		])
		Juego.datos.paso = 2
		guardar_partida()
		actualizar_objetivo()

	elif paso == 2:
		await decir([Juego.linea(HIGE, "", "", "Ve con el niño de la estación. Y cada día traza las vocales en el escritorio de tu casa: así se quedan en tu memoria.")])

	else:
		await hablar_con_vecino("hige")


func actualizar_plantas():
	for sprite in plantas.values():
		sprite.queue_free()
	plantas.clear()
	var ids = []
	for id in Juego.datos.lecciones:
		if Juego.datos.huerto.has(id):
			ids.append(id)
	if ids.size() > 21:
		ids = ids.slice(ids.size() - 21)
	for i in ids.size():
		var sprite = Sprite2D.new()
		sprite.texture = load("res://assets/sprites/mapas/plantas.png")
		sprite.hframes = 5
		sprite.offset = Vector2(0, -8)
		sprite.position = Vector2(40 + (i % 7) * 16, 318 + (i / 7) * 16)
		sprite.frame = cuadro_planta(Juego.datos.huerto[ids[i]])
		add_child(sprite)
		plantas[ids[i]] = sprite


func cuadro_planta(planta):
	var dias = (Time.get_unix_time_from_system() - float(planta.repaso)) / 86400.0
	if dias >= 2.0:
		return 4
	return int(planta.nivel)


func usar_huerto():
	if Juego.datos.huerto.size() == 0:
		await decir([Juego.narrar("Un pedazo de tierra vacío. Parece buena tierra para plantar algo.")])
		return

	await decir([
		Juego.narrar("Tu huerto de palabras: " + resumen_huerto()),
		Juego.narrar("Vamos a regarlo. Responde bien y tus plantas crecerán."),
	])
	var resultado = await jugar_minijuego(items_de(Juego.datos.huerto.keys()), 8, "Regar el huerto")

	var hoy = Time.get_date_string_from_system()
	var ahora = Time.get_unix_time_from_system()
	var crecieron = 0
	var cosecha = 0
	for id in Juego.datos.huerto:
		var planta = Juego.datos.huerto[id]
		planta.repaso = ahora
		var acerto = false
		for item in CURSO.LECCIONES[id].items:
			if resultado.correctos.has(item.kana):
				acerto = true
		if acerto and planta.crecio != hoy and int(planta.nivel) < 3:
			planta.nivel = int(planta.nivel) + 1
			planta.crecio = hoy
			crecieron += 1
		elif acerto and planta.crecio != hoy and int(planta.nivel) == 3:
			planta.crecio = hoy
			cosecha += 1
			Juego.dar(["daikon", "ninjin", "kabocha"][randi() % 3])
	actualizar_plantas()
	guardar_partida()

	if cosecha > 0:
		await narrar("¡Las plantas con flor dieron fruto! Cosechaste " + str(cosecha) + " verduras. Puedes venderlas o regalarlas.")
	if crecieron > 0:
		Juego.sonido("logro")
		await decir([Juego.narrar("¡" + str(crecieron) + " plantas crecieron! Vuelve mañana para seguir regando.")])
	else:
		await decir([Juego.narrar("Tus plantas están regadas. Vuelve mañana para que sigan creciendo.")])


func usar_lugar_extra(lugar):
	match lugar.accion:
		"festival":
			usar_festival()
		"kenta":
			hablar_con_kenta()
		"hige":
			hablar_con_hige()
		"puerta":
			usar_puerta()
		"konbini":
			if int(Juego.datos.paso) >= HISTORIA.NPCS.tanaka.desde:
				ir_a("res://escenas/interiores/konbini.tscn", Vector2(160, 170))
			else:
				decir([
					Juego.linea("Cartel", "じゅんびちゅう", "junbichuu", "En preparación."),
					Juego.narrar("Parece que la tienda abrirá más adelante."),
				])
		"hana":
			usar_casa_hana()
		"huerto":
			usar_huerto()
		"santuario":
			usar_santuario()
		"escuela":
			if int(Juego.datos.paso) >= HISTORIA.FINAL:
				entrar("escuela")
			else:
				decir([
					Juego.linea("Cartel", "きゅうこう", "kyuukou", "Cerrada por ahora."),
					Juego.narrar("La escuela está cerrada. Por la ventana ves pupitres llenos de polvo... Algún día habrá clases otra vez."),
				])
		"estacion":
			usar_estacion()
		"cabina":
			usar_cabina()
		"interior":
			entrar(lugar.lugar)
		"pesca":
			pescar()


func usar_puerta():
	if int(Juego.datos.paso) == 0:
		await narrar("Una casa vieja con el techo roto... ¿Será la tuya?")
		return
	ir_a("res://escenas/interiores/casa.tscn", Vector2(160, 168))


func entrar(nombre):
	var horarios = {"biblioteca": [9, 19], "municipio": [8, 17], "tienda_ropa": [10, 20], "casa_hana": [7, 21], "estacion": [5, 23], "escuela": [8, 17]}
	var h = float(Juego.datos.hora) / 60.0
	var horario = horarios[nombre]
	if h < horario[0] or h >= horario[1]:
		await decir([
			Juego.linea("Cartel", "へいてん", "heiten", "Cerrado."),
			Juego.narrar("Abre de " + str(horario[0]) + ":00 a " + str(horario[1]) + ":00."),
		])
		return
	ir_a("res://escenas/interiores/" + nombre + ".tscn", Vector2(160, 168))


func paso_de(npc):
	for i in HISTORIA.PASOS.size():
		if HISTORIA.PASOS[i].npc == npc:
			return i + 3
	return 99


func usar_casa_hana():
	if int(Juego.datos.paso) <= paso_de("hana"):
		await narrar("La casa de la abuelita. Huele a sopa de miso.")
		return
	var h = float(Juego.datos.hora) / 60.0
	if h >= 7.0 and h < 21.0:
		await decir([Juego.linea("", "おじゃまします", "ojama shimasu", "Se dice al entrar a casa ajena: 'perdón por la molestia'.")])
	await entrar("casa_hana")


func alguien_con_corazones():
	for id in ROMANCE.NPCS:
		if int(Juego.datos.corazones.get(id, 0)) >= 3:
			return true
	return false


func usar_santuario():
	var opciones = ["Rezar"]
	var puede_comprar = int(Juego.datos.paso) >= paso_confesion() and alguien_con_corazones() and Juego.datos.pareja == "" and not Juego.tiene("omamori")
	if puede_comprar:
		opciones.append("Comprar omamori de en-musubi (1000 円)")
	opciones.append("Irse")
	var i = await elegir(opciones, "じんじゃ (Santuario)")
	if i == 0:
		Juego.sonido("correcto")
		await narrar("Aplaudes dos veces y cierras los ojos. Sientes una brisa cálida... como si alguien te cuidara.")
		if not Juego.hecho_hoy("rezar"):
			Juego.marcar_hoy("rezar")
			Juego.sumar_amistad("hige", 1)
	elif puede_comprar and i == 1:
		if Juego.pagar(1000):
			Juego.dar("omamori")
			await narrar("Recibiste un おまもり (omamori) de en-musubi: el amuleto del amor. Dáselo a la persona que elijas. Esta decisión no se puede deshacer.")
		else:
			await narrar("No tienes suficiente dinero.")


func usar_estacion():
	await entrar("estacion")


func usar_cabina():
	await narrar("こうしゅうでんわ (teléfono público). Cada llamada cuesta 10 円.")
	if int(Juego.datos.monedas) < 10:
		return
	await usar_ventana("res://scripts/telefono.gd", ["cabina", null])


func pescar():
	if not Juego.tiene("cana"):
		if int(Juego.datos.paso) > paso_de("daisuke"):
			Juego.dar("cana")
			await decir(convertir([["daisuke", "この つりざお、あげる！", "kono tsurizao, ageru!", "¡Te regalo esta caña!", "feliz"]]))
		else:
			await narrar("Se ven peces en el agua. Necesitas una caña de pescar... quizás algún pescador te preste una.")
			return
	await usar_ventana("res://scripts/pesca.gd", [items_de(Juego.datos.lecciones)])
