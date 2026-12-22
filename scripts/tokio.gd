extends "res://scripts/mapa.gd"

const TRANSEUNTES = [
	{"pos": [100, 214], "estilo": {"piel": "#f0d0b0", "pelo": "#8a5a3a", "peinado": 5, "estilo_ropa": 3, "ropa": "#d94a8a", "pantalon": "#2a2a32", "accesorio": 0},
	 "linea": ["すみません、いそいでます！", "sumimasen, isoidemasu!", "¡Perdón, tengo prisa!"]},
	{"pos": [560, 214], "estilo": {"piel": "#e8b990", "pelo": "#2a2420", "peinado": 0, "estilo_ropa": 5, "ropa": "#3a3a4a", "pantalon": "#2a2a32", "accesorio": 0},
	 "linea": ["えきは あちらです。", "eki wa achira desu.", "La estación está por allá."]},
	{"pos": [300, 340], "estilo": {"piel": "#f5d6bc", "pelo": "#e0c060", "peinado": 3, "estilo_ropa": 1, "ropa": "#3a8a6a", "pantalon": "#3d4a6b", "accesorio": 6},
	 "linea": ["この おんがく、さいこう！", "kono ongaku, saikou!", "¡Esta música es lo máximo!"]},
	{"pos": [150, 400], "estilo": {"piel": "#c68a5e", "pelo": "#1e1a24", "peinado": 6, "estilo_ropa": 3, "ropa": "#2a2630", "pantalon": "#1e1e26", "accesorio": 2},
	 "linea": ["ファッションの まち、はらじゅく へ ようこそ！", "fasshon no machi, Harajuku e youkoso!", "¡Bienvenido a Harajuku, la ciudad de la moda!"]},
	{"pos": [420, 450], "estilo": {"piel": "#f6dcc8", "pelo": "#3a2a2a", "peinado": 1, "estilo_ropa": 4, "ropa": "#2a3a6a", "pantalon": "#2a2a32", "accesorio": 0},
	 "linea": ["しゅくだい、まだ おわらない…", "shukudai, mada owaranai...", "La tarea todavía no se termina..."]},
	{"pos": [680, 360], "estilo": {"piel": "#ecc4a0", "pelo": "#5a5a5a", "peinado": 4, "estilo_ropa": 0, "ropa": "#a8743a", "pantalon": "#4a3a2a", "accesorio": 0},
	 "linea": ["バスは じゅっぷん ごに きます。", "basu wa juppun go ni kimasu.", "El autobús llega en diez minutos."]},
	{"pos": [250, 214], "estilo": {"piel": "#f2d0b0", "pelo": "#c83a5a", "peinado": 7, "estilo_ropa": 1, "ropa": "#f8f0f4", "pantalon": "#e85a8a", "accesorio": 0},
	 "linea": ["この クレープ、とても おいしい！", "kono kureepu, totemo oishii!", "¡Esta crepa está riquísima!"]},
]

const LETREROS = [
	[176, 236, "しんごう", "shingou", "Semáforo. あお = puedes cruzar, あか = espera."],
	[173, 280, "おうだんほどう", "oudan hodou", "Paso de peatones. Mira a los dos lados antes de cruzar."],
	[323, 196, "じどうはんばいき", "jidou hanbaiki", "Máquina expendedora. En Japón hay una en cada esquina."],
	[368, 186, "ラーメンや", "raamen-ya", "Una tienda de ramen. Se pide con un boleto de la máquina de la entrada."],
	[268, 186, "ゲームセンター", "geemu sentaa", "Centro de videojuegos. ¡Hay máquinas de peluches!"],
	[690, 240, "バスてい", "basutei", "Parada de autobús (バス = autobús)."],
	[360, 440, "ふんすい", "funsui", "Una fuente (ふんすい). La gente queda de verse aquí."],
]


func _ready():
	nombre_mapa = "tokio"
	ancho = 720
	alto = 480
	var suelo = get_node_or_null("Suelo")
	if suelo == null:
		suelo = Sprite2D.new()
		suelo.name = "Suelo"
		suelo.texture = load("res://assets/sprites/mapas/tokio.png")
		suelo.centered = false
		suelo.z_index = -2
		add_child(suelo)
	crear_bordes()
	for x in [24, 236, 404, 548]:
		agregar_luz(x, 210)
	for x in [84, 420, 640]:
		agregar_luz(x, 330)
	for t in TRANSEUNTES:
		var nodo = Node2D.new()
		nodo.position = Vector2(t.pos[0], t.pos[1])
		add_child(nodo)
		agregar_sombra(nodo)
		var capas = Juego.agregar_capas_npc(nodo, t.estilo)
		for capa in capas:
			capa.frame = [0, 10, 15][randi() % 3]
		lugares.append({"accion": "transeunte", "pos": nodo.position, "radio": 20, "linea": t.linea})

	preparar("res://assets/audio/musica/tokio.wav")
	lugares.append_array([
		{"accion": "estacion", "pos": Vector2(620, 188), "radio": 20},
		{"accion": "moda", "pos": Vector2(54, 188), "radio": 18},
		{"accion": "cafe", "pos": Vector2(160, 188), "radio": 18},
	])
	for l in LETREROS:
		lugares.append({"accion": "letrero", "pos": Vector2(l[0], l[1]), "radio": 18, "datos": {"jp": l[2], "romaji": l[3], "es": l[4]}})
	if not Juego.datos.lecciones.has("tokio"):
		await get_tree().create_timer(0.8).timeout
		await decir([Juego.narrar("¡Tokio! Edificios altísimos, música en cada esquina y gente por todas partes.")])
		await aprender("tokio")


func usar_lugar_extra(lugar):
	match lugar.accion:
		"transeunte":
			var l = lugar.linea
			decir([Juego.linea("Persona", l[0], l[1], l[2])])
		"estacion":
			var i = await elegir(["Volver a Kotobamura", "Quedarme un rato más"], "とうきょう えき")
			if i == 0:
				Juego.sonido("tren")
				ir_a("res://escenas/mapas/pueblo.tscn", Vector2(476, 146))
		"moda":
			var lista = []
			for k in VECINOS.CONJUNTOS.size():
				if VECINOS.CONJUNTOS[k].get("tokio", false):
					var c = VECINOS.CONJUNTOS[k].duplicate()
					c["indice"] = k
					lista.append(c)
			abrir_tienda("ファッション: ropa de Tokio", [], lista)
		"cafe":
			if Juego.hecho_hoy("cafe"):
				await narrar("Ya tomaste un café hoy. ¡Qué ambiente tan animado (にぎやか)!")
				return
			await decir([Juego.linea("Mesero", "いらっしゃいませ！ ごちゅうもんは？", "irasshaimase! gochuumon wa?", "¡Bienvenido! ¿Qué va a ordenar?")])
			var r = await jugar_minijuego(items_de(["tokio", "konbini"]), 6, "Pedir en el café")
			if r.abandonado:
				return
			Juego.marcar_hoy("cafe")
			if r.aciertos >= 4:
				Juego.ganar(0)
				Juego.sumar_amistad("rei", 2)
				await narrar("Pediste todo en japonés sin problema. Le compras a Rei un pastelito para llevar.")
			else:
				await narrar("El mesero te trajo otra cosa... ¡pero estaba rica!")
