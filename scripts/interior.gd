extends "res://scripts/mapa.gd"

@export var lugar = "casa"

var animales_cuarto = []
var gallinas = []
var tiempo_animales = 0.0
var alumnos = []
var tiempo_alumnos = 0.0
var aviso_tren = -1

const FRASES_ALUMNOS = [
	["せんせい、しつもん！", "sensei, shitsumon!", "¡Maestra, una pregunta!"],
	["きょうの きゅうしょくは カレーだよ！", "kyou no kyuushoku wa karee da yo!", "¡Hoy el almuerzo de la escuela es curry!"],
	["しゅくだい、わすれた…", "shukudai, wasureta...", "Olvidé la tarea..."],
	["ひらがな、ぜんぶ かけるよ！", "hiragana, zenbu kakeru yo!", "¡Ya puedo escribir todo el hiragana!"],
	["おにいさん、どこから きたの？", "oniisan, doko kara kita no?", "¿De dónde vienes?"],
]
const HORAS_TREN = [495, 1060]

const PUEBLO = "res://escenas/mapas/pueblo.tscn"
const GRANJA = "res://escenas/mapas/granja.tscn"
const CUARTOS = "res://escenas/interiores/"
const COLINA = "res://escenas/mapas/colina.tscn"
# musica de las habitaciones que comparten la del edificio
const MUSICA_DE = {"ishida_cocina": "casa_ishida", "oficina": "municipio", "sala_infantil": "biblioteca", "hana_cocina": "casa_ishida",
	"casa_hana": "casa_ishida", "konbini_almacen": "konbini", "escuela": "biblioteca",
	"casa_tanaka": "casa_ishida", "casa_daisuke": "casa_ishida", "casa_mori": "casa_ishida", "casa_emi": "biblioteca", "casa_yuki": "casa_ishida", "aoba": "konbini",
	"escuela_pasillo": "biblioteca", "salon_musica": "biblioteca", "salon_arte": "biblioteca", "enfermeria": "biblioteca"}
const COMIDA = ["onigiri", "pan", "leche", "te", "dango", "chocolate", "ichigo", "ringo", "mikan", "tamago", "kome", "flor", "libro", "cd", "tela"]
const MATERIALES = ["madera", "clavos", "tejas", "pintura"]
const MUEBLES = ["chabudai", "zabuton", "lampara", "estante", "reloj", "tele", "kotatsu", "cama", "florero", "cuadro", "nevera", "radio", "planta"]
const LUGAR_MUEBLE = {
	"chabudai": [160, 120, true], "zabuton": [130, 128, false], "lampara": [258, 64, false], "estante": [226, 62, true],
	"reloj": [176, 28, false], "tele": [186, 76, true], "kotatsu": [236, 134, true], "florero": [300, 178, false],
	"cuadro": [214, 30, false], "nevera": [26, 116, true], "radio": [290, 104, false], "planta": [112, 178, false],
}
const REPARACIONES = [
	{"texto": "Arreglar el piso y las paredes", "materiales": {"madera": 5, "clavos": 5}, "precio": 500},
	{"texto": "Arreglar el techo y pintar", "materiales": {"tejas": 6, "madera": 3, "pintura": 2}, "precio": 800},
	{"texto": "Construir la escalera al segundo piso", "materiales": {"madera": 10, "clavos": 8}, "precio": 1500},
	{"texto": "Terminar la fachada y el jardín", "materiales": {"pintura": 3, "tejas": 4}, "precio": 1200},
]
const SALIDAS = {
	"casa": [Vector2(96, 282), "Tu casa"], "konbini": [Vector2(232, 282), "Konbini"], "biblioteca": [Vector2(466, 796), "Biblioteca"],
	"municipio": [Vector2(724, 812), "Municipio"], "tienda_ropa": [Vector2(731, 286), "Tienda de ropa"],
	"casa_ishida": [Vector2(410, 206), "Casa de los Ishida", GRANJA], "establo": [Vector2(180, 216), "Establo", GRANJA],
	"ishida_cocina": [Vector2(285, 66), "Sala", CUARTOS + "casa_ishida.tscn"],
	"oficina": [Vector2(288, 64), "Municipio", CUARTOS + "municipio.tscn"],
	"sala_infantil": [Vector2(287, 64), "Biblioteca", CUARTOS + "biblioteca.tscn"],
	"konbini_almacen": [Vector2(300, 72), "Konbini", CUARTOS + "konbini.tscn"],
	"casa_hana": [Vector2(432, 282), "Pueblo"], "hana_cocina": [Vector2(285, 66), "Sala", CUARTOS + "casa_hana.tscn"],
	"escuela": [Vector2(120, 760), "Pueblo"], "estacion": [Vector2(476, 146), "Pueblo"],
	"templo": [Vector2(320, 170), "Colina", COLINA],
	"casa_tanaka": [Vector2(70, 314), "Colina", COLINA], "casa_daisuke": [Vector2(440, 314), "Colina", COLINA],
	"aoba": [Vector2(190, 314), "Colina", COLINA], "casa_mori": [Vector2(90, 536), "Colina", COLINA],
	"casa_emi": [Vector2(230, 536), "Colina", COLINA], "casa_yuki": [Vector2(380, 538), "Colina", COLINA],
	"escuela_pasillo": [Vector2(285, 80), "Aula", CUARTOS + "escuela.tscn"],
	"salon_musica": [Vector2(58, 72), "Pasillo", CUARTOS + "escuela_pasillo.tscn"],
	"salon_arte": [Vector2(160, 72), "Pasillo", CUARTOS + "escuela_pasillo.tscn"],
	"enfermeria": [Vector2(262, 72), "Pasillo", CUARTOS + "escuela_pasillo.tscn"],
}


func _ready():
	nombre_mapa = lugar
	ancho = 320
	alto = 192
	exterior = false
	var fondo = get_node_or_null("Fondo")
	if fondo == null:
		fondo = Sprite2D.new()
		fondo.name = "Fondo"
		fondo.centered = false
		fondo.z_index = -2
		add_child(fondo)
	fondo.texture = load("res://assets/sprites/interiores/" + nombre_fondo() + ".png")
	crear_bordes()
	crear_pared(0, 0, 320, 52)
	crear_pared(0, 0, 8, 192)
	crear_pared(312, 0, 8, 192)
	if lugar == "casa_arriba":
		lugares.append({"accion": "salida", "escena": "res://escenas/interiores/casa.tscn", "destino": Vector2(34, 92), "pos": Vector2(40, 72), "radio": 18})
	else:
		var salida = SALIDAS[lugar]
		var escena = PUEBLO
		if salida.size() > 2:
			escena = salida[2]
		lugares.append({"accion": "salida", "escena": escena, "destino": salida[0], "pos": Vector2(160, 180), "radio": 18})
	match lugar:
		"casa":
			armar_casa()
		"casa_arriba":
			armar_arriba()
		"konbini":
			armar_konbini()
		"biblioteca":
			armar_biblioteca()
		"municipio":
			armar_municipio()
		"tienda_ropa":
			armar_tienda()
		"casa_ishida":
			armar_casa_ishida()
		"establo":
			armar_establo()
		"ishida_cocina":
			armar_cocina_ishida()
		"oficina":
			armar_oficina()
		"sala_infantil":
			armar_sala_infantil()
		"konbini_almacen":
			armar_almacen()
		"casa_hana":
			armar_casa_hana()
		"hana_cocina":
			armar_cocina_hana()
		"escuela":
			armar_escuela()
		"estacion":
			armar_estacion()
		"templo":
			armar_templo()
		"casa_tanaka", "casa_daisuke", "casa_mori", "casa_emi", "casa_yuki", "aoba":
			armar_casa_vecino()
		"escuela_pasillo":
			armar_pasillo()
		"salon_musica":
			armar_musica()
		"salon_arte":
			armar_arte()
		"enfermeria":
			armar_enfermeria()
	preparar("res://assets/audio/musica/" + MUSICA_DE.get(lugar, lugar) + ".wav")
	agregar_luz(160, 40, 140)
	if lugar == "casa":
		revisar_casa()


