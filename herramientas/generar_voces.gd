extends Control

# Abre VOICEVOX, luego abre esta escena en Godot y pulsa F6.
# Crea un audio por cada frase en japones del juego.
# Si lo vuelves a correr, solo hace las frases que faltan.

const SERVIDOR = "http://127.0.0.1:50021"
const DIALOGOS = preload("res://datos/dialogos.gd")
const CARPETAS = ["res://datos", "res://datos/lecciones", "res://scripts"]

# personaje: [voces de VOICEVOX que le quedan (la primera que exista), velocidad, tono]
const VOCES = {
	"": [["四国めたん", "九州そら"], 0.9, 0.0],
	"kenta": [["白上虎太郎", "ずんだもん"], 1.05, 0.02],
	"hige": [["猫使ビィ", "白上虎太郎"], 0.95, -0.02],
	"hana": [["もち子さん", "冥鳴ひまり"], 0.9, -0.04],
	"tanaka": [["青山龍星", "玄野武宏"], 0.95, 0.0],
	"daisuke": [["玄野武宏", "剣崎雌雄"], 1.05, 0.0],
	"yuki": [["春日部つむぎ", "四国めたん"], 1.05, 0.0],
	"mori": [["麒ヶ島宗麟", "雀松朱司", "青山龍星"], 0.9, 0.0],
	"rei": [["冥鳴ひまり", "九州そら"], 0.95, -0.02],
	"minori": [["雨晴はう", "春日部つむぎ"], 1.05, 0.02],
	"shiori": [["WhiteCUL", "小夜/SAYO", "九州そら"], 0.9, 0.0],
	"ishida": [["ちび式じい", "青山龍星"], 0.9, 0.0],
	"emi": [["九州そら", "四国めたん"], 1.0, 0.0],
	"ryou": [["剣崎雌雄", "玄野武宏"], 1.0, 0.0],
	"ekiin": [["雀松朱司", "玄野武宏"], 1.0, 0.0],
}

var etiqueta
var http
var ids = {}
var frases = []
var ya_vistas = {}
var regla_japones = RegEx.new()


func _ready():
	regla_japones.compile("[\\x{3040}-\\x{30ff}\\x{4e00}-\\x{9fff}]")
	var fondo = ColorRect.new()
	fondo.color = Color(0.1, 0.1, 0.15)
	fondo.size = Vector2(640, 360)
	add_child(fondo)
	etiqueta = Label.new()
	etiqueta.position = Vector2(20, 20)
	etiqueta.size = Vector2(600, 320)
	etiqueta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(etiqueta)
	http = HTTPRequest.new()
	add_child(http)
	empezar()


func escribir(texto):
	etiqueta.text = texto
	print(texto)


func pedir(url, cuerpo = null):
	if cuerpo == null:
		http.request(url, [], HTTPClient.METHOD_GET)
	else:
		http.request(url, ["Content-Type: application/json"], HTTPClient.METHOD_POST, cuerpo)
	var respuesta = await http.request_completed
	if respuesta[0] != HTTPRequest.RESULT_SUCCESS or respuesta[1] != 200:
		return null
	return respuesta[3]


func empezar():
	escribir("Buscando VOICEVOX...")
	var cuerpo = await pedir(SERVIDOR + "/speakers")
	if cuerpo == null:
		escribir("No encuentro VOICEVOX.\n\nÁbrelo, espera a que cargue y vuelve a pulsar F6.")
		return
	var hablantes = JSON.parse_string(cuerpo.get_string_from_utf8())
	var resumen = "Voces elegidas:\n"
	for quien in VOCES:
		ids[quien] = buscar_voz(hablantes, VOCES[quien][0])
		resumen += "  " + (quien if quien != "" else "general") + ": " + str(ids[quien][1]) + "\n"
	print(resumen)

	juntar_frases()
	var hechas = 0
	var nuevas = 0
	for frase in frases:
		hechas += 1
		var ruta = Juego.ruta_voz(frase[1], frase[0])
		if FileAccess.file_exists(ruta):
			continue
		escribir("Creando voces... " + str(hechas) + " de " + str(frases.size()) + "\n\n" + frase[0] + ": " + frase[1])
		var listo = await crear_audio(frase[0], frase[1], ruta)
		if listo:
			nuevas += 1
	escribir("¡Listo! Audios nuevos: " + str(nuevas) + "\nTotal de frases: " + str(frases.size()) + "\n\nCierra esta ventana y vuelve a Godot para que importe los audios.\n\n" + resumen)


