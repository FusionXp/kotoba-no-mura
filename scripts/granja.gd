extends "res://scripts/mapa.gd"

var animales_granja = []
var tiempo_animales = 0.0


func _ready():
	nombre_mapa = "granja"
	ancho = 640
	alto = 448
	var suelo = get_node_or_null("Suelo")
	if suelo == null:
		suelo = Sprite2D.new()
		suelo.name = "Suelo"
		suelo.texture = load("res://assets/sprites/mapas/granja.png")
		suelo.centered = false
		suelo.z_index = -2
		add_child(suelo)
	suelo.modulate = color_de_estacion("suelo")
	crear_bordes()
	# agua: estanque y arrozales no se pueden pisar
	crear_pared(442, 326, 70, 38)
	crear_pared(312, 260, 100, 48)
	crear_pared(424, 260, 100, 48)
	crear_pared(312, 316, 100, 48)

	poner_sprite("res://assets/sprites/objetos/establo.png", 180, 196, 6, [-46, -40, 92, 40])
	poner_sprite("res://assets/sprites/objetos/casa_hana.png", 410, 186, 6, [-60, -46, 120, 46])
	poner_sprite("res://assets/sprites/objetos/pozo.png", 312, 204, 3, [-11, -8, 22, 8])
	poner_sprite("res://assets/sprites/objetos/espantapajaros.png", 380, 300, 1)
	poner_sprite("res://assets/sprites/objetos/heno.png", 532, 234, 2, [-10, -6, 20, 6])
	poner_sprite("res://assets/sprites/objetos/heno.png", 100, 214, 2, [-10, -6, 20, 6])
	for pos in [[104, 104], [540, 360], [280, 374], [550, 94]]:
		var arbol = poner_sprite("res://assets/sprites/objetos/arbol.png", pos[0], pos[1], 4, [-4, -5, 8, 5])
		arbol.modulate = color_de_estacion("arbol")
	poner_decoracion()
	for pos in [[520, 134], [500, 184]]:
		agregar_animal("vaca", pos)
	for pos in [[294, 124], [320, 148], [286, 164]]:
		agregar_animal("gallina", pos)
	agregar_luz(410, 184, 60)

	preparar("res://assets/audio/musica/granja.wav")
	lugares.append_array([
		{"accion": "salida", "escena": "res://escenas/mapas/pueblo.tscn", "destino": Vector2(772, 288), "pos": Vector2(8, 228), "radio": 18},
		{"accion": "vacas", "pos": Vector2(510, 164), "radio": 34},
		{"accion": "gallinas", "pos": Vector2(304, 146), "radio": 26},
		{"accion": "interior", "lugar": "casa_ishida", "pos": Vector2(410, 196), "radio": 16},
		{"accion": "interior", "lugar": "establo", "pos": Vector2(180, 206), "radio": 18},
		{"accion": "huerta", "pos": Vector2(174, 308), "radio": 50},
		{"accion": "arrozal", "pos": Vector2(362, 312), "radio": 58},
		{"accion": "arrozal", "pos": Vector2(474, 286), "radio": 40},
		{"accion": "estanque", "pos": Vector2(477, 344), "radio": 46},
	])
	poner_sprite("res://assets/sprites/objetos/letrero.png", 110, 246, 1)
	lugares.append({"accion": "letrero", "pos": Vector2(110, 246), "radio": 16, "datos": {"jp": "のうじょう", "romaji": "noujou", "es": "Granja. La granja de la familia Ishida."}})


func agregar_animal(tipo, pos):
	var sprite = Sprite2D.new()
	sprite.texture = load("res://assets/sprites/objetos/" + tipo + ".png")
	sprite.hframes = 2
	sprite.offset = Vector2(0, -sprite.texture.get_height() / 2.0 + 2)
	sprite.position = Vector2(pos[0], pos[1])
	sprite.frame = randi() % 2
	add_child(sprite)
	var ancho_pared = sprite.texture.get_width() / 2 - 10
	crear_pared(pos[0] - ancho_pared / 2, pos[1] - 4, ancho_pared, 4)
	animales_granja.append(sprite)


func animar(delta):
	tiempo_animales += delta
	if tiempo_animales > 0.6:
		tiempo_animales = 0.0
		var a = animales_granja[randi() % animales_granja.size()]
		a.frame = 1 - a.frame