func nombre_fondo():
	if lugar == "casa":
		return ["casa_0", "casa_1", "casa_2", "casa_2", "casa_2"][min(4, int(Juego.datos.casa))]
	return lugar


func objeto(nombre, x, y, accion, colision = [], datos_extra = {}):
	var ruta = "res://assets/sprites/interiores/" + nombre + ".png"
	var sprite = poner_sprite(ruta, x, y, 2, colision)
	if accion != "":
		var l = {"accion": accion, "pos": Vector2(x, y + 6), "radio": 22}
		if colision.size() == 4:
			l["caja"] = Rect2(x + colision[0], y + colision[1], colision[2], colision[3])
		l.merge(datos_extra)
		lugares.append(l)
	return sprite


# adornos de pared y alfombras: siempre quedan detras de todo
func adorno(nombre, x, y):
	var sprite = objeto(nombre, x, y, "")
	sprite.z_index = -1
	return sprite


# ---------------- tu casa ----------------

func armar_casa():
	objeto("futon", 44, 164, "dormir", [-14, -30, 28, 30])
	objeto("telefono", 68, 72, "telefono", [-10, -8, 20, 8])
	objeto("armario", 296, 64, "armario", [-14, -10, 28, 10])
	objeto("escritorio", 118, 68, "escritorio", [-20, -6, 40, 6])
	if int(Juego.datos.casa) < 4:
		objeto("herramientas", 262, 170, "reparar", [-14, -8, 28, 8])
	if int(Juego.datos.casa) >= 1:
		adorno("calendario", 262, 30)
		adorno("alfombra_redonda", 160, 136)
	if int(Juego.datos.casa) >= 3:
		objeto("escalera_subida", 34, 62, "")
		lugares.append({"accion": "salida", "escena": "res://escenas/interiores/casa_arriba.tscn", "destino": Vector2(110, 80), "pos": Vector2(34, 70), "radio": 16})
	for id in Juego.datos.muebles:
		if not LUGAR_MUEBLE.has(id):
			continue
		var d = LUGAR_MUEBLE[id]
		var colision = []
		if d[2]:
			colision = [-14, -8, 28, 8]
		var sprite = objeto("m_" + id, d[0], d[1], "mueble", colision, {"id": id})
		if d[1] < 40:
			sprite.z_index = -1


func armar_arriba():
	adorno("escalera_bajada", 40, 90)
	if Juego.datos.muebles.has("cama"):
		objeto("m_cama", 80, 110, "dormir", [-14, -8, 28, 8])
	else:
		objeto("futon", 80, 110, "dormir", [-14, -30, 28, 30])
	lugares.append({"accion": "balcon", "pos": Vector2(90, 60), "radio": 24})
	objeto("estante_libros_alto", 160, 62, "", [-16, -6, 32, 6])
	objeto("lampara_pie", 182, 64, "", [-4, -3, 8, 3])
	objeto("maletas", 290, 70, "", [-12, -4, 24, 4])
	adorno("poster_montana", 262, 32)
	objeto("chabudai_te", 162, 140, "", [-18, -6, 36, 6])
	objeto("zabuton_azul", 130, 140, "")
	objeto("zabuton_azul", 194, 140, "")
	objeto("ficus", 300, 178, "", [-6, -4, 12, 4])


func revisar_casa():
	if Juego.datos.mensajes.size() > 0:
		avisar("☎ Tienes " + str(Juego.datos.mensajes.size()) + " mensaje(s) en la contestadora")
	var hora = float(Juego.datos.hora)
	if hora >= 18 * 60 and int(Juego.datos.llamada_hoy) == 0 and randf() < 0.5:
		var posibles = []
		for e in VECINOS.ENTRANTES:
			if Juego.datos.telefonos.has(e.id):
				if e.id == "rei" and int(Juego.datos.corazones.get("rei", 0)) < 1:
					continue
				posibles.append(e)
		if posibles.size() > 0:
			Juego.datos.llamada_hoy = 1
			await get_tree().create_timer(1.5).timeout
			Juego.sonido("telefono")
			await decir([Juego.narrar("¡Riiing! ¡Riiing! El teléfono está sonando.")])
			await usar_ventana("res://scripts/telefono.gd", ["entrante", posibles[randi() % posibles.size()]])


func comprar_boleto():
	var tokio = int(Juego.datos.corazones.get("rei", 0)) >= 1
	if not tokio:
		await decir([Juego.linea("Taquilla", "きっぷ", "kippu", "Por ahora el tren a Tokio está lleno. Vuelve más adelante.")])
		return
	var i = await elegir(["Comprar boleto a Tokio (300 円)", "Quedarme"], "きっぷうりば (Taquilla)")
	if i != 0:
		return
	if not Juego.pagar(300):
		await narrar("No tienes suficiente dinero para el boleto (きっぷ).")
		return
	Juego.sonido("tren")
	ir_a("res://escenas/mapas/tokio.tscn", Vector2(620, 204))


const PRODUCTOS = [["ジュース", "jugo"], ["パン", "pan"], ["コーヒー", "café"], ["アイス", "helado"], ["チョコ", "chocolate"],
	["ノート", "cuaderno"], ["ペン", "bolígrafo"], ["カップラーメン", "ramen instantáneo"], ["ミルク", "leche"], ["おにぎり", "onigiri"]]


func reponer_estantes():
	if Juego.hecho_hoy("reponer"):
		await narrar("Los estantes ya están llenos. ¡Buen trabajo hoy!")
		return
	var i = await elegir(["Ayudar a ordenar (reponer)", "Ahora no"], "スタッフ (Personal)")
	if i != 0:
		return
	Juego.marcar_hoy("reponer")
	var ganado = 0
	for ronda in 3:
		var correcto = PRODUCTOS[randi() % PRODUCTOS.size()]
		var opciones = [correcto]
		while opciones.size() < 3:
			var otro = PRODUCTOS[randi() % PRODUCTOS.size()]
			if not opciones.has(otro):
				opciones.append(otro)
		opciones.shuffle()
		var textos = []
		for o in opciones:
			textos.append(o[0])
		var cual = await elegir(textos, "¿Dónde va: " + correcto[1] + "?")
		if opciones[cual] == correcto:
			ganado += 50
			Juego.sonido("correcto")
		else:
			Juego.sonido("error")
			await narrar("Era " + correcto[0] + " (" + correcto[1] + ").")
	if ganado > 0:
		Juego.ganar(ganado)
	await narrar("Terminaste de ordenar. Ganaste " + str(ganado) + " 円.")


func agregar_animal(ruta, x, y):
	var sprite = Sprite2D.new()
	sprite.texture = load(ruta)
	sprite.hframes = 2
	sprite.offset = Vector2(0, -sprite.texture.get_height() / 2.0 + 2)
	sprite.position = Vector2(x, y)
	sprite.frame = randi() % 2
	escenario().add_child(sprite)
	animales_cuarto.append(sprite)
	return sprite


func luz_de_ventana(x0, x1):
	# rayo de luz que entra por la ventana, con polvito flotando
	var rayo = Polygon2D.new()
	rayo.polygon = PackedVector2Array([Vector2(x0 + 2, 20), Vector2(x1 - 2, 20), Vector2(x1 + 30, 170), Vector2(x0 + 20, 170)])
	rayo.color = Color(1.0, 0.95, 0.7, 0.1)
	rayo.z_index = 2
	add_child(rayo)
	var polvo = CPUParticles2D.new()
	polvo.position = Vector2((x0 + x1) / 2.0 + 20, 100)
	polvo.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	polvo.emission_rect_extents = Vector2(22, 60)
	polvo.amount = 14
	polvo.lifetime = 5.0
	polvo.gravity = Vector2(0, 2)
	polvo.initial_velocity_min = 1.0
	polvo.initial_velocity_max = 4.0
	polvo.direction = Vector2(1, 0)
	polvo.spread = 180.0
	polvo.color = Color(1, 1, 0.85, 0.6)
	polvo.z_index = 2
	add_child(polvo)


