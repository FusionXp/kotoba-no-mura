extends Node

const RUTA_VIEJA = "user://partida.json"
const RUTA_RANURA = "user://partida_%d.json"
const RUTA_OPCIONES = "user://opciones.json"
const RANURAS = 3
const HISTORIA = preload("res://datos/historia.gd")
const OBJETOS = preload("res://datos/objetos.gd")
const ROMANCE = preload("res://datos/romance.gd")
const ESTACIONES = ["Primavera", "Verano", "Otoño", "Invierno"]
const ESTACIONES_JP = ["はる", "なつ", "あき", "ふゆ"]

var datos = {}
var ranura_actual = 1
var ocupado = false
var bloqueado_hasta = 0
var volumen_musica = 0.8
var volumen_efectos = 0.8
var voz_activada = true
var indice_resolucion = 0
var pantalla_completa = false
var resoluciones = [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440)]

var reproductor_musica
var musica_actual = ""
var cortina
var reloj_activo = false
var reproductor_ambiente
var ambiente_actual = ""
var reproductor_voz
var voces_anotadas = {}
var reproductor_pasos
var fin_voz_sistema = 0
var ayudas_siempre = false

var colores_piel = [Color("#f7dcc4"), Color("#eebc94"), Color("#d39a6c"), Color("#a86b45"), Color("#6e452c")]
var colores_pelo = [Color("#2a2420"), Color("#5a3820"), Color("#8a5a30"), Color("#d8b060"), Color("#b0482c"), Color("#9aa0b0")]
var colores_ropa = [Color("#c94a3a"), Color("#4a8a5a"), Color("#3d6fb0"), Color("#e0a830"), Color("#8a5aa8"), Color("#ece4d6")]
var colores_pantalon = [Color("#3d4a6b"), Color("#2a2a32"), Color("#6b4a2f"), Color("#a8a49a"), Color("#4a6a3a")]
var peinados = ["Corto", "Largo", "Moño", "En puntas", "Rapado", "Coleta", "Liso", "Ondulado"]
var estilos_ropa = ["Camiseta", "Sudadera", "Yukata", "Vestido", "Overol", "Traje"]
var accesorios = ["Ninguno", "Lentes", "Gorra", "Bufanda", "Flor", "Pañuelo", "Audífonos", "Hachimaki", "Toalla", "Gorra de tren"]
var paises = ["Ecuador", "México", "Colombia", "Perú", "Argentina", "Chile", "España", "Venezuela", "Bolivia", "Otro lugar"]

