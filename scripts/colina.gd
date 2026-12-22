extends "res://scripts/mapa.gd"

var molino
var tiempo_molino = 0.0

# quien vive en cada casa
const CASAS = {
	"tanaka": {"nombre": "たなか", "quienes": ["tanaka"]},
	"daisuke": {"nombre": "やまもと", "quienes": ["daisuke"]},
	"aoba": {"nombre": "あおば荘", "quienes": ["rei", "ryou", "shiori"]},
	"mori": {"nombre": "もり", "quienes": ["mori"]},
	"emi": {"nombre": "さとう", "quienes": ["emi"]},
	"yuki": {"nombre": "すずき", "quienes": ["yuki"]},
}


func _ready():
	nombre_mapa = "colina"
	ancho = 640
	alto = 560
	var suelo = get_node_or_null("Suelo")
	if suelo == null:
		suelo = Sprite2D.new()
		suelo.name = "Suelo"
		suelo.texture = load("res://assets/sprites/mapas/colina.png")
		suelo.centered = false
		suelo.z_index = -2
		add_child(suelo)
	suelo.modulate = color_de_estacion("suelo")
	crear_bordes()
	# bosque de arriba, acantilado, canal y arrozales
	crear_pared(0, 0, 160, 30)
	crear_pared(184, 0, 456, 30)
	crear_pared(0, 198, 298, 42)
	crear_pared(342, 198, 226, 42)
	crear_pared(604, 198, 36, 42)
	crear_pared(568, 0, 36, 334)
	crear_pared(568, 376, 36, 184)
	crear_pared(468, 34, 94, 46)
	crear_pared(472, 86, 90, 48)
	crear_pared(476, 140, 86, 48)

	molino = Sprite2D.new()
	molino.texture = load("res://assets/sprites/objetos/molino.png")
	molino.hframes = 2
	molino.position = Vector2(600, 470)
	molino.offset = Vector2(0, -30)
	add_child(molino)
	crear_pared(600, 446, 30, 24)

	for luz in [[286, 248], [354, 248], [294, 180], [346, 166], [320, 140]]:
		agregar_luz(luz[0], luz[1], 44)

	preparar("res://assets/audio/musica/colina.wav")
	lugares.append_array([
		{"accion": "salida", "escena": "res://escenas/mapas/pueblo.tscn", "destino": Vector2(772, 624), "pos": Vector2(6, 354), "radio": 16},
		{"accion": "salida", "escena": "res://escenas/mapas/montana.tscn", "destino": Vector2(320, 530), "pos": Vector2(172, 6), "radio": 16},
		{"accion": "letrero", "pos": Vector2(190, 70), "radio": 16, "datos": {"jp": "ゆきやま ↑", "romaji": "yukiyama", "es": "Sendero a la montaña nevada. Lleva abrigo: さむいですよ。"}},
		{"accion": "templo", "pos": Vector2(320, 158), "radio": 20},
		{"accion": "campana", "pos": Vector2(450, 160), "radio": 20},
		{"accion": "mirar", "pos": Vector2(234, 98), "radio": 22, "datos": ["やま", "yama", "Desde aquí se ven las montañas (やま), el río y todo el pueblo."]},
		{"accion": "mirar", "pos": Vector2(616, 476), "radio": 22, "datos": ["すいしゃ", "suisha", "Un molino de agua (すいしゃ). Muele el arroz desde hace cien años."]},
		{"accion": "mirar", "pos": Vector2(535, 304), "radio": 18, "datos": ["くら", "kura", "Un almacén antiguo (くら) de paredes blancas. Guarda arroz y recuerdos de familia."]},
		{"accion": "mirar", "pos": Vector2(340, 418), "radio": 18, "datos": ["いど", "ido", "Un pozo (いど). El agua está fresquita."]},
		{"accion": "mirar", "pos": Vector2(520, 194), "radio": 26, "datos": ["たなだ", "tanada", "Arrozales en terrazas (たなだ). Parecen escaleras verdes."]},
		{"accion": "mirar", "pos": Vector2(100, 196), "radio": 40, "datos": ["たけ", "take", "Un bosque de bambú (たけ). El viento suena entre las hojas."]},
		{"accion": "letrero", "pos": Vector2(16, 340), "radio": 16, "datos": {"jp": "ふるい まち", "romaji": "furui machi", "es": "El barrio antiguo. Arriba está el templo (てら)."}},
		{"accion": "casa_vecino", "id": "tanaka", "pos": Vector2(70, 304), "radio": 16},
		{"accion": "casa_vecino", "id": "aoba", "pos": Vector2(190, 304), "radio": 18},
		{"accion": "casa_vecino", "id": "daisuke", "pos": Vector2(440, 304), "radio": 16},
		{"accion": "casa_vecino", "id": "mori", "pos": Vector2(90, 526), "radio": 16},
		{"accion": "casa_vecino", "id": "emi", "pos": Vector2(230, 526), "radio": 16},
		{"accion": "casa_vecino", "id": "yuki", "pos": Vector2(380, 528), "radio": 16},
	])


func animar(delta):
	tiempo_molino += delta
	if tiempo_molino > 0.4:
		tiempo_molino = 0.0
		molino.frame = 1 - molino.frame


func usar_lugar_extra(lugar):
	match lugar.accion:
		"mirar":
			await decir([Juego.linea("", lugar.datos[0], lugar.datos[1], lugar.datos[2])])
		"templo":
			ir_a("res://escenas/interiores/templo.tscn", Vector2(160, 168))
		"campana":
			if Juego.hecho_hoy("campana"):
				await narrar("La campana ya sonó hoy. Su eco todavía se siente.")
				return
			Juego.marcar_hoy("campana")
			Juego.sonido("campana")
			await decir([Juego.linea("", "ゴーン…", "goon...", "Tocas la campana (かね). El sonido llega hasta el río.")])
		"casa_vecino":
			await visitar_casa(lugar.id)


func visitar_casa(id):
	var h = float(Juego.datos.hora) / 60.0
	var casa = CASAS[id]
	if h < 8.0 or h >= 22.0:
		await mirar_casa(id)
		return
	var i = await elegir(["Tocar la puerta", "Irse"], casa.nombre)
	if i != 0:
		return
	await decir([Juego.linea("", "ごめんください… おじゃまします", "gomen kudasai... ojama shimasu", "'¿Hay alguien?... Con permiso.' Así se entra a una casa en Japón.")])
	var escena = "aoba" if id == "aoba" else "casa_" + id
	ir_a("res://escenas/interiores/" + escena + ".tscn", Vector2(160, 168))


func mirar_casa(id):
	var casa = CASAS[id]
	var hay_alguien = false
	for quien in casa.quienes:
		if vecino_en_casa(quien):
			hay_alguien = true
	var texto = "No hay nadie en casa."
	if hay_alguien:
		texto = "Se oye la tele adentro. Ya es tarde para molestar."
	await decir([Juego.linea("", casa.nombre, "", "Una placa con el apellido de la familia. " + texto)])