func animar(delta):
	if lugar == "estacion":
		revisar_tren()
	if alumnos.size() > 0:
		mover_alumnos(delta)
	tiempo_animales += delta
	if tiempo_animales > 0.5:
		tiempo_animales = 0.0
		if animales_cuarto.size() > 0:
			var a = animales_cuarto[randi() % animales_cuarto.size()]
			a.frame = 1 - a.frame
		if lugar == "establo" and randf() < 0.03:
			Juego.sonido(["muu", "gallina"][randi() % 2])
	for g in gallinas:
		mover_gallina(g, delta)


func mover_gallina(g, delta):
	if g.espera > 0:
		g.espera = g.espera - delta
		return
	var sprite = g.sprite
	var diferencia = g.meta - sprite.position
	if diferencia.length() < 2:
		g.meta = Vector2(randf_range(30, 290), randf_range(130, 176))
		g.espera = randf_range(1.0, 4.0)
		return
	sprite.position += diferencia.normalized() * 14.0 * delta
	sprite.flip_h = diferencia.x < 0


func mirar(nombre, x, y, colision, jp, romaji, es, leccion = ""):
	var extra = {"datos": [jp, romaji, es]}
	if leccion != "":
		extra["leccion"] = leccion
	objeto(nombre, x, y, "mirar", colision, extra)


func armar_almacen():
	objeto("estante_almacen", 60, 96, "reponer", [-30, -8, 60, 8])
	objeto("estante_almacen", 150, 96, "reponer", [-30, -8, 60, 8])
	mirar("cajas_pila", 260, 150, [-18, -6, 36, 6], "にもつ", "nimotsu", "Cajas (にもつ = paquetes) que llegaron en el camión de la mañana.")
	objeto("cajas_pila", 60, 170, "", [-18, -6, 36, 6])
	mirar("m_nevera", 290, 90, [-12, -6, 24, 6], "れいぞうこ", "reizouko", "Un refrigerador (れいぞうこ) lleno de bebidas frías.")


func armar_casa_hana():
	lugares.append({"accion": "cuarto", "escena": "hana_cocina", "pos": Vector2(285, 60), "radio": 16})
	mirar("butsudan", 36, 62, [-14, -6, 28, 6], "ぶつだん", "butsudan", "El altar de la familia. Hay una foto del esposo de Hana y una flor fresca.")
	objeto("tansu", 98, 62, "", [-19, -6, 38, 6])
	objeto("florero", 176, 60, "", [-5, -3, 10, 3])
	mirar("m_tele", 232, 72, [-14, -6, 28, 6], "テレビ", "terebi", "Una tele vieja. Hana ve el pronóstico del tiempo cada mañana.")
	adorno("alfombra_redonda", 160, 150)
	mirar("kotatsu_naranja", 160, 142, [-22, -8, 44, 8], "こたつ", "kotatsu", "Una mesa con manta y calefactor. Encima hay mandarinas (みかん) para todos.")
	objeto("zabuton_morado", 128, 144, "")
	objeto("zabuton_morado", 192, 144, "")
	objeto("zabuton_rojo", 160, 160, "")
	objeto("cesta", 222, 160, "", [-8, -4, 16, 4])
	objeto("andon", 290, 150, "", [-6, -3, 12, 3])
	mirar("bonsai", 30, 172, [-8, -3, 16, 3], "ぼんさい", "bonsai", "Un bonsái que Hana cuida desde hace treinta años.")


func armar_cocina_hana():
	objeto("cocina_hana", 70, 66, "cocinar", [-34, -10, 68, 10])
	objeto("alacena", 180, 64, "", [-18, -6, 36, 6])
	objeto("estante_frascos", 226, 62, "", [-17, -6, 34, 6])
	mirar("m_nevera", 290, 68, [-12, -6, 24, 6], "れいぞうこ", "reizouko", "Dentro hay tofu, miso y verduras.")
	mirar("mesa_cocina", 160, 132, [-24, -6, 48, 6], "おかず", "okazu", "Platitos con acompañamientos (おかず) para el almuerzo.")
	objeto("silla_simple", 126, 132, "")
	objeto("silla_simple", 194, 132, "")
	objeto("cesta", 40, 170, "", [-8, -4, 16, 4])
	objeto("maceta_flores", 298, 176, "", [-6, -4, 12, 4])


func armar_escuela():
	var h = float(Juego.datos.hora) / 60.0
	var hay_clase = int(Juego.datos.paso) >= HISTORIA.FINAL and h >= 8.0 and h < 15.0 and not Juego.es_fin_de_semana()
	if hay_clase:
		poner_alumnos()
		Juego.sonido("chaimu")
	lugares.append({"accion": "cuarto", "escena": "escuela_pasillo", "pos": Vector2(285, 60), "radio": 16})
	objeto("escritorio_maestro", 160, 72, "mirar", [-28, -8, 56, 8], {"datos": ["せんせい", "sensei", "El escritorio de la maestra (せんせい). Hay exámenes por corregir."], "leccion": "razones"})
	for x in [60, 110, 210, 260]:
		for y in [116, 152]:
			objeto("pupitre", x, y, "pupitre", [-10, -4, 20, 4])
	mirar("taquillas", 50, 184, [-30, -6, 60, 6], "ロッカー", "rokkaa", "Los casilleros de los alumnos. Cada uno tiene un nombre escrito.")
	objeto("estante_libros_bajo", 272, 184, "", [-18, -6, 36, 6])
	objeto("globo", 222, 70, "", [-6, -4, 12, 4])
	lugares.append({"accion": "mirar", "pos": Vector2(120, 54), "radio": 26, "datos": ["にほんご", "nihongo", "En la pizarra dice 'japonés'. Abajo hay frases de ejemplo de la clase."], "leccion": "kanji4"})


func poner_alumnos():
	var sitios = [[60, 108], [110, 108], [210, 108], [260, 108], [60, 144], [210, 144], [260, 144]]
	for i in sitios.size():
		var nino = Sprite2D.new()
		nino.texture = load("res://assets/sprites/personajes/nino_" + str(i % 4 + 1) + ".png")
		nino.hframes = 5
		nino.vframes = 4
		nino.frame = 5
		nino.offset = Vector2(0, -12)
		nino.position = Vector2(sitios[i][0], sitios[i][1])
		escenario().add_child(nino)
		alumnos.append(nino)
	lugares.append({"accion": "alumnos", "pos": Vector2(160, 136), "radio": 60})


func mover_alumnos(delta):
	# de vez en cuando un niño voltea a mirar o levanta la cabeza
	tiempo_alumnos += delta
	if tiempo_alumnos < 1.2:
		return
	tiempo_alumnos = 0.0
	for nino in alumnos:
		nino.frame = 5
	if alumnos.size() > 0 and randf() < 0.6:
		var nino = alumnos[randi() % alumnos.size()]
		nino.frame = [10, 15, 0][randi() % 3]


func revisar_tren():
	# avisa por los altavoces cuando llega el tren
	var hora = int(Juego.datos.hora)
	for h in HORAS_TREN:
		if hora >= h - 1 and hora <= h + 2 and aviso_tren != h:
			aviso_tren = h
			Juego.sonido("anuncio")
			avisar("まもなく でんしゃが まいります — El tren está por llegar")