const KATAKANA = {
	"cha": "チャ", "che": "チェ", "chi": "チ", "cho": "チョ", "chu": "チュ",
	"lla": "ジャ", "lle": "ジェ", "lli": "ジ", "llo": "ジョ", "llu": "ジュ",
	"que": "ケ", "qui": "キ", "gue": "ゲ", "gui": "ギ",
	"a": "ア", "i": "イ", "u": "ウ", "e": "エ", "o": "オ",
	"ka": "カ", "ki": "キ", "ku": "ク", "ke": "ケ", "ko": "コ",
	"ca": "カ", "ce": "セ", "ci": "シ", "co": "コ", "cu": "ク",
	"ga": "ガ", "ge": "ヘ", "gi": "ヒ", "go": "ゴ", "gu": "グ",
	"ja": "ハ", "je": "ヘ", "ji": "ヒ", "jo": "ホ", "ju": "フ",
	"ha": "ア", "he": "エ", "hi": "イ", "ho": "オ", "hu": "ウ",
	"sa": "サ", "se": "セ", "si": "シ", "so": "ソ", "su": "ス",
	"za": "サ", "ze": "セ", "zi": "シ", "zo": "ソ", "zu": "ス",
	"ta": "タ", "te": "テ", "ti": "ティ", "to": "ト", "tu": "トゥ",
	"da": "ダ", "de": "デ", "di": "ディ", "do": "ド", "du": "ドゥ",
	"na": "ナ", "ne": "ネ", "ni": "ニ", "no": "ノ", "nu": "ヌ",
	"ña": "ニャ", "ñe": "ニェ", "ñi": "ニ", "ño": "ニョ", "ñu": "ニュ",
	"ma": "マ", "me": "メ", "mi": "ミ", "mo": "モ", "mu": "ム",
	"ba": "バ", "be": "ベ", "bi": "ビ", "bo": "ボ", "bu": "ブ",
	"va": "バ", "ve": "ベ", "vi": "ビ", "vo": "ボ", "vu": "ブ",
	"pa": "パ", "pe": "ペ", "pi": "ピ", "po": "ポ", "pu": "プ",
	"fa": "ファ", "fe": "フェ", "fi": "フィ", "fo": "フォ", "fu": "フ",
	"ra": "ラ", "re": "レ", "ri": "リ", "ro": "ロ", "ru": "ル",
	"la": "ラ", "le": "レ", "li": "リ", "lo": "ロ", "lu": "ル",
	"ya": "ヤ", "ye": "イェ", "yo": "ヨ", "yu": "ユ",
	"wa": "ワ", "we": "ウェ", "wi": "ウィ", "wo": "ウォ",
	"n": "ン", "m": "ン", "l": "ル", "r": "ル", "s": "ス", "z": "ス",
	"t": "ト", "d": "ド", "k": "ク", "c": "ク", "b": "ブ", "v": "ブ",
	"p": "プ", "f": "フ", "g": "グ", "j": "フ", "x": "クス", "y": "イ",
	" ": "・",
}


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	datos = datos_nuevos()
	agregar_teclas_wasd()
	cargar_opciones()
	mover_partida_vieja()

	reproductor_musica = AudioStreamPlayer.new()
	reproductor_musica.volume_db = -8
	reproductor_musica.finished.connect(reproductor_musica.play)
	add_child(reproductor_musica)
	reproductor_ambiente = AudioStreamPlayer.new()
	reproductor_ambiente.finished.connect(reproductor_ambiente.play)
	add_child(reproductor_ambiente)
	reproductor_voz = AudioStreamPlayer.new()
	add_child(reproductor_voz)
	reproductor_pasos = AudioStreamPlayer.new()
	add_child(reproductor_pasos)
	aplicar_volumen()
	call_deferred("aplicar_video")

	var capa = CanvasLayer.new()
	capa.layer = 100
	add_child(capa)
	cortina = ColorRect.new()
	cortina.color = Color.BLACK
	cortina.size = Vector2(640, 360)
	cortina.modulate.a = 0.0
	cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(cortina)


func datos_nuevos():
	return {
		"nombre": "",
		"pais": "Ecuador",
		"piel": 0,
		"pelo": 0,
		"ropa": 0,
		"pantalon": 0,
		"peinado": 0,
		"estilo_ropa": 0,
		"accesorio": 0,
		"paso": 0,
		"amistad_kenta": 0,
		"amistad": {},
		"lecciones": [],
		"huerto": {},
		"escena": "res://escenas/mapas/pueblo.tscn",
		"dia": 1,
		"hora": 360.0,
		"clima": "sol",
		"monedas": 300,
		"inventario": {},
		"amistad_puntos": {},
		"charla_hoy": {},
		"regalo_hoy": {},
		"corazones": {},
		"cita_hoy": "",
		"eventos": [],
		"pareja": "",
		"telefonos": ["ramen"],
		"mensajes": [],
		"llamada_hoy": 0,
		"casa": 0,
		"muebles": [],
		"conjuntos": [],
		"hecho_hoy": {},
		"final_visto": false,
		"practicas": {}, "srs": {}, "festivales": {},
		"x": 320.0,
		"y": 120.0,
		"guardado": "",
	}


func agregar_teclas_wasd():
	if not InputMap.has_action("mochila"):
		InputMap.add_action("mochila")
		for tecla in [KEY_I, KEY_TAB]:
			var evento_bolsa = InputEventKey.new()
			evento_bolsa.physical_keycode = tecla
			InputMap.action_add_event("mochila", evento_bolsa)
	var teclas = {"ui_up": KEY_W, "ui_down": KEY_S, "ui_left": KEY_A, "ui_right": KEY_D, "ui_accept": KEY_E}
	for accion in teclas:
		var evento = InputEventKey.new()
		evento.physical_keycode = teclas[accion]
		InputMap.action_add_event(accion, evento)


func puede_moverse():
	return not ocupado and Time.get_ticks_msec() > bloqueado_hasta


func liberar():
	ocupado = false
	bloqueado_hasta = Time.get_ticks_msec() + 250