func buscar_voz(hablantes, nombres):
	for nombre in nombres:
		for h in hablantes:
			if String(h.name).contains(nombre):
				var id = h.styles[0].id
				for estilo in h.styles:
					if estilo.name == "ノーマル" or estilo.name == "ふつう":
						id = estilo.id
				return [id, h.name]
	return [hablantes[0].styles[0].id, hablantes[0].name]


func tiene_japones(texto):
	return regla_japones.search(texto) != null


func agregar(quien, texto):
	if not VOCES.has(quien):
		quien = ""
	if texto == "" or texto.contains("{") or not tiene_japones(texto):
		return
	if ya_vistas.has(quien + "|" + texto):
		return
	ya_vistas[quien + "|" + texto] = true
	frases.append([quien, texto])


func juntar_frases():
	var textos = []
	for carpeta in CARPETAS:
		for archivo in DirAccess.get_files_at(carpeta):
			if archivo.ends_with(".gd"):
				textos.append(FileAccess.get_file_as_string(carpeta + "/" + archivo))

	# primero las frases que dice un personaje
	var con_quien = RegEx.new()
	con_quien.compile("\\[\"(\\w+)\",\\s*\"([^\"]*)\"")
	var tomadas = {}
	for texto in textos:
		for r in con_quien.search_all(texto):
			if VOCES.has(r.get_string(1)) and r.get_string(1) != "":
				agregar(r.get_string(1), r.get_string(2))
				tomadas[r.get_string(2)] = true

	# las frases de dialogos.gd: por lugar, lluvia, fin de semana y fiestas
	for id in DIALOGOS.LUGAR:
		for lugar in DIALOGOS.LUGAR[id]:
			for f in DIALOGOS.LUGAR[id][lugar]:
				agregar(id, f[0])
				tomadas[f[0]] = true
	var comunes = DIALOGOS.LLUVIA + DIALOGOS.FINDE
	for fiesta in DIALOGOS.FESTIVAL:
		comunes = comunes + DIALOGOS.FESTIVAL[fiesta]
	for id in DIALOGOS.LUGAR:
		for f in comunes:
			agregar(id, f[0])
			tomadas[f[0]] = true

	# luego todo lo demas en japones, con la voz general
	var cualquiera = RegEx.new()
	cualquiera.compile("\"([^\"\\n]*)\"")
	for texto in textos:
		for r in cualquiera.search_all(texto):
			if not tomadas.has(r.get_string(1)):
				agregar("", r.get_string(1))

	# y las que el juego anoto mientras jugabas
	var faltantes = FileAccess.get_file_as_string("user://voces_faltantes.txt")
	for fila in faltantes.split("\n"):
		var partes = fila.split("\t")
		if partes.size() == 2:
			agregar(partes[0], partes[1])


func limpiar(texto):
	texto = texto.replace("♪", "").replace("〜", "ー").replace("~", "ー").replace("…", "、").replace("...", "、")
	texto = texto.replace("「", "").replace("」", "").replace("・", "、")
	return texto.strip_edges()


func crear_audio(quien, texto, ruta):
	var voz = ids[quien][0]
	var url = SERVIDOR + "/audio_query?speaker=" + str(voz) + "&text=" + limpiar(texto).uri_encode()
	var cuerpo = await pedir(url, "")
	if cuerpo == null:
		print("No se pudo: " + texto)
		return false
	var consulta = JSON.parse_string(cuerpo.get_string_from_utf8())
	consulta.speedScale = VOCES[quien][1]
	consulta.pitchScale = VOCES[quien][2]
	consulta.prePhonemeLength = 0.05
	consulta.postPhonemeLength = 0.1
	consulta.outputSamplingRate = 24000
	var audio = await pedir(SERVIDOR + "/synthesis?speaker=" + str(voz), JSON.stringify(consulta))
	if audio == null:
		print("No se pudo: " + texto)
		return false
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ruta.get_base_dir()))
	var archivo = FileAccess.open(ProjectSettings.globalize_path(ruta), FileAccess.WRITE)
	archivo.store_buffer(audio)
	archivo.close()
	return true