func armar_estacion():
	objeto("ventanilla_boletos", 252, 80, "boletos", [-40, -10, 80, 10])
	mirar("maquina_boletos", 120, 80, [-10, -6, 20, 6], "きっぷ", "kippu", "Una máquina de boletos (きっぷ). Eliges el destino y pagas.", "viajar")
	objeto("banco", 80, 140, "", [-16, -4, 32, 4])
	objeto("banco", 200, 150, "", [-16, -4, 32, 4])
	objeto("planta_grande", 300, 180, "", [-6, -4, 12, 4])
	objeto("paraguero", 30, 170, "")
	objeto("maletas", 116, 146, "", [-12, -4, 24, 4])
	lugares.append({"accion": "mirar", "pos": Vector2(160, 54), "radio": 26, "datos": ["じこくひょう", "jikokuhyou", "El horario de trenes. Solo pasan dos al día: 8:15 y 17:40."], "leccion": "kanji5"})
	lugares.append({"accion": "mirar", "pos": Vector2(266, 54), "radio": 22, "datos": ["ろせんず", "rosenzu", "El mapa de la línea. Desde aquí hasta Tokio (とうきょう) son tres horas."]})


func armar_templo():
	objeto("altar_templo", 160, 84, "rezar_templo", [-38, -12, 76, 12])
	objeto("mokugyo", 110, 96, "mokugyo", [-10, -4, 20, 4])
	mirar("taiko", 252, 76, [-11, -4, 22, 4], "たいこ", "taiko", "Un tambor (たいこ). Lo tocan en los festivales del pueblo.")
	for x in [130, 160, 190]:
		for y in [128, 152]:
			objeto("zabuton_morado", x, y, "")
	objeto("andon", 40, 120, "", [-6, -3, 12, 3])
	objeto("andon", 280, 120, "", [-6, -3, 12, 3])
	agregar_luz(160, 70, 90)


func armar_casa_vecino():
	match lugar:
		"casa_tanaka":
			mirar("m_tele", 36, 72, [-14, -6, 28, 6], "やきゅう", "yakyuu", "Tanaka ve el béisbol (やきゅう) todas las noches.")
			mirar("olla_ramen", 100, 64, [-10, -4, 20, 4], "なべ", "nabe", "La olla (なべ) de su vieja tienda. Todavía hace caldo los domingos.")
			adorno("poster_beisbol", 190, 36)
			objeto("estante_sake", 228, 62, "", [-17, -6, 34, 6])
			objeto("caja_cervezas", 288, 66, "", [-12, -4, 24, 4])
			adorno("alfombra_azul", 160, 152)
			mirar("mesa_baja", 160, 140, [-24, -4, 48, 4], "ちゃわん", "chawan", "Dos tazones de té todavía tibios.")
			objeto("zabuton_verde", 124, 140, "")
			objeto("zabuton_verde", 196, 140, "")
			objeto("zabuton_naranja", 160, 158, "")
			objeto("m_radio", 40, 160, "", [-8, -4, 16, 4])
			objeto("ficus", 296, 178, "", [-6, -4, 12, 4])
			lugares.append({"accion": "mirar", "pos": Vector2(108, 54), "radio": 24, "datos": ["ラーメン", "raamen", "Un cartel viejo de su antigua tienda de ramen. Se ve que la extraña."]})
		"casa_daisuke":
			mirar("canas", 40, 62, [-16, -4, 32, 4], "つりざお", "tsurizao", "Cañas de pescar (つりざお) ordenadas de la más vieja a la más nueva.")
			adorno("red_pesca", 100, 30)
			objeto("sofa", 160, 64, "", [-26, -4, 52, 4])
			mirar("pecera", 262, 64, [-20, -6, 40, 6], "きんぎょ", "kingyo", "Una pecera con peces de colores (きんぎょ).")
			adorno("alfombra_azul", 160, 104)
			objeto("mesa_baja", 160, 96, "", [-24, -4, 48, 4])
			objeto("zabuton_azul", 124, 96, "")
			objeto("zabuton_azul", 196, 96, "")
			mirar("caja_aparejos", 36, 112, [-10, -4, 20, 4], "つりどうぐ", "tsuridougu", "Anzuelos, hilo y carnadas. Todo muy ordenado.")
			objeto("nevera_portatil", 36, 136, "", [-10, -4, 20, 4])
			objeto("botas", 132, 178, "")
			objeto("maceta_flores", 298, 178, "", [-6, -4, 12, 4])
			lugares.append({"accion": "mirar", "pos": Vector2(35, 54), "radio": 24, "datos": ["ぎょたく", "gyotaku", "Una impresión de pez hecha con tinta (ぎょたく). ¡El pez más grande de Daisuke!"]})
		"casa_mori":
			objeto("bonsai", 36, 64, "", [-8, -3, 16, 3])
			mirar("escritorio_bajo", 104, 66, [-22, -4, 44, 4], "しょどう", "shodou", "Pinceles y tinta para caligrafía (しょどう).")
			objeto("zabuton_morado", 104, 84, "")
			adorno("kamidana", 160, 18)
			objeto("jarron", 160, 62, "", [-6, -3, 12, 3])
			mirar("katanakake", 288, 64, [-15, -4, 30, 4], "かたな", "katana", "Dos espadas antiguas de la familia. Solo de adorno.")
			mirar("tablero_go", 200, 134, [-16, -4, 32, 4], "いご", "igo", "Un tablero de go (いご) con una partida a medias. Mori siempre da buenos consejos mientras juega.", "consejos")
			objeto("zabuton_verde", 170, 134, "")
			objeto("zabuton_verde", 230, 134, "")
			objeto("andon", 296, 150, "", [-6, -3, 12, 3])
			lugares.append({"accion": "mirar", "pos": Vector2(104, 54), "radio": 24, "datos": ["まこと", "makoto", "Un pergamino con el kanji 誠: sinceridad. El lema de Mori."]})
		"casa_emi":
			mirar("piano", 40, 62, [-26, -6, 52, 6], "ピアノ", "piano", "Un piano viejo con partituras de canciones infantiles. 'Si practicas, mejorarás', dice una nota.", "tara")
			objeto("globo", 150, 64, "", [-6, -4, 12, 4])
			mirar("escritorio_profe", 196, 64, [-22, -6, 44, 6], "しゅくだい", "shukudai", "Cuadernos de los alumnos con la tarea (しゅくだい). Emi los corrige con lápiz rojo.")
			objeto("silla_simple", 196, 86, "")
			objeto("sofa", 262, 64, "", [-26, -4, 52, 4])
			adorno("alfombra_rosa", 120, 144)
			objeto("mesa_baja", 120, 136, "", [-24, -4, 48, 4])
			objeto("zabuton_rojo", 84, 136, "")
			objeto("zabuton_rojo", 156, 136, "")
			objeto("lampara_pie", 296, 120, "", [-4, -3, 8, 3])
			objeto("planta_grande", 300, 180, "", [-6, -4, 12, 4])
			lugares.append({"accion": "mirar", "pos": Vector2(110, 54), "radio": 24, "datos": ["しゃしん", "shashin", "Fotos (しゃしん) de sus antiguos alumnos. Todos sonríen."]})
			lugares.append({"accion": "mirar", "pos": Vector2(200, 54), "radio": 28, "datos": ["ほんだな", "hondana", "Libros de pedagogía, cuentos y diccionarios."]})
		"casa_yuki":
			mirar("maquina_coser", 40, 64, [-14, -4, 28, 4], "ミシン", "mishin", "Una máquina de coser (ミシン). Yuki arregla los kimonos de las vecinas.")
			objeto("florero", 130, 62, "", [-5, -3, 10, 3])
			mirar("vitrina_dango", 164, 64, [-26, -6, 52, 6], "だんご", "dango", "Dango de tres colores listos para mañana. ¡Huelen delicioso!")
			mirar("butsudan", 222, 64, [-14, -6, 28, 6], "おばあちゃん", "obaachan", "El altar de la abuela de Yuki, la que inventó la receta de dango. Hay fotos de toda la familia.", "kanji6")
			adorno("alfombra_verde", 100, 146)
			objeto("kotatsu_azul", 100, 142, "", [-22, -8, 44, 8])
			objeto("zabuton_rojo", 66, 144, "")
			objeto("zabuton_naranja", 134, 144, "")
			mirar("kimono_percha", 290, 124, [-14, -4, 28, 4], "きもの", "kimono", "Un kimono rosa con flores. Lo va a usar en el festival.")
			objeto("chabudai_te", 230, 154, "", [-18, -6, 36, 6])
			objeto("zabuton_morado", 230, 170, "")
		"aoba":
			mirar("buzones", 40, 66, [-18, -4, 36, 4], "ゆうびん", "yuubin", "Los buzones de cada departamento. Uno tiene una carta (ゆうびん).")
			objeto("maletas", 176, 66, "", [-12, -4, 24, 4])
			adorno("alfombra_verde", 140, 140)
			objeto("sofa", 140, 112, "", [-26, -4, 52, 4])
			objeto("mesa_baja", 140, 140, "", [-24, -4, 48, 4])
			objeto("puf_amarillo", 100, 142, "")
			objeto("puf_morado", 180, 142, "")
			objeto("lampara_pie", 24, 140, "", [-4, -3, 8, 3])
			mirar("zapatero", 60, 182, [-22, -4, 44, 4], "くつ", "kutsu", "Aquí se dejan los zapatos (くつ). En Japón no se entra con zapatos.")
			objeto("mesa_cafe", 262, 136, "", [-12, -4, 24, 4])
			objeto("silla_simple", 238, 136, "")
			objeto("ficus", 298, 178, "", [-6, -4, 12, 4])
			lugares.append({"accion": "mirar", "pos": Vector2(254, 54), "radio": 40, "datos": ["あおばそう", "aobasou", "Tres puertas con nombres: れい, りょう y しおり."]})