func cambiar_escena(ruta):
	ocupado = true
	var tween = create_tween()
	tween.tween_property(cortina, "modulate:a", 1.0, 0.5)
	await tween.finished
	get_tree().change_scene_to_file(ruta)
	await get_tree().process_frame
	await get_tree().process_frame
	ocupado = false
	var tween2 = create_tween()
	tween2.tween_property(cortina, "modulate:a", 0.0, 0.5)


func ruta_ranura(numero):
	return RUTA_RANURA % numero


func existe_ranura(numero):
	return FileAccess.file_exists(ruta_ranura(numero))


func existe_partida():
	for numero in range(1, RANURAS + 1):
		if existe_ranura(numero):
			return true
	return false


func guardar():
	datos.guardado = Time.get_datetime_string_from_system(false, true)
	var archivo = FileAccess.open(ruta_ranura(ranura_actual), FileAccess.WRITE)
	if archivo == null:
		return
	archivo.store_string(JSON.stringify(datos))
	archivo.close()


func leer_ranura(numero):
	if not existe_ranura(numero):
		return null
	var archivo = FileAccess.open(ruta_ranura(numero), FileAccess.READ)
	var leido = JSON.parse_string(archivo.get_as_text())
	archivo.close()
	return leido


func cargar(numero):
	var leido = leer_ranura(numero)
	if leido == null:
		return false
	datos = datos_nuevos()
	for clave in leido:
		datos[clave] = leido[clave]
	ranura_actual = numero
	for clave in ["paso", "dia", "monedas", "casa", "llamada_hoy", "amistad_kenta"]:
		datos[clave] = int(datos[clave])
	actualizar_partida_vieja()
	return true


func actualizar_partida_vieja():
	if datos.huerto.has("あ"):
		var planta = datos.huerto["あ"]
		datos.huerto = {"vocales": planta}
	if int(datos.paso) >= 2 and not datos.lecciones.has("vocales"):
		datos.lecciones.append("vocales")
		if not datos.huerto.has("vocales"):
			datos.huerto["vocales"] = {"nivel": 0, "repaso": Time.get_unix_time_from_system(), "crecio": ""}
	if int(datos.amistad_kenta) > 0 and not datos.amistad.has("kenta"):
		datos.amistad["kenta"] = int(datos.amistad_kenta)


func mover_partida_vieja():
	if not FileAccess.file_exists(RUTA_VIEJA) or existe_ranura(1):
		return
	var archivo = FileAccess.open(RUTA_VIEJA, FileAccess.READ)
	var texto = archivo.get_as_text()
	archivo.close()
	var nuevo = FileAccess.open(ruta_ranura(1), FileAccess.WRITE)
	nuevo.store_string(texto)
	nuevo.close()
	DirAccess.remove_absolute(RUTA_VIEJA)


func texto_objetivo(paso):
	if paso == 0:
		return "Habla con el niño de la estación."
	elif paso == 1:
		return "Busca tu casa nueva (a la izquierda)."
	elif paso == 2:
		return "Vuelve con el niño de la estación."
	var indice = paso - 3
	if indice < HISTORIA.PASOS.size():
		return HISTORIA.PASOS[indice].objetivo
	return "¡Todo completado! Vive en Kotobamura y repasa cada día."


func capitulo_de(paso):
	if paso < 3:
		return 1
	var indice = paso - 3
	if indice < HISTORIA.PASOS.size():
		return HISTORIA.PASOS[indice].capitulo
	return HISTORIA.PASOS[HISTORIA.PASOS.size() - 1].capitulo


func amistad_de_mision(id):
	return int(datos.amistad.get(id, 0))


func agregar_capas_npc(padre, estilo):
	var capas = lista_de_capas(Color(estilo.piel), Color(estilo.pelo), Color(estilo.ropa), Color(estilo.pantalon), int(estilo.peinado), int(estilo.estilo_ropa), int(estilo.accesorio))
	return poner_capas(padre, capas)


func lista_de_capas(piel, pelo, ropa, pantalon, peinado, estilo, accesorio):
	var capas = []
	capas.append(["jugador_piel", piel])
	capas.append(["jugador_base", Color.WHITE])
	if estilo == 0 or estilo == 1 or estilo == 5:
		capas.append(["jugador_pantalon", pantalon])
	if estilo == 4 or estilo == 5:
		capas.append(["jugador_camisa_" + str(estilo), Color.WHITE])
	capas.append(["jugador_ropa_" + str(estilo), ropa])
	capas.append(["jugador_pelo_" + str(peinado), pelo])
	if accesorio > 0:
		capas.append(["jugador_accesorio_" + str(accesorio), Color.WHITE])
	return capas