func usar_lugar_extra(lugar):
	match lugar.accion:
		"vacas":
			if Juego.hecho_hoy("vacas"):
				await narrar("Las vacas ya comieron hoy. Moo-chan te mira contenta.")
				return
			Juego.marcar_hoy("vacas")
			Juego.sumar_amistad("minori", 1)
			Juego.sonido("muu")
			await decir([Juego.linea("", "うし", "ushi", "Les das heno a las vacas (うし). ¡Moo!")])
		"gallinas":
			if Juego.hecho_hoy("gallinas"):
				await narrar("Las gallinas ya comieron hoy. Picotean tranquilas.")
				return
			Juego.marcar_hoy("gallinas")
			Juego.dar("tamago", 2)
			Juego.sonido("gallina")
			await decir([Juego.linea("", "にわとり", "niwatori", "Les das maíz a las gallinas (にわとり)."), Juego.narrar("Recibiste たまご (huevos) x2.")])
		"estanque":
			await decir([Juego.linea("", "いけ", "ike", "Un estanque (いけ) con nenúfares. Una rana salta al agua: ¡ぴょん!")])
		"interior":
			ir_a("res://escenas/interiores/" + lugar.lugar + ".tscn", Vector2(160, 168))
		"huerta":
			if Juego.estacion() == 3:
				await narrar("La huerta descansa en invierno. ふゆ = invierno.")
				return
			if Juego.hecho_hoy("huerta"):
				await narrar("Ya cosechaste hoy. Vuelve mañana.")
				return
			Juego.marcar_hoy("huerta")
			var opciones = [["daikon", "ninjin"], ["ninjin", "kabocha"], ["kabocha", "daikon"], []][Juego.estacion()]
			var id = opciones[randi() % opciones.size()]
			Juego.dar(id, 2)
			await decir([Juego.linea("", Juego.OBJETOS.OBJETOS[id].jp, Juego.OBJETOS.OBJETOS[id].romaji, "Ayudas en la huerta (はたけ) y te regalan " + Juego.OBJETOS.OBJETOS[id].es + " x2.")])
		"arrozal":
			if Juego.estacion() == 2 and not Juego.hecho_hoy("arroz"):
				Juego.marcar_hoy("arroz")
				Juego.dar("kome", 3)
				await decir([Juego.linea("", "しゅうかく！", "shuukaku!", "¡Cosecha de arroz! Recibiste こめ x3.")])
			else:
				await decir([Juego.linea("", "たんぼ", "tanbo", "Un arrozal. En otoño (あき) se cosecha el arroz.")])


func poner_decoracion():
	poner_sprite("res://assets/sprites/objetos/valla.png", 494, 110, 1, [-24, -4, 48, 4])
	poner_sprite("res://assets/sprites/objetos/valla.png", 542, 110, 1, [-24, -4, 48, 4])
	poner_sprite("res://assets/sprites/objetos/valla.png", 542, 218, 1, [-24, -4, 48, 4])
	poner_sprite("res://assets/sprites/objetos/flores.png", 140, 174, 1)
	poner_sprite("res://assets/sprites/objetos/flores.png", 250, 124, 1)
	poner_sprite("res://assets/sprites/objetos/flores.png", 360, 104, 1)
	poner_sprite("res://assets/sprites/objetos/flores.png", 100, 364, 1)
	poner_sprite("res://assets/sprites/objetos/flores.png", 260, 304, 1)
	poner_sprite("res://assets/sprites/objetos/flores.png", 540, 264, 1)
	poner_sprite("res://assets/sprites/objetos/flores.png", 276, 338, 1)
	poner_sprite("res://assets/sprites/objetos/barril.png", 230, 204, 2, [-6, -4, 12, 4])
	poner_sprite("res://assets/sprites/objetos/sacos.png", 124, 204, 2, [-10, -4, 20, 4])
	poner_sprite("res://assets/sprites/objetos/cajas.png", 240, 214, 2, [-9, -4, 18, 4])
	poner_sprite("res://assets/sprites/objetos/bambu.png", 430, 364, 2)
	poner_sprite("res://assets/sprites/objetos/banca.png", 350, 204, 2, [-14, -4, 28, 4])
	poner_sprite("res://assets/sprites/objetos/buzon.png", 476, 224, 2, [-3, -3, 6, 3])