# ---------------- la escuela por dentro ----------------

func armar_pasillo():
	lugares.append({"accion": "cuarto", "escena": "salon_musica", "pos": Vector2(58, 60), "radio": 18})
	lugares.append({"accion": "cuarto", "escena": "salon_arte", "pos": Vector2(160, 60), "radio": 18})
	lugares.append({"accion": "cuarto", "escena": "enfermeria", "pos": Vector2(262, 60), "radio": 18})
	adorno("horario_clases", 22, 32)
	mirar("lavamanos", 110, 64, [-16, -4, 32, 4], "てあらい", "tearai", "Lavamanos (てあらい). Antes de comer, todos se lavan las manos.")
	mirar("vitrina_trofeos", 212, 62, [-17, -6, 34, 6], "トロフィー", "torofii", "Trofeos (トロフィー) del club de atletismo de hace 30 años.")
	mirar("getabako", 48, 184, [-30, -6, 60, 6], "げたばこ", "getabako", "Casilleros para los zapatos (げたばこ). En la escuela se usan zapatillas de interior.")
	objeto("banco", 226, 168, "", [-22, -4, 44, 4])
	objeto("ficus", 300, 182, "", [-6, -4, 12, 4])


func armar_musica():
	mirar("piano", 40, 64, [-26, -6, 52, 6], "ピアノ", "piano", "El piano de la escuela. Alguien dejó abierta la partitura de 'さくら さくら'.")
	mirar("xilofono", 120, 104, [-14, -4, 28, 4], "もっきん", "mokkin", "Un xilófono de madera (もっきん). Suena como gotas de lluvia.")
	mirar("taiko", 206, 104, [-11, -4, 22, 4], "たいこ", "taiko", "Un tambor japonés (たいこ). ¡Don, don!")
	mirar("guitarra", 296, 104, [-5, -3, 10, 3], "ギター", "gitaa", "Una guitarra (ギター) con una cuerda rota.")
	for x in [110, 160, 210]:
		objeto("atril", x, 140, "", [-6, -3, 12, 3])
		objeto("silla_simple", x, 164, "")
	lugares.append({"accion": "mirar", "pos": Vector2(170, 54), "radio": 40, "datos": ["おんがく", "ongaku", "Música (おんがく). En la pizarra hay notas de una canción para el festival."]})


func armar_arte():
	objeto("estante_frascos", 40, 62, "mirar", [-17, -6, 34, 6], {"datos": ["えのぐ", "enogu", "Frascos de pintura (えのぐ) de todos los colores."]})
	mirar("mesa_arte", 110, 112, [-23, -6, 46, 6], "ふで", "fude", "Pinceles (ふで) y papel. Alguien está pintando el monte Fuji.")
	mirar("mesa_arte", 220, 112, [-23, -6, 46, 6], "かみ", "kami", "Papel (かみ) de colores para hacer origami.")
	objeto("silla_simple", 110, 132, "")
	objeto("silla_simple", 220, 132, "")
	mirar("caballete", 60, 164, [-9, -3, 18, 3], "え", "e", "Un cuadro (え) del río del pueblo. ¡Está muy bien pintado!")
	objeto("caballete", 270, 164, "", [-9, -3, 18, 3])
	objeto("maceta_flores", 300, 182, "", [-6, -4, 12, 4])
	lugares.append({"accion": "mirar", "pos": Vector2(170, 54), "radio": 40, "datos": ["びじゅつ", "bijutsu", "Arte (びじゅつ). Los dibujos de los niños: el sol, una casa y montañas."]})


func armar_enfermeria():
	mirar("camilla", 64, 112, [-23, -6, 46, 6], "ベッド", "beddo", "Una cama (ベッド) para descansar si te sientes mal.")
	objeto("camilla", 64, 160, "", [-23, -6, 46, 6])
	mirar("fichero", 160, 64, [-11, -4, 22, 4], "くすり", "kusuri", "Un mueble con medicinas (くすり). Está cerrado con llave.")
	adorno("botiquin", 204, 30)
	mirar("escritorio_profe", 262, 70, [-22, -6, 44, 6], "ねつ", "netsu", "Un termómetro sobre el escritorio. ねつ = fiebre.")
	objeto("silla_simple", 262, 92, "")
	objeto("ficus", 300, 182, "", [-6, -4, 12, 4])
	lugares.append({"accion": "mirar", "pos": Vector2(160, 54), "radio": 26, "datos": ["ほけんしつ", "hokenshitsu", "La enfermería (ほけんしつ). Huele a alcohol y a jabón."]})