func poner_capas(padre, capas):
	var sprites = []
	for capa in capas:
		var sprite = Sprite2D.new()
		sprite.texture = load("res://assets/sprites/personajes/" + capa[0] + ".png")
		sprite.hframes = 5
		sprite.vframes = 4
		sprite.offset = Vector2(0, -16)
		sprite.modulate = capa[1]
		padre.add_child(sprite)
		sprites.append(sprite)
	return sprites


func guardar_opciones():
	var opciones = {
		"musica": volumen_musica,
		"efectos": volumen_efectos,
		"voz": voz_activada,
		"resolucion": indice_resolucion,
		"completa": pantalla_completa,
	}
	var archivo = FileAccess.open(RUTA_OPCIONES, FileAccess.WRITE)
	if archivo == null:
		return
	archivo.store_string(JSON.stringify(opciones))
	archivo.close()


func cargar_opciones():
	if not FileAccess.file_exists(RUTA_OPCIONES):
		return
	var archivo = FileAccess.open(RUTA_OPCIONES, FileAccess.READ)
	var leido = JSON.parse_string(archivo.get_as_text())
	archivo.close()
	if leido == null:
		return
	var musica_guardada = leido.get("musica", 0.8)
	if typeof(musica_guardada) == TYPE_BOOL:
		if musica_guardada:
			musica_guardada = 0.8
		else:
			musica_guardada = 0.0
	volumen_musica = float(musica_guardada)
	volumen_efectos = float(leido.get("efectos", 0.8))
	voz_activada = leido.get("voz", true)
	indice_resolucion = int(leido.get("resolucion", 0))
	pantalla_completa = leido.get("completa", false)


func a_decibeles(volumen):
	if volumen <= 0.01:
		return -80.0
	return linear_to_db(volumen)


func aplicar_volumen():
	if reproductor_ambiente != null:
		reproductor_ambiente.volume_db = -10 + a_decibeles(volumen_efectos)
	reproductor_musica.volume_db = -8 + a_decibeles(volumen_musica)


func resoluciones_disponibles():
	var lista = []
	var pantalla = DisplayServer.screen_get_size()
	for resolucion in resoluciones:
		if resolucion.x <= pantalla.x and resolucion.y <= pantalla.y:
			lista.append(resolucion)
	if lista.size() == 0:
		lista.append(resoluciones[0])
	return lista


func aplicar_video():
	if OS.has_feature("web"):
		return
	if pantalla_completa:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	var lista = resoluciones_disponibles()
	indice_resolucion = clamp(indice_resolucion, 0, lista.size() - 1)
	var tamano = lista[indice_resolucion]
	DisplayServer.window_set_size(tamano)
	var inicio = DisplayServer.screen_get_position()
	var pantalla = DisplayServer.screen_get_size()
	DisplayServer.window_set_position(inicio + (pantalla - tamano) / 2)


func musica(ruta):
	if ruta == musica_actual and reproductor_musica.playing:
		return
	musica_actual = ruta
	reproductor_musica.stream = load(ruta)
	reproductor_musica.play()


func sonido(nombre):
	if volumen_efectos <= 0.01:
		return
	var reproductor = AudioStreamPlayer.new()
	reproductor.stream = load("res://assets/audio/efectos/" + nombre + ".wav")
	reproductor.volume_db = -4 + a_decibeles(volumen_efectos)
	add_child(reproductor)
	reproductor.finished.connect(reproductor.queue_free)
	reproductor.play()


func paso():
	if volumen_efectos <= 0.01:
		return
	var suelo = "tierra"
	if String(datos.escena).contains("montana"):
		suelo = "nieve"
	elif String(datos.escena).contains("/interiores/"):
		suelo = "madera"
	reproductor_pasos.stream = load("res://assets/audio/efectos/paso_" + suelo + ".wav")
	reproductor_pasos.pitch_scale = randf_range(0.85, 1.15)
	reproductor_pasos.volume_db = -16 + a_decibeles(volumen_efectos)
	reproductor_pasos.play()


const VOCES = {
	"hige": [1.6, 0.9, false], "kenta": [1.7, 1.05, false], "hana": [0.95, 0.72, false],
	"tanaka": [0.6, 0.8, true], "daisuke": [0.8, 1.0, true], "yuki": [1.35, 1.0, false],
	"mori": [0.7, 0.72, true], "rei": [0.95, 0.8, false], "minori": [1.3, 1.05, false],
	"shiori": [1.1, 0.75, false], "ishida": [0.55, 0.75, true], "emi": [1.15, 0.85, false],
	"ryou": [0.75, 0.85, true], "ekiin": [0.85, 0.9, true],
}


func voz_japonesa(hombre):
	var voces = DisplayServer.tts_get_voices()
	var elegida = ""
	for voz in voces:
		if not String(voz.language).begins_with("ja"):
			continue
		var nombre = String(voz.name).to_lower()
		var es_hombre = nombre.contains("ichiro") or nombre.contains("keita") or nombre.contains("male") and not nombre.contains("female")
		if elegida == "":
			elegida = voz.id
		if es_hombre == hombre:
			return voz.id
	return elegida


func ruta_voz(texto, quien):
	var carpeta = quien
	if not VOCES.has(quien):
		quien = ""
		carpeta = "general"
	return "res://assets/audio/voces/" + carpeta + "/" + (quien + "|" + texto).md5_text() + ".wav"


func hablar(texto, quien = ""):
	if not voz_activada or texto == "":
		return
	callar()
	var ruta = ruta_voz(texto, quien)
	if ResourceLoader.exists(ruta):
		reproductor_voz.stream = load(ruta)
		reproductor_voz.volume_db = a_decibeles(volumen_efectos)
		reproductor_voz.play()
		return
	anotar_voz_faltante(texto, quien)
	var datos_voz = VOCES.get(quien, [1.0, 0.85, false])
	var voz = voz_japonesa(datos_voz[2])
	if voz == "":
		return
	DisplayServer.tts_speak(texto, voz, 80, datos_voz[0], datos_voz[1], 0, true)
	fin_voz_sistema = Time.get_ticks_msec() + texto.length() * 160


func anotar_voz_faltante(texto, quien):
	# solo mientras pruebas desde Godot: guarda las frases que no tienen audio
	if not OS.has_feature("editor"):
		return
	if voces_anotadas.has(quien + "|" + texto):
		return
	voces_anotadas[quien + "|" + texto] = true
	var ruta = "user://voces_faltantes.txt"
	var archivo
	if FileAccess.file_exists(ruta):
		archivo = FileAccess.open(ruta, FileAccess.READ_WRITE)
		archivo.seek_end()
	else:
		archivo = FileAccess.open(ruta, FileAccess.WRITE)
	if archivo != null:
		archivo.store_line(quien + "\t" + texto)


func esta_hablando():
	# no se le pregunta a la voz del sistema cada cuadro porque en Windows puede cerrar el juego
	if reproductor_voz != null and reproductor_voz.playing:
		return true
	return Time.get_ticks_msec() < fin_voz_sistema


func callar():
	fin_voz_sistema = 0
	DisplayServer.tts_stop()
	if reproductor_voz != null:
		reproductor_voz.stop()


func nombre_en_katakana(nombre):
	var texto = quitar_acentos(nombre.to_lower())
	var resultado = ""
	var i = 0
	while i < texto.length():
		var encontrado = false
		for largo in [3, 2, 1]:
			var parte = texto.substr(i, largo)
			if parte.length() == largo and KATAKANA.has(parte):
				resultado += KATAKANA[parte]
				i += largo
				encontrado = true
				break
		if not encontrado:
			i += 1
	return resultado


func quitar_acentos(texto):
	var cambios = {"á": "a", "é": "e", "í": "i", "ó": "o", "ú": "u", "ü": "u"}
	for letra in cambios:
		texto = texto.replace(letra, cambios[letra])
	return texto


func linea(quien, jp, romaji, es, cara = "normal", retrato = ""):
	var nueva = {"quien": quien, "jp": jp, "romaji": romaji, "es": es, "cara": cara}
	if retrato != "":
		nueva["retrato"] = retrato
	return nueva


func narrar(es):
	return {"quien": "", "jp": "", "romaji": "", "es": es, "cara": "normal"}


func elegir_de(lista, indice):
	return lista[int(indice) % lista.size()]