func usar_lugar_extra(l):
	match l.accion:
		"cocinar":
			await cocinar_con_hana()
		"alumnos":
			var f = FRASES_ALUMNOS[randi() % FRASES_ALUMNOS.size()]
			await decir([Juego.linea("こども", f[0], f[1], f[2])])
		"pupitre":
			if Juego.pendientes_srs().size() > 0:
				await narrar("Te sientas en un pupitre y repasas las palabras que te cuestan.")
				await repaso_del_dia()
			else:
				await narrar("Te sientas en el pupitre. No tienes nada pendiente: ¡vas muy bien!")
		"boletos":
			await comprar_boleto()
		"rezar_templo":
			if Juego.hecho_hoy("templo"):
				await narrar("El humo del incienso sube despacio. Ya rezaste hoy.")
				return
			Juego.marcar_hoy("templo")
			Juego.sonido("campana")
			await decir([
				Juego.linea("", "おせんこう", "osenkou", "Enciendes una varita de incienso (おせんこう) y juntas las manos."),
				Juego.linea("", "がんばります", "ganbarimasu", "Te prometes seguir estudiando. がんばる = esforzarse."),
			])
			if not Juego.datos.lecciones.has("templo"):
				var i = await elegir(["Aprender: En el templo", "Ahora no"], "¡Lección nueva aquí!")
				if i == 0:
					await aprender("templo")
		"mokugyo":
			await decir([Juego.linea("", "ポク、ポク…", "poku, poku...", "Golpeas suavemente el もくぎょ, un tambor de madera con forma de pez.")])
		"reponer":
			await reponer_estantes()
		"cuarto":
			Juego.sonido("puerta")
			ir_a(CUARTOS + l.escena + ".tscn", Vector2(160, 168))
		"kamado":
			if Juego.hecho_hoy("misoshiru"):
				await narrar("Las ollas hierven despacio. Huele a arroz recién hecho.")
				return
			Juego.marcar_hoy("misoshiru")
			Juego.dar("misoshiru", 1)
			await decir([Juego.linea("", "いただきます", "itadakimasu", "Te sirven una sopa de miso calentita. Se dice いただきます antes de comer."), Juego.narrar("Recibiste みそしる x1.")])
		"gato":
			Juego.sonido("gato")
			await decir([Juego.linea("", "ねこ", "neko", "Un gato (ねこ) duerme sobre el heno. Abre un ojo y te mira... y sigue durmiendo.")])
		"mirar":
			await decir([Juego.linea("", l.datos[0], l.datos[1], l.datos[2])])
			if l.has("leccion") and not Juego.datos.lecciones.has(l.leccion):
				var i = await elegir(["Aprender: " + CURSO.LECCIONES[l.leccion].titulo, "Ahora no"], "¡Lección nueva aquí!")
				if i == 0:
					await aprender(l.leccion)
		"prestamo":
			if Juego.hecho_hoy("prestamo"):
				await decir([Juego.linea("", "また あした", "mata ashita", "Ya te prestaron un libro hoy. Vuelve mañana.")])
				return
			Juego.marcar_hoy("prestamo")
			Juego.dar("libro", 1)
			await decir([Juego.linea("", "ほんを かります", "hon o karimasu", "Pides prestado un libro. かりる = pedir prestado."), Juego.narrar("Recibiste ほん (libro) x1.")])
		"irori":
			if Juego.hecho_hoy("irori"):
				await narrar("El fuego del いろり cruje despacio. Te calientas las manos.")
				return
			Juego.marcar_hoy("irori")
			Juego.dar("te", 1)
			await decir([Juego.linea("", "おちゃ どうぞ", "ocha douzo", "Junto al いろり (fogón) te sirven té. どうぞ = adelante, sírvete."), Juego.narrar("Recibiste おちゃ x1.")])
		"ordenar":
			if Juego.hecho_hoy("ordenar"):
				await narrar("Las vacas ya dieron su leche hoy. Descansan tranquilas.")
				return
			Juego.marcar_hoy("ordenar")
			Juego.dar("leche", 1)
			Juego.sonido("correcto")
			await decir([Juego.linea("", "ぎゅうにゅう", "gyuunyuu", "Ordeñas a la vaca con cuidado. ¡Leche fresca!"), Juego.narrar("Recibiste ぎゅうにゅう x1.")])
		"dormir":
			dormir()
		"telefono":
			if not Juego.datos.lecciones.has("telefono"):
				await decir([Juego.linea(HIGE, "", "", "Un くろでんわ: teléfono negro de disco. Antes de usarlo, aprende a hablar por teléfono.", "normal", "hige")])
				var aprendio = await aprender("telefono")
				if not aprendio:
					return
			await usar_ventana("res://scripts/telefono.gd", ["casa", null])
		"armario":
			armario()
		"escritorio":
			await usar_ventana("res://scripts/escritorio.gd", [])
		"reparar":
			reparar()
		"balcon":
			await narrar("Desde el balcón se ve todo el pueblo: el río, los arrozales y las montañas.")
		"gondola_comida":
			abrir_tienda("Konbini: comida y regalos", COMIDA)
		"gondola_materiales":
			abrir_tienda("Konbini: materiales", MATERIALES)
		"mostrador":
			mostrador_konbini()
		"lectura":
			leer_cuento()
		"ventanilla":
			ventanilla()
		"ropa":
			abrir_tienda("ふくや: tienda de ropa", [], solo_del_pueblo())
		"espejo":
			armario()


func dormir():
	var i = await elegir(["Dormir hasta mañana", "Todavía no"], "¿Dormir?")
	if i != 0:
		return
	Juego.reloj_activo = false
	Juego.sonido("dormir")
	var capa = CanvasLayer.new()
	capa.layer = 50
	add_child(capa)
	var negro = ColorRect.new()
	negro.color = Color(0, 0, 0, 0)
	negro.size = Vector2(640, 360)
	capa.add_child(negro)
	var tween = create_tween()
	tween.tween_property(negro, "color:a", 1.0, 1.2)
	await tween.finished
	Juego.nuevo_dia()
	guardar_partida()
	var texto = Juego.crear_etiqueta("Día " + str(int(Juego.datos.dia)) + "\n" + Juego.nombre_estacion(), 28)
	texto.size = Vector2(640, 360)
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	capa.add_child(texto)
	await get_tree().create_timer(1.6).timeout
	Juego.reloj_activo = true
	Juego.cambiar_escena(scene_file_path)


func armario():
	if not Juego.datos.has("ropa_original"):
		Juego.datos["ropa_original"] = {"estilo_ropa": Juego.datos.estilo_ropa, "ropa": Juego.datos.ropa, "accesorio": Juego.datos.accesorio}
	var opciones = ["Mi ropa de siempre"]
	var cuales = [-1]
	for i in Juego.datos.conjuntos:
		opciones.append(VECINOS.CONJUNTOS[int(i)].jp)
		cuales.append(int(i))
	opciones.append("Cerrar")
	if opciones.size() == 2:
		await narrar("Tu ropa. Puedes comprar más en ふくや (la tienda de ropa) o en Tokio.")
		return
	var elegido = await elegir(opciones, "¿Qué te pones?")
	if elegido >= cuales.size():
		return
	var c = Juego.datos.ropa_original
	if cuales[elegido] >= 0:
		c = VECINOS.CONJUNTOS[cuales[elegido]]
	Juego.datos.estilo_ropa = int(c.estilo_ropa)
	Juego.datos.ropa = int(c.ropa)
	if int(c.accesorio) >= 0:
		Juego.datos.accesorio = int(c.accesorio)
	jugador.actualizar_ropa()
	Juego.sonido("correcto")


func reparar():
	var fase = int(Juego.datos.casa)
	if fase >= REPARACIONES.size():
		return
	var r = REPARACIONES[fase]
	var falta = []
	var texto = r.texto + ". Necesitas: "
	for m in r.materiales:
		texto += OBJETOS.OBJETOS[m].jp + " x" + str(r.materiales[m]) + " (tienes " + str(Juego.cantidad(m)) + "), "
		if Juego.cantidad(m) < int(r.materiales[m]):
			falta.append(m)
	texto += "y " + str(r.precio) + " 円."
	await narrar(texto)
	if falta.size() > 0 or int(Juego.datos.monedas) < int(r.precio):
		await narrar("Todavía te falta algo. Los materiales se venden en el konbini.")
		return
	var i = await elegir(["¡Arreglar ahora!", "Después"], r.texto)
	if i != 0:
		return
	for m in r.materiales:
		Juego.quitar(m, int(r.materiales[m]))
	Juego.pagar(int(r.precio))
	for k in 3:
		Juego.sonido("martillo")
		await get_tree().create_timer(0.5).timeout
	Juego.datos.casa = fase + 1
	Juego.sonido("logro")
	if fase == 0:
		await decir([Juego.linea(HIGE, "", "", "¡Ya parece una casa de verdad! Aprende los nombres de sus partes.", "feliz", "hige")])
		await aprender("casa")
	elif fase == 3:
		await decir([Juego.linea(HIGE, "", "", "¡Tu casa está terminada! Sal a verla desde afuera.", "feliz", "hige")])
	guardar_partida()
	Juego.cambiar_escena(scene_file_path)