func capas_jugador(info):
	var piel = elegir_de(colores_piel, info.get("piel", 0))
	var pelo = elegir_de(colores_pelo, info.get("pelo", 0))
	var ropa = elegir_de(colores_ropa, info.get("ropa", 0))
	var pantalon = elegir_de(colores_pantalon, info.get("pantalon", 0))
	var peinado = int(info.get("peinado", 0)) % peinados.size()
	var estilo = int(info.get("estilo_ropa", 0)) % estilos_ropa.size()
	var accesorio = int(info.get("accesorio", 0)) % accesorios.size()
	return lista_de_capas(piel, pelo, ropa, pantalon, peinado, estilo, accesorio)


func agregar_capas_jugador(padre, info):
	return poner_capas(padre, capas_jugador(info))


func crear_estilo(fondo, borde):
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = fondo
	estilo.border_color = borde
	estilo.set_border_width_all(3)
	estilo.set_corner_radius_all(6)
	estilo.set_content_margin_all(6)
	return estilo


func estilo_boton(fondo, borde):
	var estilo = crear_estilo(fondo, borde)
	estilo.content_margin_top = 1
	estilo.content_margin_bottom = 1
	return estilo


func achicar_texto(control, ancho, tamanos = [16, 14, 12, 10]):
	# baja el tamaño de la letra hasta que el texto quepa
	var fuente = control.get_theme_font("font")
	for tamano in tamanos:
		control.add_theme_font_size_override("font_size", tamano)
		if fuente.get_string_size(control.text, HORIZONTAL_ALIGNMENT_LEFT, -1, tamano).x <= ancho:
			return


func crear_boton(texto, tamano_letra = 16):
	var boton = Button.new()
	boton.text = texto
	estilizar_boton(boton, tamano_letra)
	return boton


func estilizar_boton(boton, tamano_letra = 16):
	boton.focus_mode = Control.FOCUS_ALL
	boton.add_theme_font_size_override("font_size", tamano_letra)
	boton.add_theme_stylebox_override("normal", estilo_boton(Color("#8b5a3c"), Color("#4a2e1e")))
	boton.add_theme_stylebox_override("hover", estilo_boton(Color("#a86e4a"), Color("#4a2e1e")))
	boton.add_theme_stylebox_override("pressed", estilo_boton(Color("#6e4630"), Color("#4a2e1e")))
	boton.add_theme_stylebox_override("focus", estilo_boton(Color(0, 0, 0, 0), Color("#f2c14e")))
	boton.add_theme_stylebox_override("disabled", estilo_boton(Color("#c4a88c"), Color("#9a7e66")))
	boton.add_theme_color_override("font_disabled_color", Color("#f5ead8"))
	boton.add_theme_color_override("font_color", Color("#fff3d6"))
	boton.add_theme_color_override("font_hover_color", Color("#ffffff"))
	boton.add_theme_color_override("font_pressed_color", Color("#f2c14e"))
	boton.add_theme_color_override("font_focus_color", Color("#fff3d6"))
	boton.pressed.connect(sonido.bind("boton"))


func crear_campo_texto():
	var campo = LineEdit.new()
	var estilo = crear_estilo(Color("#fffaf0"), Color("#8b5a3c"))
	estilo.set_border_width_all(2)
	campo.add_theme_stylebox_override("normal", estilo)
	campo.add_theme_stylebox_override("focus", crear_estilo(Color(0, 0, 0, 0), Color("#d9472b")))
	campo.add_theme_color_override("font_color", Color("#4a2e1e"))
	campo.add_theme_color_override("font_placeholder_color", Color("#b0a090"))
	campo.add_theme_color_override("caret_color", Color("#d9472b"))
	return campo