# ---------------- konbini ----------------

func armar_konbini():
	lugares.append({"accion": "cuarto", "escena": "konbini_almacen", "pos": Vector2(298, 62), "radio": 18})
	objeto("gondola", 84, 112, "gondola_comida", [-30, -10, 60, 10])
	objeto("gondola", 84, 160, "gondola_materiales", [-30, -10, 60, 10])
	objeto("mostrador", 244, 72, "mostrador", [-46, -12, 92, 12])
	mirar("revistero", 290, 150, [-9, -3, 18, 3], "ざっし", "zasshi", "Revistas (ざっし) y mangas de esta semana.")
	objeto("planta_grande", 300, 182, "", [-6, -4, 12, 4])


func mostrador_konbini():
	var opciones = ["Catálogo de muebles", "Trabajar en la caja", "Adiós"]
	var i = await elegir(opciones, "Konbini")
	if i == 0:
		await abrir_tienda("Catálogo de muebles (llegan a tu casa)", MUEBLES)
	elif i == 1:
		if not Juego.datos.lecciones.has("konbini"):
			await narrar("Primero tienes que aprender los números y las compras (capítulo 3).")
			return
		if Juego.hecho_hoy("caja"):
			await narrar("Ya trabajaste hoy. Vuelve mañana.")
			return
		var ganado = await usar_ventana("res://scripts/cobrar.gd", [])
		if ganado >= 0:
			Juego.marcar_hoy("caja")
		if ganado > 0:
			Juego.ganar(ganado)
			avisar("Ganaste " + str(ganado) + " 円 trabajando en la caja")


# ---------------- biblioteca ----------------

func armar_biblioteca():
	lugares.append({"accion": "cuarto", "escena": "sala_infantil", "pos": Vector2(287, 60), "radio": 16})
	objeto("mostrador_biblio", 210, 74, "prestamo", [-40, -10, 80, 10])
	objeto("estante_libros", 56, 100, "mirar", [-32, -6, 64, 6], {"datos": ["ほんだな", "hondana", "Una estantería (ほんだな) llena de libros (ほん)."]})
	objeto("estante_libros", 56, 146, "mirar", [-32, -6, 64, 6], {"datos": ["ほん", "hon", "Libros de cuentos, de cocina, de historia del pueblo..."]})
	objeto("mesa_lectura", 236, 136, "lectura", [-33, -8, 66, 8])
	objeto("silla", 216, 154, "")
	objeto("silla", 256, 154, "")
	objeto("globo", 120, 76, "mirar", [-6, -4, 12, 4], {"datos": ["ちきゅうぎ", "chikyuugi", "Un globo terráqueo. Japón (にほん) es tan pequeño aquí..."]})
	objeto("fichero", 116, 158, "mirar", [-11, -4, 22, 4], {"datos": ["カード", "kaado", "Fichas con los nombres de todos los libros. Están escritas a mano."]})
	objeto("escalera_libros", 20, 62, "")
	objeto("planta_grande", 300, 180, "", [-6, -4, 12, 4])
	objeto("planta_grande", 24, 180, "", [-6, -4, 12, 4])


func armar_casa_ishida():
	objeto("irori", 160, 128, "irori", [-24, -20, 48, 20])
	var vapor = CPUParticles2D.new()
	vapor.position = Vector2(172, 98)
	vapor.amount = 8
	vapor.lifetime = 2.5
	vapor.gravity = Vector2(0, -6)
	vapor.initial_velocity_min = 2.0
	vapor.initial_velocity_max = 5.0
	vapor.direction = Vector2(0.4, -1)
	vapor.spread = 20.0
	vapor.scale_amount_min = 1.5
	vapor.scale_amount_max = 3.0
	vapor.color = Color(1, 1, 1, 0.35)
	vapor.z_index = 3
	add_child(vapor)
	objeto("tansu", 40, 64, "mirar", [-19, -6, 38, 6], {"datos": ["たんす", "tansu", "Una cómoda antigua de madera. Era de la bisabuela de Minori."]})
	objeto("zabuton_azul", 120, 126, "")
	objeto("zabuton_azul", 200, 126, "")
	objeto("zabuton_rojo", 160, 146, "")
	objeto("alacena", 92, 64, "mirar", [-18, -6, 36, 6], {"datos": ["さら", "sara", "Platos (さら) y tazones de cerámica de la familia."]})
	objeto("m_radio", 30, 150, "mirar", [-8, -4, 16, 4], {"datos": ["ラジオ", "rajio", "Una radio vieja. Suena música enka muy bajito."]})
	objeto("cesta", 230, 66, "mirar", [-8, -4, 16, 4], {"datos": ["やさい", "yasai", "Una cesta con verduras (やさい) recién cosechadas."]})
	objeto("botas", 136, 176, "")
	objeto("zapatero", 220, 182, "", [-22, -4, 44, 4])
	lugares.append({"accion": "cuarto", "escena": "ishida_cocina", "pos": Vector2(285, 60), "radio": 16})
	objeto("andon", 292, 140, "mirar", [-6, -3, 12, 3], {"datos": ["あんどん", "andon", "Un farol de papel. Da una luz suave y cálida."]})
	lugares.append({"accion": "mirar", "pos": Vector2(161, 56), "radio": 20, "datos": ["わ", "wa", "Un pergamino con el kanji 和: armonía, paz. También significa 'japonés'."]})


func armar_establo():
	for x in [60, 124, 252]:
		agregar_animal("res://assets/sprites/objetos/vaca.png", x, 96)
		objeto("cuadra", x, 104, "ordenar", [-28, -8, 56, 8])
	var gato = agregar_animal("res://assets/sprites/interiores/gato.png", 210, 72)
	gato.z_index = 1
	lugares.append({"accion": "gato", "pos": Vector2(210, 96), "radio": 22})
	for pos in [[90, 150], [150, 170], [230, 160]]:
		var gallina = agregar_animal("res://assets/sprites/objetos/gallina.png", pos[0], pos[1])
		gallinas.append({"sprite": gallina, "meta": Vector2(pos[0], pos[1]), "espera": randf() * 3.0})
	luz_de_ventana(40, 70)
	luz_de_ventana(248, 278)
	objeto("heno_grande", 210, 90, "mirar", [-16, -6, 32, 6], {"datos": ["ほしくさ", "hoshikusa", "Heno seco (ほしくさ). Huele a verano."]})
	objeto("heno_grande", 40, 170, "", [-16, -6, 32, 6])
	objeto("cantaros", 290, 160, "mirar", [-10, -4, 20, 4], {"datos": ["ミルク", "miruku", "Cántaros para la leche. ぎゅうにゅう también es leche."]})
	objeto("farol_establo", 190, 150, "", [-3, -3, 6, 3])
	agregar_luz(190, 136, 50)


func leer_cuento():
	var opciones = []
	for c in VECINOS.CUENTOS:
		opciones.append(c.titulo + " (" + c.es + ")")
	opciones.append("Ahora no")
	var i = await elegir(opciones, "¿Qué cuento lees?")
	if i >= VECINOS.CUENTOS.size():
		return
	var aciertos = await usar_ventana("res://scripts/lectura.gd", [VECINOS.CUENTOS[i]])
	if aciertos > 0 and not Juego.hecho_hoy("cuento"):
		Juego.marcar_hoy("cuento")
		Juego.ganar(aciertos * 30)
		if Juego.datos.lecciones.has("lectura") == false and int(Juego.datos.paso) >= 17:
			await aprender("lectura")