func crear_lista(opciones):
	var lista = OptionButton.new()
	for opcion in opciones:
		lista.add_item(opcion)
	lista.add_theme_stylebox_override("normal", estilo_boton(Color("#8b5a3c"), Color("#4a2e1e")))
	lista.add_theme_stylebox_override("hover", estilo_boton(Color("#a86e4a"), Color("#4a2e1e")))
	lista.add_theme_stylebox_override("pressed", estilo_boton(Color("#6e4630"), Color("#4a2e1e")))
	lista.add_theme_stylebox_override("focus", estilo_boton(Color(0, 0, 0, 0), Color("#f2c14e")))
	lista.add_theme_color_override("font_color", Color("#fff3d6"))
	lista.add_theme_color_override("font_hover_color", Color("#ffffff"))
	lista.add_theme_color_override("font_pressed_color", Color("#f2c14e"))
	lista.add_theme_color_override("font_focus_color", Color("#fff3d6"))
	var menu = lista.get_popup()
	menu.add_theme_stylebox_override("panel", crear_estilo(Color("#fff3d6"), Color("#5a3a26")))
	menu.add_theme_stylebox_override("hover", crear_estilo(Color("#e8c9a0"), Color("#e8c9a0")))
	menu.add_theme_color_override("font_color", Color("#4a2e1e"))
	menu.add_theme_color_override("font_hover_color", Color("#4a2e1e"))
	return lista


func crear_barra(valor):
	var barra = HSlider.new()
	barra.min_value = 0
	barra.max_value = 100
	barra.step = 5
	barra.value = valor
	var pista = StyleBoxFlat.new()
	pista.bg_color = Color("#c8a06a")
	pista.set_corner_radius_all(3)
	pista.content_margin_top = 3
	pista.content_margin_bottom = 3
	var llena = StyleBoxFlat.new()
	llena.bg_color = Color("#d9472b")
	llena.set_corner_radius_all(3)
	barra.add_theme_stylebox_override("slider", pista)
	barra.add_theme_stylebox_override("grabber_area", llena)
	barra.add_theme_stylebox_override("grabber_area_highlight", llena)
	return barra


func crear_etiqueta(texto, tamano_letra = 16, color = Color("#fff3d6")):
	var etiqueta = Label.new()
	etiqueta.text = texto
	etiqueta.add_theme_font_size_override("font_size", tamano_letra)
	etiqueta.add_theme_color_override("font_color", color)
	etiqueta.add_theme_constant_override("line_spacing", -6)
	return etiqueta


func crear_panel(posicion, tamano):
	var panel = Panel.new()
	panel.position = posicion
	panel.size = tamano
	panel.add_theme_stylebox_override("panel", crear_estilo(Color("#fff3d6"), Color("#5a3a26")))
	return panel


func _process(delta):
	if reloj_activo and not ocupado:
		datos.hora = min(float(datos.hora) + delta / 1.5, 1440.0)


func ambiente(ruta):
	if ruta == ambiente_actual:
		return
	ambiente_actual = ruta
	if ruta == "":
		reproductor_ambiente.stop()
		return
	reproductor_ambiente.stream = load(ruta)
	reproductor_ambiente.play()


func hora_texto():
	var minutos = int(datos.hora)
	var h = minutos / 60
	if h >= 24:
		h = 0
	return "%02d:%02d" % [h, minutos % 60]


func es_de_noche():
	return float(datos.hora) >= 19 * 60


func estacion():
	var paso = int(datos.paso)
	if paso < HISTORIA.FINAL:
		var capitulo = capitulo_de(paso)
		if capitulo <= 3:
			return 0
		if capitulo <= 6:
			return 1
		if capitulo <= 8:
			return 2
		return 3
	return (int(datos.dia) / 7) % 4


# ---------------- dias de la semana y festivales ----------------
const DIAS_SEMANA = ["月", "火", "水", "木", "金", "土", "日"]
const DIAS_SEMANA_ES = ["lunes", "martes", "miércoles", "jueves", "viernes", "sábado", "domingo"]
# cada estacion tiene su festival en un dia de la semana
const FESTIVALES = [
	{"id": "hanami", "estacion": 0, "dia": 5, "jp": "はなみ", "es": "Hanami: ver los cerezos en flor"},
	{"id": "tanabata", "estacion": 1, "dia": 3, "jp": "たなばた", "es": "Tanabata: el festival de las estrellas"},
	{"id": "tsukimi", "estacion": 2, "dia": 4, "jp": "つきみ", "es": "Tsukimi: mirar la luna llena"},
	{"id": "yukimi", "estacion": 3, "dia": 6, "jp": "ゆきみ", "es": "Yukimi: la fiesta de la nieve"},
]


func dia_semana():
	return (int(datos.dia) - 1) % 7


func es_fin_de_semana():
	return dia_semana() >= 5


func festival_hoy():
	for f in FESTIVALES:
		if f.estacion == estacion() and f.dia == dia_semana():
			return f
	return {}