# ---------------- municipio ----------------

func armar_municipio():
	objeto("ventanilla", 150, 78, "ventanilla", [-64, -12, 128, 12])
	objeto("sillas_espera", 70, 130, "", [-31, -4, 62, 4])
	objeto("sillas_espera", 70, 166, "", [-31, -4, 62, 4])
	objeto("sillas_espera", 250, 130, "", [-31, -4, 62, 4])
	objeto("sillas_espera", 250, 166, "", [-31, -4, 62, 4])
	objeto("maquina_numeros", 224, 80, "mirar", [-6, -3, 12, 3], {"datos": ["ばんごう", "bangou", "Una máquina de turnos. Te sale el número (ばんごう) 7."]})
	objeto("revistero", 30, 80, "mirar", [-9, -3, 18, 3], {"datos": ["パンフレット", "panfuretto", "Folletos del pueblo: el festival de verano, la ruta del templo y la granja."]})
	objeto("bebedero", 300, 90, "mirar", [-5, -3, 10, 3], {"datos": ["みず", "mizu", "Agua (みず) fresquita para los que esperan."]})
	objeto("paraguero", 132, 182, "")
	objeto("planta_grande", 20, 180, "", [-6, -4, 12, 4])
	objeto("planta_grande", 300, 180, "", [-6, -4, 12, 4])
	lugares.append({"accion": "mirar", "pos": Vector2(212, 54), "radio": 22, "datos": ["ちず", "chizu", "Un mapa (ちず) del pueblo: el río, la granja, la colina y el templo."]})
	lugares.append({"accion": "mirar", "pos": Vector2(140, 54), "radio": 22, "datos": ["おしらせ", "oshirase", "Avisos: 'Limpieza del río el domingo' y 'Se busca ayuda en la granja'."]})
	lugares.append({"accion": "cuarto", "escena": "oficina", "pos": Vector2(288, 60), "radio": 16})


func armar_oficina():
	objeto("escritorio_alcalde", 160, 92, "mirar", [-40, -10, 80, 10], {"datos": ["はんこ", "hanko", "Sobre el escritorio hay un sello (はんこ). En Japón se usa en vez de firma."]})
	objeto("sillon", 120, 150, "", [-12, -4, 24, 4])
	objeto("sillon", 200, 150, "", [-12, -4, 24, 4])
	objeto("globo", 40, 150, "", [-6, -4, 12, 4])
	objeto("m_estante", 290, 80, "", [-14, -6, 28, 6])
	objeto("m_planta", 280, 130, "", [-6, -4, 12, 4])
	lugares.append({"accion": "mirar", "pos": Vector2(125, 54), "radio": 22, "datos": ["むかし", "mukashi", "Una foto del pueblo hace 80 años (むかし = antes). Las casas siguen iguales."]})
	lugares.append({"accion": "mirar", "pos": Vector2(42, 54), "radio": 24, "datos": ["しょるい", "shorui", "Carpetas con papeles (しょるい) del pueblo, ordenadas por colores."]})


func armar_cocina_ishida():
	objeto("kamado", 60, 96, "kamado", [-30, -10, 60, 10])
	objeto("fregadero", 140, 84, "mirar", [-20, -6, 40, 6], {"datos": ["だいどころ", "daidokoro", "La cocina (だいどころ). El agua viene del pozo."]})
	objeto("mesa_cocina", 110, 150, "mirar", [-24, -6, 48, 6], {"datos": ["やさい", "yasai", "Verduras listas para cortar: にんじん y キャベツ."]})
	objeto("barriles_tsukemono", 30, 160, "mirar", [-15, -4, 30, 4], {"datos": ["つけもの", "tsukemono", "Barriles de encurtidos (つけもの). ¡Huele fuerte!"]})
	objeto("alacena", 250, 64, "", [-18, -6, 36, 6])
	objeto("chabudai_te", 258, 108, "", [-18, -6, 36, 6])
	objeto("zabuton_verde", 226, 108, "")
	objeto("zabuton_verde", 290, 108, "")
	crear_pared(200, 128, 120, 4)


func armar_sala_infantil():
	objeto("estante_cuentos", 60, 80, "lectura", [-28, -4, 56, 4])
	objeto("estante_cuentos", 200, 80, "lectura", [-28, -4, 56, 4])
	objeto("mesa_ninos", 150, 124, "", [-17, -4, 34, 4])
	objeto("cojin_rojo", 120, 126, "")
	objeto("cojin_azul", 180, 126, "")
	objeto("cojin_verde", 150, 142, "")
	objeto("cojin_rojo", 60, 104, "")
	objeto("estante_juguetes", 270, 72, "", [-20, -4, 40, 4])
	objeto("puf_amarillo", 240, 150, "")
	objeto("casita", 280, 156, "mirar", [-13, -4, 26, 4], {"datos": ["いえ", "ie", "Una casita de juguete (いえ = casa). Tiene ventanitas y una puerta roja."]})
	lugares.append({"accion": "mirar", "pos": Vector2(67, 54), "radio": 30, "datos": ["あいうえお", "a i u e o", "Las cinco vocales. Los niños las cantan todas las mañanas."]})


func ventanilla():
	var i = await elegir(["Leer los avisos", "Trabajo de oficina", "Adiós"], "やくば (Municipio)")
	if i == 0:
		var avisos = [["まちの そうじ: どようび", "machi no souji: doyoubi", "Limpieza del pueblo: el sábado"],
			["なつまつり: はちがつ", "natsu matsuri: hachigatsu", "Festival de verano: en agosto"],
			["あたらしい ひと、ようこそ！", "atarashii hito, youkoso!", "¡Bienvenida la gente nueva!"]]
		var lineas = []
		for a in avisos:
			lineas.append(Juego.linea("Aviso", a[0], a[1], a[2]))
		await decir(lineas)
	elif i == 1:
		if not Juego.datos.lecciones.has("formal"):
			await narrar("Para trabajar aquí necesitas saber japonés formal (capítulo 7).")
			return
		if Juego.hecho_hoy("oficina"):
			await narrar("Ya ayudaste hoy en la oficina. ¡Gracias!")
			return
		Juego.marcar_hoy("oficina")
		var lista = ["formal"]
		for extra in ["masu", "keigo2"]:
			if Juego.datos.lecciones.has(extra):
				lista.append(extra)
		var r = await jugar_minijuego(items_de(lista), 8, "Trabajo de oficina")
		Juego.ganar(r.aciertos * 25)
		avisar("Ganaste " + str(r.aciertos * 25) + " 円 en la oficina")


# ---------------- tienda de ropa ----------------

func armar_tienda():
	objeto("mostrador_ropa", 256, 96, "ropa", [-46, -12, 92, 12])
	objeto("espejo", 28, 74, "espejo", [-10, -6, 20, 6])
	objeto("maniqui", 62, 70, "", [-6, -4, 12, 4])
	objeto("maniqui2", 216, 70, "", [-6, -4, 12, 4])
	objeto("planta_grande", 160, 66, "", [-6, -4, 12, 4])
	objeto("planta_grande", 20, 120, "", [-6, -4, 12, 4])
	objeto("perchero", 76, 112, "", [-28, -4, 56, 4])
	objeto("perchero2", 236, 182, "", [-28, -4, 56, 4])
	objeto("puf_morado", 156, 138, "")
	objeto("probador", 290, 160, "armario", [-20, -6, 40, 6])
	objeto("mesa_ropa", 48, 170, "", [-22, -6, 44, 6])


func solo_del_pueblo():
	var lista = []
	for i in VECINOS.CONJUNTOS.size():
		var c = VECINOS.CONJUNTOS[i].duplicate()
		c["indice"] = i
		if not c.get("tokio", false):
			lista.append(c)
	return lista