# ---------------- repaso espaciado ----------------
const ESPERAS = [1, 2, 4, 7, 14]


func actualizar_srs(correctos, fallados):
	var hoy = int(datos.dia)
	for kana in fallados:
		datos.srs[kana] = {"nivel": 0, "dia": hoy + 1}
	for kana in correctos:
		if fallados.has(kana) or not datos.srs.has(kana):
			continue
		var nivel = int(datos.srs[kana].nivel) + 1
		if nivel >= ESPERAS.size():
			datos.srs.erase(kana)
		else:
			datos.srs[kana] = {"nivel": nivel, "dia": hoy + ESPERAS[nivel]}


func pendientes_srs():
	var lista = []
	for kana in datos.srs:
		if int(datos.srs[kana].dia) <= int(datos.dia):
			lista.append(kana)
	return lista


func nombre_estacion():
	return ESTACIONES_JP[estacion()] + " " + ESTACIONES[estacion()]


func nuevo_dia():
	datos.dia = int(datos.dia) + 1
	datos.hora = 360.0
	datos.cita_hoy = ""
	datos.hecho_hoy = {}
	datos.llamada_hoy = 0
	var azar = randf()
	datos.clima = "sol"
	if estacion() == 3 and azar < 0.45:
		datos.clima = "nieve"
	elif estacion() != 3 and azar < 0.22:
		datos.clima = "lluvia"
	if randf() < 0.45:
		var posibles = []
		for id in datos.telefonos:
			if id != "ramen":
				posibles.append(id)
		if posibles.size() > 0:
			datos.mensajes.append(posibles[randi() % posibles.size()])


func hecho_hoy(clave):
	return datos.hecho_hoy.has(clave)


func marcar_hoy(clave):
	datos.hecho_hoy[clave] = true


func cantidad(id):
	return int(datos.inventario.get(id, 0))


func tiene(id, n = 1):
	return cantidad(id) >= n


func dar(id, n = 1):
	datos.inventario[id] = cantidad(id) + n


func quitar(id, n = 1):
	var queda = cantidad(id) - n
	if queda <= 0:
		datos.inventario.erase(id)
	else:
		datos.inventario[id] = queda


func ganar(monedas):
	datos.monedas = int(datos.monedas) + monedas
	if monedas > 0:
		sonido("monedas")


func pagar(monedas):
	if int(datos.monedas) < monedas:
		return false
	datos.monedas = int(datos.monedas) - monedas
	sonido("monedas")
	return true


func nombre_objeto(id):
	var o = OBJETOS.OBJETOS[id]
	return o.jp + " (" + o.es + ")"


func es_romance(id):
	return ROMANCE.NPCS.has(id)


func amistad_de(id):
	var nivel = amistad_de_mision(id)
	var puntos = int(datos.amistad_puntos.get(id, 0))
	if puntos > 0:
		var tope = 4
		if es_romance(id):
			tope = 5
		nivel = max(nivel, min(tope, 1 + puntos / 8))
	return nivel


func sumar_amistad(id, puntos):
	datos.amistad_puntos[id] = max(0, int(datos.amistad_puntos.get(id, 0)) + puntos)


func ayuda_nivel(id):
	if ayudas_siempre:
		return 0
	var capitulo = capitulo_de(int(datos.paso))
	var nivel = 0
	if capitulo >= 4:
		nivel = 1
	if capitulo >= 7:
		nivel = 2
	if id != "" and id != "hige" and amistad_de(id) >= 4:
		nivel = min(2, nivel + 1)
	return nivel


func icono(id):
	var textura = AtlasTexture.new()
	textura.atlas = load("res://assets/sprites/ui/objetos.png")
	var i = int(OBJETOS.OBJETOS[id].icono)
	textura.region = Rect2((i % OBJETOS.COLUMNAS) * 16, (i / OBJETOS.COLUMNAS) * 16, 16, 16)
	return textura


func crear_fondo_oscuro(capa):
	var fondo = ColorRect.new()
	fondo.color = Color(0, 0, 0, 0.55)
	fondo.size = Vector2(640, 360)
	capa.add_child(fondo)
	return fondo


func crear_titulo(panel, texto, ancho):
	var titulo = crear_etiqueta(texto, 22, Color("#4a2e1e"))
	titulo.position = Vector2(0, 6)
	titulo.size = Vector2(ancho, 30)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(titulo)
	return titulo
