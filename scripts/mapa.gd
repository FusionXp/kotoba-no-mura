extends Node2D

const CURSO = preload("res://datos/lecciones/curso.gd")
const HISTORIA = preload("res://datos/historia.gd")
const ROMANCE = preload("res://datos/romance.gd")
const VECINOS = preload("res://datos/vecinos.gd")
const OBJETOS = preload("res://datos/objetos.gd")
const RUTINAS = preload("res://datos/rutinas.gd")
const DIALOGOS = preload("res://datos/dialogos.gd")
const MAPAS_EXTERIORES = ["pueblo", "granja", "colina", "montana"]
const HIGE = "ひげ (Hige)"
const REGALABLES = ["comida", "regalo", "plato", "cosecha", "pez", "basura"]

var nombre_mapa = "pueblo"
var ancho = 800
var alto = 832
var exterior = true
var jugador
var dialogo
var aviso
var etiqueta_objetivo
var etiqueta_dia
var etiqueta_hora
var etiqueta_aviso
var lugares = []
var controles = []
var capa_pausa
var boton_guardar
var boton_seguir
var panel_abierto = false
var vecinos = {}
var luz_mundo
var luces = []
var tiempo_hud = 0.0
var tiempo_vecinos = 0.0
var mapa_rutas = null
var mariposas = []
var pajaro = null
var tiempo_pajaro = 0.0
var animales = []
var luciernagas = []
var capa_hud
var panel_objetivo
var panel_reloj


func preparar(musica):
	y_sort_enabled = true
	Juego.musica(musica)
	Juego.datos.escena = scene_file_path
	dialogo = preload("res://scripts/dialogo.gd").new()
	add_child(dialogo)
	crear_jugador()
	crear_vecinos()
	crear_hud()
	crear_pausa()
	if DisplayServer.is_touchscreen_available():
		crear_controles_tactiles()
	luz_mundo = CanvasModulate.new()
	add_child(luz_mundo)
	if exterior:
		crear_clima()
		if nombre_mapa != "tokio" and nombre_mapa != "montana":
			crear_vida()
		if nombre_mapa != "tokio":
			crear_animales()
	poner_ambiente()
	actualizar_luz()
	actualizar_hud()
	actualizar_objetivo()
	Juego.reloj_activo = true


# ---------------- jugador, vecinos y paredes ----------------

func crear_jugador():
	jugador = preload("res://scripts/jugador.gd").new()
	jugador.position = Vector2(Juego.datos.x, Juego.datos.y)
	add_child(jugador)

	var camara = Camera2D.new()
	camara.position = Vector2(0, -16)
	camara.zoom = Vector2(2, 2)
	camara.limit_left = 0
	camara.limit_top = 0
	camara.limit_right = ancho
	camara.limit_bottom = alto
	camara.position_smoothing_enabled = true
	jugador.add_child(camara)
	camara.make_current()

	aviso = Sprite2D.new()
	aviso.texture = load("res://assets/sprites/ui/aviso.png")
	aviso.position = Vector2(0, -40)
	aviso.visible = false
	jugador.add_child(aviso)


func crear_pared(x, y, w, h):
	var cuerpo = StaticBody2D.new()
	var forma = CollisionShape2D.new()
	var rectangulo = RectangleShape2D.new()
	rectangulo.size = Vector2(w, h)
	forma.shape = rectangulo
	forma.position = Vector2(x + w / 2.0, y + h / 2.0)
	cuerpo.add_child(forma)
	add_child(cuerpo)


func crear_bordes():
	crear_pared(0, -16, ancho, 16)
	crear_pared(0, alto, ancho, 16)
	crear_pared(-16, 0, 16, alto)
	crear_pared(ancho, 0, 16, alto)


func escenario():
	var nodo = get_node_or_null("Escenario")
	if nodo == null:
		nodo = Node2D.new()
		nodo.name = "Escenario"
		nodo.y_sort_enabled = true
		add_child(nodo)
	return nodo


func poner_sprite(ruta, x, y, pie = 2, colision = []):
	var clave = ruta.get_file().get_basename() + "_" + str(int(x)) + "_" + str(int(y))
	var existente = get_node_or_null("Escenario/" + clave)
	if existente != null:
		return existente
	var sprite = Sprite2D.new()
	sprite.name = clave
	sprite.texture = load(ruta)
	sprite.offset = Vector2(0, -sprite.texture.get_height() / 2.0 + pie)
	sprite.position = Vector2(x, y)
	escenario().add_child(sprite)
	if colision.size() == 4:
		var cuerpo = StaticBody2D.new()
		var forma = CollisionShape2D.new()
		var rectangulo = RectangleShape2D.new()
		rectangulo.size = Vector2(colision[2], colision[3])
		forma.shape = rectangulo
		forma.position = Vector2(colision[0] + colision[2] / 2.0, colision[1] + colision[3] / 2.0)
		cuerpo.add_child(forma)
		sprite.add_child(cuerpo)
	return sprite

func agregar_sombra(nodo):
	var sombra = Sprite2D.new()
	sombra.texture = load("res://assets/sprites/personajes/sombra.png")
	sombra.position = Vector2(0, -1)
	sombra.show_behind_parent = true
	nodo.add_child(sombra)


func datos_npc(id):
	if id == "ekiin":
		return HISTORIA.EKIIN
	if HISTORIA.NPCS.has(id):
		return HISTORIA.NPCS[id]
	return ROMANCE.NPCS[id]


func crear_vecinos():
	var todos = HISTORIA.NPCS.keys() + ROMANCE.NPCS.keys() + ["ekiin"]
	for id in todos:
		var d = datos_npc(id)
		if d.get("mapa", "pueblo") != nombre_mapa and not pasa_por_aqui(id):
			continue
		var vecino = get_node_or_null("Vecinos/" + id)
		var capas = []
		if vecino == null:
			vecino = Node2D.new()
			vecino.position = Vector2(d.pos[0], d.pos[1])
			add_child(vecino)
			agregar_sombra(vecino)
			capas = Juego.agregar_capas_npc(vecino, d.estilo)
		else:
			for hijo in vecino.get_children():
				if hijo.name != "Sombra":
					capas.append(hijo)
		var lugar = {"accion": "vecino", "id": id, "pos": vecino.position, "radio": 26}
		lugares.append(lugar)
		vecinos[id] = {"nodo": vecino, "capas": capas, "lugar": lugar, "indice": -1, "camino": [], "ocultar": false, "paso_anim": 0.0}
	revisar_rutinas()


func actualizar_vecinos():
	for id in vecinos:
		vecinos[id].indice = -1
	revisar_rutinas()


# ---------------- rutinas de los vecinos ----------------

func es_ancestro(mapa, de):
	# true si "mapa" es "de" o contiene a "de" (por ejemplo granja contiene casa_ishida)
	var actual = de
	while actual != "":
		if actual == mapa:
			return true
		actual = RUTINAS.PADRE.get(actual, "")
	return false


func pasa_por_aqui(id):
	if not RUTINAS.RUTINAS.has(id):
		return false
	if nombre_mapa == "pueblo":
		return true
	for lista in [RUTINAS.RUTINAS, RUTINAS.RUTINAS_FINDE, RUTINAS.RUTINAS_POST]:
		if lista.has(id):
			for fila in lista[id]:
				if fila[1] != "casa" and es_ancestro(nombre_mapa, fila[1]):
					return true
	return es_ancestro(nombre_mapa, RUTINAS.HOGARES[id][0])


func lista_rutina(id):
	# despues del final y los fines de semana algunos vecinos cambian su horario
	if int(Juego.datos.paso) >= HISTORIA.FINAL and RUTINAS.RUTINAS_POST.has(id):
		return RUTINAS.RUTINAS_POST[id]
	if Juego.es_fin_de_semana() and RUTINAS.RUTINAS_FINDE.has(id):
		return RUTINAS.RUTINAS_FINDE[id]
	return RUTINAS.RUTINAS[id]


func indice_rutina(id):
	var lista = lista_rutina(id)
	var h = float(Juego.datos.hora) / 60.0
	var indice = lista.size() - 1
	for i in lista.size():
		if h >= lista[i][0]:
			indice = i
	return indice


func destino_de(id, indice):
	var lista = lista_rutina(id)
	var fila = lista[min(indice, lista.size() - 1)]
	var hogar = RUTINAS.HOGARES[id]
	var h = float(Juego.datos.hora) / 60.0
	if fila[1] == "casa":
		return [hogar[0], Vector2(hogar[1], hogar[2]), true]
	# en los festivales todos se juntan en la plaza por la tarde
	var festival = Juego.festival_hoy()
	if festival.size() > 0 and h >= 17.0 and h < 21.5:
		var lugar = RUTINAS.PLAZA_FESTIVAL[RUTINAS.RUTINAS.keys().find(id) % RUTINAS.PLAZA_FESTIVAL.size()]
		return ["pueblo", Vector2(lugar[0], lugar[1]), false]
	# con lluvia se quedan en su casa (despiertos, en la sala)
	if Juego.datos.clima == "lluvia" and MAPAS_EXTERIORES.has(fila[1]):
		return [hogar[0], Vector2(hogar[3], hogar[4]), false]
	return [fila[1], Vector2(fila[2], fila[3]), false]


func vecino_en_casa(id):
	if not RUTINAS.RUTINAS.has(id):
		return false
	return destino_de(id, indice_rutina(id))[2]


func siguiente_mapa(desde, hacia):
	# sube por los "padres" del destino hasta encontrar una puerta de este mapa
	var puertas = RUTINAS.PUERTAS.get(desde, {})
	var objetivo = hacia
	while objetivo != "":
		if puertas.has(objetivo):
			return objetivo
		objetivo = RUTINAS.PADRE.get(objetivo, "")
	return RUTINAS.PADRE.get(desde, "pueblo")


func puerta_hacia(otro_mapa):
	var siguiente = siguiente_mapa(nombre_mapa, otro_mapa)
	var puertas = RUTINAS.PUERTAS.get(nombre_mapa, {})
	if puertas.has(siguiente):
		var p = puertas[siguiente]
		return Vector2(p[0], p[1])
	return Vector2(ancho / 2.0, alto - 10)


func revisar_rutinas():
	var paso = int(Juego.datos.paso)
	for id in vecinos:
		var v = vecinos[id]
		if paso < int(datos_npc(id).desde):
			v.nodo.visible = false
			continue
		if not RUTINAS.RUTINAS.has(id):
			v.nodo.visible = true
			continue
		var indice = indice_rutina(id)
		var clave = str(indice) + Juego.datos.clima + str(Juego.festival_hoy().size() > 0 and float(Juego.datos.hora) >= 1020.0 and float(Juego.datos.hora) < 1290.0)
		if indice == v.indice and clave == v.get("clave", ""):
			continue
		v["clave"] = clave
		var anterior = v.indice
		v.indice = indice
		var destino = destino_de(id, indice)
		if anterior == -1:
			# recien entramos al mapa: el vecino ya esta en su sitio
			v.camino = []
			if destino[0] == nombre_mapa and not destino[2]:
				v.nodo.position = destino[1]
				v.nodo.visible = true
			else:
				v.nodo.visible = false
			continue
		if destino[0] == nombre_mapa:
			if not v.nodo.visible:
				var origen = destino_de(id, anterior)[0]
				v.nodo.position = puerta_hacia(origen)
				v.nodo.visible = true
			v.camino = ruta_hacia(v.nodo.position, destino[1])
			v.ocultar = destino[2]
		elif v.nodo.visible:
			v.camino = ruta_hacia(v.nodo.position, puerta_hacia(destino[0]))
			v.ocultar = true


func preparar_rutas():
	mapa_rutas = AStarGrid2D.new()
	mapa_rutas.region = Rect2i(0, 0, int(ancho / 8), int(alto / 8))
	mapa_rutas.cell_size = Vector2(8, 8)
	mapa_rutas.offset = Vector2(4, 4)
	mapa_rutas.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	mapa_rutas.update()
	for forma in find_children("*", "CollisionShape2D", true, false):
		if jugador != null and jugador.is_ancestor_of(forma):
			continue
		if not (forma.shape is RectangleShape2D):
			continue
		var tam = forma.shape.size
		var centro = forma.global_position
		var x0 = int(floor((centro.x - tam.x / 2) / 8))
		var y0 = int(floor((centro.y - tam.y / 2) / 8))
		var x1 = int(floor((centro.x + tam.x / 2 - 1) / 8))
		var y1 = int(floor((centro.y + tam.y / 2 - 1) / 8))
		for x in range(x0, x1 + 1):
			for y in range(y0, y1 + 1):
				if mapa_rutas.is_in_boundsv(Vector2i(x, y)):
					mapa_rutas.set_point_solid(Vector2i(x, y), true)


func celda_libre(celda):
	# busca la celda libre mas cercana
	for radio in range(0, 6):
		for x in range(celda.x - radio, celda.x + radio + 1):
			for y in range(celda.y - radio, celda.y + radio + 1):
				var c = Vector2i(x, y)
				if mapa_rutas.is_in_boundsv(c) and not mapa_rutas.is_point_solid(c):
					return c
	return celda


func ruta_hacia(desde, hasta):
	if mapa_rutas == null:
		preparar_rutas()
	var a = celda_libre(Vector2i(int(desde.x / 8), int(desde.y / 8)))
	var b = celda_libre(Vector2i(int(hasta.x / 8), int(hasta.y / 8)))
	var camino = []
	for punto in mapa_rutas.get_point_path(a, b, true):
		camino.append(punto)
	camino.append(hasta)
	return camino


func caminar_vecino(id, delta):
	var v = vecinos[id]
	if not v.nodo.visible:
		return
	v.lugar.pos = v.nodo.position
	if v.camino.size() == 0:
		return
	var meta = v.camino[0]
	var diferencia = meta - v.nodo.position
	var velocidad = 34.0
	if diferencia.length() <= velocidad * delta:
		v.nodo.position = meta
		v.camino.pop_front()
		if v.camino.size() == 0:
			poner_fila(id, 0)
			if v.ocultar:
				v.nodo.visible = false
		return
	v.nodo.position += diferencia.normalized() * velocidad * delta
	var fila = 0
	if abs(diferencia.x) > abs(diferencia.y):
		fila = 3 if diferencia.x > 0 else 2
	elif diferencia.y < 0:
		fila = 1
	v.paso_anim = v.paso_anim + delta * 8.0
	for capa in v.capas:
		capa.frame = fila * 5 + 1 + int(v.paso_anim) % 4


func poner_fila(id, fila):
	for capa in vecinos[id].capas:
		capa.frame = fila * 5


func mirar_a(id):
	if not vecinos.has(id):
		return
	var diferencia = jugador.position - vecinos[id].nodo.position
	var fila = 0
	if abs(diferencia.x) > abs(diferencia.y):
		fila = 3 if diferencia.x > 0 else 2
	elif diferencia.y < 0:
		fila = 1
	poner_fila(id, fila)


func mover_vecinos(delta):
	tiempo_vecinos += delta
	if tiempo_vecinos > 1.0:
		tiempo_vecinos = 0.0
		revisar_rutinas()
	if not Juego.puede_moverse():
		return
	for id in vecinos:
		caminar_vecino(id, delta)
	# los que estan quietos miran a otro lado de vez en cuando
	if randf() < 0.01 and vecinos.size() > 0:
		var ids = vecinos.keys()
		var id = ids[randi() % ids.size()]
		if vecinos[id].camino.size() == 0:
			poner_fila(id, [0, 0, 2, 3][randi() % 4])


# ---------------- vida: mariposas y pajaros ----------------

func crear_vida():
	var colores = [Color(1, 1, 1), Color(1, 0.7, 0.8), Color(0.8, 0.9, 1), Color(1, 1, 0.8)]
	for i in 6:
		var m = Sprite2D.new()
		m.texture = load("res://assets/sprites/objetos/mariposa.png")
		m.hframes = 2
		m.position = Vector2(randf_range(40, ancho - 40), randf_range(60, alto - 40))
		m.z_index = 5
		m.modulate = colores[i % 4]
		add_child(m)
		mariposas.append({"sprite": m, "meta": m.position, "tiempo": 0.0})


func crear_animales():
	var lista = []
	if nombre_mapa == "pueblo":
		lista.append(["perro", Vector2(300, 650), "いぬ", "inu", "Pochi, el perro (いぬ) del pueblo. ¡Mueve la cola y te ladra: わんわん!", "perro"])
	elif nombre_mapa == "colina":
		lista.append(["gato_calle", Vector2(330, 300), "ねこ", "neko", "Un gato (ねこ) toma el sol en la calle. Bosteza: ふわあ…", "gato"])
	elif nombre_mapa == "montana":
		lista.append(["kitsune", Vector2(420, 430), "きつね", "kitsune", "Un zorro (きつね) de la montaña. Te mira con curiosidad: コンコン！", "zorro"])
	for a in lista:
		var s = Sprite2D.new()
		s.texture = load("res://assets/sprites/objetos/" + a[0] + ".png")
		s.hframes = 3
		s.frame = 2
		s.offset = Vector2(0, -s.texture.get_height() / 2.0 + 1)
		s.position = a[1]
		escenario().add_child(s)
		var l = {"accion": "animal", "pos": a[1], "radio": 20, "datos": [a[2], a[3], a[4]], "sonido": a[5]}
		lugares.append(l)
		animales.append({"sprite": s, "casa": a[1], "camino": [], "espera": randf_range(1.0, 4.0), "lugar": l, "paso": 0.0})
	# luciernagas en las noches de verano
	if Juego.estacion() == 1:
		for i in 14:
			var f = Sprite2D.new()
			f.texture = load("res://assets/sprites/objetos/luciernaga.png")
			f.position = Vector2(randf_range(40, ancho - 40), randf_range(80, alto - 40))
			f.z_index = 30
			add_child(f)
			luciernagas.append({"sprite": f, "fase": randf() * 6.0, "meta": f.position})
		animales.append({"sprite": null})


func mover_animales(delta):
	for a in animales:
		if a.sprite == null:
			continue
		a.lugar.pos = a.sprite.position
		if (Juego.datos.clima == "lluvia" and nombre_mapa != "montana") or not Juego.puede_moverse():
			continue
		if a.camino.size() == 0:
			a.sprite.frame = 2
			a.espera -= delta
			if a.espera <= 0:
				a.espera = randf_range(3.0, 8.0)
				var meta = a.casa + Vector2(randf_range(-90, 90), randf_range(-50, 50))
				meta = meta.clamp(Vector2(16, 60), Vector2(ancho - 16, alto - 16))
				a.camino = ruta_hacia(a.sprite.position, meta)
				if a.camino.size() > 40:
					a.camino = []
			continue
		var diferencia = a.camino[0] - a.sprite.position
		var paso = 26.0 * delta
		if diferencia.length() <= paso:
			a.sprite.position = a.camino[0]
			a.camino.remove_at(0)
		else:
			a.sprite.position += diferencia.normalized() * paso
			if abs(diferencia.x) > 0.5:
				a.sprite.flip_h = diferencia.x < 0
		a.paso += delta
		if a.paso > 0.18:
			a.paso = 0.0
			if a.sprite.frame == 0:
				a.sprite.frame = 1
			else:
				a.sprite.frame = 0
	var hora = float(Juego.datos.hora)
	var noche = (hora > 1140 or hora < 270) and Juego.datos.clima == "sol"
	for f in luciernagas:
		f.sprite.visible = noche
		if not noche:
			continue
		f.fase += delta * 2.0
		f.sprite.modulate.a = 0.35 + 0.65 * abs(sin(f.fase))
		var diferencia = f.meta - f.sprite.position
		if diferencia.length() < 2:
			f.meta = f.sprite.position + Vector2(randf_range(-30, 30), randf_range(-20, 20))
		else:
			f.sprite.position += diferencia.normalized() * 8.0 * delta


func mover_vida(delta):
	var hora = float(Juego.datos.hora)
	var de_dia = hora > 420 and hora < 1080 and Juego.datos.clima != "lluvia" and Juego.estacion() != 3
	for m in mariposas:
		m.sprite.visible = de_dia
		if not de_dia:
			continue
		m.tiempo = m.tiempo + delta
		if m.tiempo > 0.12:
			m.tiempo = 0.0
			m.sprite.frame = 1 - m.sprite.frame
		var diferencia = m.meta - m.sprite.position
		if diferencia.length() < 3:
			var nueva = m.sprite.position + Vector2(randf_range(-60, 60), randf_range(-40, 40))
			m.meta = nueva.clamp(Vector2(10, 40), Vector2(ancho - 10, alto - 10))
		else:
			m.sprite.position += diferencia.normalized() * 18.0 * delta
	# de vez en cuando cruza un pajaro
	tiempo_pajaro += delta
	if pajaro == null and tiempo_pajaro > 15.0 and de_dia:
		tiempo_pajaro = 0.0
		pajaro = Sprite2D.new()
		pajaro.texture = load("res://assets/sprites/objetos/pajaro.png")
		pajaro.hframes = 2
		pajaro.z_index = 20
		pajaro.position = jugador.position + Vector2(-200, randf_range(-120, -40))
		add_child(pajaro)
	if pajaro != null:
		pajaro.position += Vector2(70, -8) * delta
		pajaro.frame = int(Time.get_ticks_msec() / 120) % 2
		if pajaro.position.x > jugador.position.x + 220:
			pajaro.queue_free()
			pajaro = null


# ---------------- HUD ----------------

func crear_hud():
	var capa = CanvasLayer.new()
	capa.layer = 5
	add_child(capa)
	capa_hud = capa

	var panel = Juego.crear_panel(Vector2(8, 8), Vector2(326, 30))
	capa.add_child(panel)
	panel_objetivo = panel
	etiqueta_objetivo = Juego.crear_etiqueta("", 16, Color("#4a2e1e"))
	etiqueta_objetivo.position = Vector2(8, 4)
	etiqueta_objetivo.size = Vector2(310, 22)
	panel.add_child(etiqueta_objetivo)

	var reloj = Juego.crear_panel(Vector2(340, 6), Vector2(214, 48))
	capa.add_child(reloj)
	panel_reloj = reloj
	etiqueta_dia = Juego.crear_etiqueta("", 16, Color("#4a2e1e"))
	etiqueta_dia.position = Vector2(8, 2)
	reloj.add_child(etiqueta_dia)
	etiqueta_hora = Juego.crear_etiqueta("", 16, Color("#8b5a3c"))
	etiqueta_hora.position = Vector2(8, 22)
	reloj.add_child(etiqueta_hora)

	var boton_menu = Juego.crear_boton("Menú")
	boton_menu.position = Vector2(560, 6)
	boton_menu.size = Vector2(72, 28)
	boton_menu.focus_mode = Control.FOCUS_NONE
	boton_menu.pressed.connect(abrir_pausa)
	capa.add_child(boton_menu)


	etiqueta_aviso = Juego.crear_etiqueta("", 16)
	etiqueta_aviso.position = Vector2(20, 60)
	etiqueta_aviso.size = Vector2(600, 24)
	etiqueta_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_aviso.add_theme_constant_override("outline_size", 6)
	etiqueta_aviso.add_theme_color_override("font_outline_color", Color("#2b1d4a"))
	etiqueta_aviso.modulate.a = 0.0
	capa.add_child(etiqueta_aviso)


func actualizar_hud():
	var clima = {"sol": "はれ", "lluvia": "あめ", "nieve": "ゆき"}[Juego.datos.clima]
	etiqueta_dia.text = "Día " + str(int(Juego.datos.dia)) + " (" + Juego.DIAS_SEMANA[Juego.dia_semana()] + ") · " + Juego.ESTACIONES_JP[Juego.estacion()] + " · " + clima
	etiqueta_hora.text = Juego.hora_texto() + "    円 " + str(int(Juego.datos.monedas))
	ajustar_letra(etiqueta_dia, 198)
	ajustar_letra(etiqueta_hora, 198)


func ajustar_letra(etiqueta, ancho):
	# usa la letra mas grande que quepa en el ancho
	var fuente = etiqueta.get_theme_font("font")
	for tamano in [16, 14, 12, 11]:
		etiqueta.add_theme_font_size_override("font_size", tamano)
		if fuente.get_string_size(etiqueta.text, HORIZONTAL_ALIGNMENT_LEFT, -1, tamano).x <= ancho:
			return true
	return false


func hay_ventana_abierta():
	for hijo in get_children():
		if hijo is CanvasLayer and hijo.layer >= 20 and hijo.visible:
			return true
	return false


func avisar(texto):
	etiqueta_aviso.text = texto
	var tween = create_tween()
	etiqueta_aviso.modulate.a = 1.0
	tween.tween_interval(2.5)
	tween.tween_property(etiqueta_aviso, "modulate:a", 0.0, 0.8)


func actualizar_objetivo():
	etiqueta_objetivo.text = "Objetivo: " + Juego.texto_objetivo(int(Juego.datos.paso))
	# si no cabe en una linea, el texto baja a dos lineas y el panel crece
	if ajustar_letra(etiqueta_objetivo, 310):
		etiqueta_objetivo.autowrap_mode = TextServer.AUTOWRAP_OFF
		etiqueta_objetivo.size = Vector2(310, 22)
		panel_objetivo.size = Vector2(326, 30)
	else:
		etiqueta_objetivo.add_theme_font_size_override("font_size", 12)
		etiqueta_objetivo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		etiqueta_objetivo.size = Vector2(310, 36)
		panel_objetivo.size = Vector2(326, 44)


# ---------------- luz, estaciones y clima ----------------

# colores del cielo a lo largo del dia: [hora, color]
const COLORES_DEL_DIA = [
	[0.0, Color(0.3, 0.34, 0.6)],
	[5.0, Color(0.32, 0.36, 0.62)],
	[6.0, Color(0.85, 0.7, 0.75)],
	[7.0, Color(1, 1, 1)],
	[16.0, Color(1, 1, 1)],
	[17.0, Color(1.0, 0.88, 0.7)],
	[18.0, Color(0.95, 0.68, 0.55)],
	[19.0, Color(0.58, 0.52, 0.76)],
	[20.0, Color(0.36, 0.38, 0.66)],
	[24.0, Color(0.3, 0.34, 0.6)],
]


func color_de_hora():
	var h = float(Juego.datos.hora) / 60.0
	var color = Color(1, 1, 1)
	for i in range(COLORES_DEL_DIA.size() - 1):
		var a = COLORES_DEL_DIA[i]
		var b = COLORES_DEL_DIA[i + 1]
		if h >= a[0] and h < b[0]:
			color = a[1].lerp(b[1], (h - a[0]) / (b[0] - a[0]))
	if Juego.datos.clima == "lluvia":
		color = color * Color(0.8, 0.82, 0.9)
	if not exterior:
		color = color.lerp(Color(1.0, 0.95, 0.86), 0.65)
	return color


func actualizar_luz():
	luz_mundo.color = color_de_hora()
	var encender = float(Juego.datos.hora) >= 1050 or float(Juego.datos.hora) < 390
	for luz in luces:
		luz.visible = encender


func agregar_luz(x, y, radio = 48.0):
	var luz = PointLight2D.new()
	var gradiente = Gradient.new()
	gradiente.set_color(0, Color(1, 1, 1, 1))
	gradiente.set_color(1, Color(1, 1, 1, 0))
	var textura = GradientTexture2D.new()
	textura.gradient = gradiente
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(1.0, 0.5)
	textura.width = 64
	textura.height = 64
	luz.texture = textura
	luz.texture_scale = radio / 32.0
	luz.color = Color(1.0, 0.85, 0.55)
	luz.energy = 0.9
	luz.position = Vector2(x, y)
	luz.visible = false
	add_child(luz)
	luces.append(luz)


func textura_gota():
	var imagen = Image.create(1, 6, false, Image.FORMAT_RGBA8)
	imagen.fill(Color(0.75, 0.85, 1.0, 0.7))
	return ImageTexture.create_from_image(imagen)


func crear_clima():
	var capa = CanvasLayer.new()
	capa.layer = 3
	add_child(capa)
	var particulas = CPUParticles2D.new()
	particulas.position = Vector2(340, -10)
	particulas.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	particulas.emission_rect_extents = Vector2(360, 4)
	capa.add_child(particulas)
	if nombre_mapa == "montana":
		particulas.texture = load("res://assets/sprites/titulo/petalo.png")
		particulas.color = Color(1, 1, 1, 0.9)
		particulas.amount = 90
		particulas.lifetime = 9.0
		particulas.direction = Vector2(0.3, 1)
		particulas.initial_velocity_min = 15.0
		particulas.initial_velocity_max = 35.0
		particulas.gravity = Vector2(0, 4)
		particulas.scale_amount_min = 1.0
		particulas.scale_amount_max = 2.0
	elif Juego.datos.clima == "lluvia":
		particulas.texture = textura_gota()
		particulas.amount = 160
		particulas.lifetime = 0.8
		particulas.direction = Vector2(-0.15, 1)
		particulas.initial_velocity_min = 380.0
		particulas.initial_velocity_max = 460.0
		particulas.gravity = Vector2(0, 300)
	elif Juego.datos.clima == "nieve":
		particulas.texture = load("res://assets/sprites/titulo/petalo.png")
		particulas.color = Color(1, 1, 1, 0.9)
		particulas.amount = 70
		particulas.lifetime = 9.0
		particulas.direction = Vector2(0.2, 1)
		particulas.initial_velocity_min = 15.0
		particulas.initial_velocity_max = 30.0
		particulas.gravity = Vector2(0, 4)
		particulas.scale_amount_min = 1.0
		particulas.scale_amount_max = 2.0
	elif Juego.estacion() == 2:
		particulas.texture = load("res://assets/sprites/titulo/petalo.png")
		particulas.color = Color(0.95, 0.55, 0.2)
		particulas.amount = 18
		particulas.lifetime = 10.0
		particulas.direction = Vector2(-0.6, 1)
		particulas.initial_velocity_min = 20.0
		particulas.initial_velocity_max = 40.0
		particulas.gravity = Vector2(0, 5)
		particulas.scale_amount_min = 1.5
		particulas.scale_amount_max = 2.5
	else:
		particulas.emitting = false


func color_de_estacion(tipo):
	var e = Juego.estacion()
	if tipo == "suelo":
		return [Color(1, 1, 1), Color(1, 1, 1), Color(1.1, 0.95, 0.78), Color(1.2, 1.22, 1.3)][e]
	if tipo == "sakura":
		return [Color(1, 1, 1), Color(0.55, 1.0, 0.55), Color(1.1, 0.7, 0.35), Color(1.0, 0.95, 1.05)][e]
	return [Color(1, 1, 1), Color(0.9, 1.05, 0.85), Color(1.9, 1.05, 0.4), Color(1.25, 1.3, 1.4)][e]


func poner_ambiente():
	var ruta = ""
	if nombre_mapa == "montana":
		ruta = "res://assets/audio/ambiente/viento.wav"
	elif Juego.datos.clima == "lluvia":
		ruta = "res://assets/audio/ambiente/lluvia.wav"
	elif Juego.estacion() == 3:
		ruta = "res://assets/audio/ambiente/viento.wav"
	elif Juego.es_de_noche():
		ruta = "res://assets/audio/ambiente/grillos.wav"
	elif Juego.estacion() == 1 and exterior:
		ruta = "res://assets/audio/ambiente/cigarras.wav"
	elif nombre_mapa == "granja" or nombre_mapa == "colina":
		ruta = "res://assets/audio/ambiente/rio.wav"
	Juego.ambiente(ruta)


# ---------------- bucle principal ----------------

func animar(_delta):
	pass


func _process(delta):
	tiempo_hud += delta
	if tiempo_hud > 0.5:
		tiempo_hud = 0.0
		actualizar_hud()
		actualizar_luz()
		poner_ambiente()
	animar(delta)
	mover_vecinos(delta)
	if mariposas.size() > 0:
		mover_vida(delta)
	if animales.size() > 0:
		mover_animales(delta)
	capa_hud.visible = not hay_ventana_abierta()

	for control in controles:
		control.visible = Juego.puede_moverse()

	if panel_abierto:
		return
	if capa_pausa.visible and Input.is_action_just_pressed("ui_cancel"):
		cerrar_pausa()
		return

	var lugar = buscar_lugar()
	aviso.visible = lugar != null and Juego.puede_moverse()

	if not Juego.puede_moverse():
		return
	if Input.is_action_just_pressed("ui_cancel"):
		abrir_pausa()
		return
	if Input.is_action_just_pressed("mochila"):
		abrir_mochila()
		return
	if lugar != null and Input.is_action_just_pressed("ui_accept"):
		usar_lugar(lugar)


func buscar_lugar():
	var mejor = null
	var mejor_distancia = 9999.0
	for lugar in lugares:
		if lugar.has("id") and lugar.accion == "vecino" and not vecinos[lugar.id].nodo.visible:
			continue
		var distancia = jugador.position.distance_to(lugar.pos)
		if lugar.has("caja"):
			# para muebles grandes se mide hasta el borde, asi se usan desde cualquier lado
			var punto = jugador.position.clamp(lugar.caja.position, lugar.caja.end)
			distancia = jugador.position.distance_to(punto) + 8
		if distancia < lugar.radio and distancia < mejor_distancia:
			mejor = lugar
			mejor_distancia = distancia
	return mejor


func usar_lugar(lugar):
	match lugar.accion:
		"vecino":
			hablar_con_vecino(lugar.id)
		"letrero":
			var d = lugar.datos
			decir([Juego.linea("Letrero", d.jp, d.romaji, d.es)])
		"salida":
			ir_a(lugar.escena, lugar.destino)
		"animal":
			Juego.sonido(lugar.sonido)
			var d = lugar.datos
			decir([Juego.linea("", d[0], d[1], d[2])])
		"mueble":
			var o = OBJETOS.OBJETOS[lugar.id]
			decir([Juego.linea("", o.jp, o.romaji, "Esto es: " + o.es + ".")])
		_:
			usar_lugar_extra(lugar)


func usar_lugar_extra(_lugar):
	pass


func ir_a(escena, destino):
	Juego.datos.x = destino.x
	Juego.datos.y = destino.y
	Juego.datos.escena = escena
	if escena.ends_with("/konbini.tscn") or (nombre_mapa == "konbini" and escena.contains("/mapas/")):
		Juego.sonido("konbini_puerta")
	elif exterior and escena.contains("/mapas/"):
		pass
	else:
		Juego.sonido("puerta_corrediza")
	Juego.guardar()
	Juego.cambiar_escena(escena)


func decir(lineas):
	dialogo.mostrar(lineas)
	await dialogo.terminado


func narrar(texto):
	await decir([Juego.narrar(texto)])


func guardar_partida():
	Juego.datos.x = jugador.position.x
	Juego.datos.y = jugador.position.y
	Juego.datos.escena = scene_file_path
	Juego.guardar()


func elegir(opciones, pregunta = ""):
	Juego.ocupado = true
	var ventana = preload("res://scripts/elegir.gd").new()
	add_child(ventana)
	ventana.iniciar(opciones, pregunta)
	var indice = await ventana.elegido
	ventana.queue_free()
	Juego.liberar()
	return indice


func elegir_objeto(titulo, tipos):
	Juego.ocupado = true
	var ventana = preload("res://scripts/mochila.gd").new()
	add_child(ventana)
	ventana.iniciar(titulo, tipos)
	var id = await ventana.elegido
	ventana.queue_free()
	Juego.liberar()
	return id


func abrir_tienda(titulo, lista, ropa = []):
	Juego.ocupado = true
	var ventana = preload("res://scripts/tienda.gd").new()
	add_child(ventana)
	ventana.iniciar(titulo, lista, ropa)
	await ventana.cerrado
	ventana.queue_free()
	Juego.liberar()
	actualizar_hud()


func abrir_mochila():
	if not Juego.puede_moverse():
		return
	await elegir_objeto("Tu bolsa", [])


func usar_ventana(script, argumentos):
	Juego.ocupado = true
	var ventana = load(script).new()
	add_child(ventana)
	ventana.callv("iniciar", argumentos)
	var resultado = await ventana.terminado
	ventana.queue_free()
	Juego.liberar()
	actualizar_hud()
	return resultado


# ---------------- vecinos: charla, regalos, historia ----------------

func nombre_de(id):
	if id == "":
		return ""
	if id == "hige":
		return HIGE
	if id == "ekiin" and Juego.amistad_de(id) < 2:
		return "えきいん"
	if id == "kenta" and int(Juego.datos.amistad_kenta) >= 2:
		return HISTORIA.NOMBRES.kenta
	if Juego.amistad_de(id) >= 2:
		if HISTORIA.NOMBRES.has(id):
			return HISTORIA.NOMBRES[id]
		return ROMANCE.NPCS[id].nombre
	return "???"


func convertir(lineas):
	var lista = []
	for l in lineas:
		var jp = l[1].replace("{nombre}", Juego.datos.nombre).replace("{pais}", Juego.datos.pais)
		var romaji = l[2].replace("{nombre}", Juego.datos.nombre).replace("{pais}", Juego.datos.pais)
		var es = l[3].replace("{nombre}", Juego.datos.nombre).replace("{pais}", Juego.datos.pais)
		if l[0] == "":
			lista.append(Juego.narrar(es))
		else:
			lista.append(Juego.linea(nombre_de(l[0]), jp, romaji, es, l[4], l[0]))
	return lista


func ociosas_de(id):
	if id == "kenta" or id == "hige":
		return HISTORIA.OCIOSAS[id]
	return datos_npc(id).ociosas


func hablar_con_vecino(id):
	mirar_a(id)
	var indice = int(Juego.datos.paso) - 3
	if indice >= 0 and indice < HISTORIA.PASOS.size() and HISTORIA.PASOS[indice].npc == id:
		await jugar_paso(HISTORIA.PASOS[indice])
		return
	var evento = evento_pendiente(id)
	if evento != null:
		await jugar_evento(id, evento)
		return
	await charla(id)


func frases_del_momento(id):
	# frases segun el lugar, la lluvia, el fin de semana o el festival
	var extra = []
	if DIALOGOS.LUGAR.has(id) and DIALOGOS.LUGAR[id].has(nombre_mapa):
		extra.append_array(DIALOGOS.LUGAR[id][nombre_mapa])
	if Juego.datos.clima == "lluvia":
		extra.append_array(DIALOGOS.LLUVIA)
	if Juego.es_fin_de_semana():
		extra.append_array(DIALOGOS.FINDE)
	var festival = Juego.festival_hoy()
	if festival.size() > 0:
		extra.append_array(DIALOGOS.FESTIVAL[festival.id])
	var lista = []
	for f in extra:
		lista.append([id, f[0], f[1], f[2], f[3]])
	return lista


func charla(id):
	var lista = ociosas_de(id)
	var del_momento = frases_del_momento(id)
	if del_momento.size() > 0 and randf() < 0.7:
		lista = del_momento
	await decir(convertir([lista[randi() % lista.size()]]))
	if int(Juego.datos.charla_hoy.get(id, -1)) != int(Juego.datos.dia):
		Juego.datos.charla_hoy[id] = int(Juego.datos.dia)
		Juego.sumar_amistad(id, 1)
	if VECINOS.TELEFONOS.has(id) and Juego.amistad_de(id) >= 2 and not Juego.datos.telefonos.has(id):
		Juego.datos.telefonos.append(id)
		await decir(convertir([[id, "でんわ ばんごう、どうぞ。", "denwa bangou, douzo.", "Ten, mi número de teléfono.", "feliz"]]))
		avisar("Nuevo número en tu guía telefónica: " + VECINOS.TELEFONOS[id].nombre)

	var opciones = []
	var acciones = []
	if tiene_regalos():
		opciones.append("Regalar algo")
		acciones.append("regalo")
	if puede_cita(id):
		opciones.append("Invitar a una cita ♥")
		acciones.append("cita")
	if puede_confesar(id):
		opciones.append("Dar el omamori ♥")
		acciones.append("confesion")
	if opciones.size() == 0:
		return
	opciones.append("Adiós")
	var i = await elegir(opciones, nombre_de(id))
	if i >= acciones.size():
		return
	if acciones[i] == "regalo":
		await regalar(id)
	elif acciones[i] == "cita":
		await jugar_cita(id)
	elif acciones[i] == "confesion":
		await confesion(id)


func tiene_regalos():
	for id in Juego.datos.inventario:
		if REGALABLES.has(OBJETOS.OBJETOS[id].tipo):
			return true
	return false


func regalar(id):
	if int(Juego.datos.regalo_hoy.get(id, -1)) == int(Juego.datos.dia):
		var r = VECINOS.REACCIONES.ya
		await decir(convertir([[id, r[0], r[1], r[2], r[3]]]))
		return
	var objeto = await elegir_objeto("¿Qué le regalas?", REGALABLES)
	if objeto == "":
		return
	Juego.quitar(objeto)
	Juego.datos.regalo_hoy[id] = int(Juego.datos.dia)
	var gustos = VECINOS.GUSTOS.get(id, {"encanta": [], "odia": []})
	var tipo = "gusta"
	var puntos = 2
	if gustos.encanta.has(objeto):
		tipo = "encanta"
		puntos = 5
	elif gustos.odia.has(objeto):
		tipo = "odia"
		puntos = -2
	Juego.sumar_amistad(id, puntos)
	var r = VECINOS.REACCIONES[tipo]
	await decir(convertir([[id, r[0], r[1], r[2], r[3]]]))
	if tipo == "encanta":
		avisar("¡A " + nombre_de(id) + " le encantó! ♥")


func leccion_sin_practicar():
	if Juego.datos.lecciones.size() == 0:
		return ""
	var id = Juego.datos.lecciones[Juego.datos.lecciones.size() - 1]
	if int(Juego.datos.practicas.get(id, 0)) >= 1:
		return ""
	return id


func jugar_paso(mision):
	var pendiente = leccion_sin_practicar()
	if mision.leccion != "" and pendiente != "":
		await decir([
			Juego.linea(HIGE, "", "", "¡Espera! Antes de aprender algo nuevo, practica «" + CURSO.LECCIONES[pendiente].titulo + "» al menos una vez.", "normal", "hige"),
			Juego.linea(HIGE, "", "", "Puedes trazar las letras en el escritorio de tu casa, o ir a Menú → Repasar lecciones. Así no se te olvida.", "feliz", "hige"),
		])
		return
	await decir(convertir(mision.antes))
	if mision.leccion != "":
		var termino = await mostrar_leccion(mision.leccion)
		if not termino:
			await decir(convertir([[mision.npc, "", "", "Está bien. Cuando estés listo, vuelve a hablar conmigo y empezamos de nuevo.", "normal"]]))
			return
	var titulo = "¡Practiquemos!"
	if mision.leccion != "":
		titulo = CURSO.LECCIONES[mision.leccion].titulo
	var resultado = await jugar_minijuego(items_de(mision.repaso), mision.rondas, titulo)
	if resultado.abandonado:
		await decir(convertir([[mision.npc, "", "", "Está bien. Cuando estés listo, vuelve a hablar conmigo y empezamos de nuevo.", "normal"]]))
		return
	if resultado.aciertos < mision.minimo:
		await decir(convertir([[mision.npc, "", "", "Casi... Necesitas " + str(mision.minimo) + " aciertos. ¡Inténtalo otra vez cuando quieras!", "normal"]]))
		return
	if mision.leccion != "":
		completar_leccion(mision.leccion)
	Juego.sonido("logro")
	for id in mision.amistad:
		Juego.datos.amistad[id] = max(Juego.amistad_de_mision(id), int(mision.amistad[id]))
	if mision.amistad.has("kenta"):
		Juego.datos.amistad_kenta = Juego.datos.amistad["kenta"]
	await decir(convertir(mision.despues))
	Juego.ganar(100)
	avisar("¡Misión cumplida! +100 円")
	Juego.datos.paso = int(Juego.datos.paso) + 1
	guardar_partida()
	actualizar_objetivo()
	actualizar_vecinos()
	if int(Juego.datos.paso) == HISTORIA.FINAL and not Juego.datos.final_visto:
		Juego.datos.final_visto = true
		Juego.guardar()
		Juego.cambiar_escena("res://escenas/ui/final.tscn")


func items_de(ids):
	var lista = []
	for id in ids:
		lista.append_array(CURSO.LECCIONES[id].items)
	return lista


func mostrar_leccion(id):
	Juego.ocupado = true
	var datos_leccion = CURSO.LECCIONES[id]
	var leccion = preload("res://scripts/leccion.gd").new()
	add_child(leccion)
	leccion.iniciar(datos_leccion.items, datos_leccion.titulo, datos_leccion.tipo)
	await leccion.terminado
	var completada = leccion.completada
	leccion.queue_free()
	Juego.liberar()
	return completada


func jugar_minijuego(lista, rondas, titulo):
	Juego.ocupado = true
	var minijuego = preload("res://scripts/minijuego.gd").new()
	add_child(minijuego)
	minijuego.iniciar(lista, rondas, titulo)
	await minijuego.terminado
	var resultado = {"aciertos": minijuego.aciertos, "correctos": minijuego.correctos, "abandonado": minijuego.abandonado}
	if not minijuego.abandonado:
		Juego.actualizar_srs(minijuego.correctos, minijuego.fallados)
	minijuego.queue_free()
	Juego.liberar()
	return resultado


func aprender(id):
	if Juego.datos.lecciones.has(id):
		return true
	while true:
		var termino = await mostrar_leccion(id)
		if not termino:
			return false
		var resultado = await jugar_minijuego(CURSO.LECCIONES[id].items, 6, CURSO.LECCIONES[id].titulo)
		if resultado.abandonado:
			return false
		if resultado.aciertos >= 4:
			break
		await decir([Juego.linea(HIGE, "", "", "Acertaste " + str(resultado.aciertos) + " de 6. Necesitas 4. Repasemos otra vez, ¡tú puedes!", "normal", "hige")])
	completar_leccion(id)
	avisar("Lección nueva: " + CURSO.LECCIONES[id].titulo)
	return true


func completar_leccion(id):
	if not Juego.datos.lecciones.has(id):
		Juego.datos.lecciones.append(id)
	if not Juego.datos.huerto.has(id):
		Juego.datos.huerto[id] = {"nivel": 0, "repaso": Time.get_unix_time_from_system(), "crecio": ""}
	if has_method("actualizar_plantas"):
		call("actualizar_plantas")


# ---------------- romance ----------------

func evento_pendiente(id):
	if not ROMANCE.EVENTOS.has(id):
		return null
	var lista = ROMANCE.EVENTOS[id]
	for i in lista.size():
		var clave = id + str(i)
		if Juego.datos.eventos.has(clave):
			continue
		var nivel = int(lista[i].nivel)
		if nivel <= 1 or Juego.amistad_de(id) >= nivel:
			return {"clave": clave, "lineas": lista[i].lineas}
		return null
	return null


func jugar_evento(id, evento):
	var juntas = []
	for l in evento.lineas:
		if l.size() == 2 and l[0] == "leccion":
			if juntas.size() > 0:
				await decir(convertir(juntas))
				juntas = []
			await aprender(l[1])
		else:
			juntas.append(l)
	if juntas.size() > 0:
		await decir(convertir(juntas))
	Juego.datos.eventos.append(evento.clave)
	Juego.sumar_amistad(id, 3)
	guardar_partida()


func paso_confesion():
	for i in HISTORIA.PASOS.size():
		if int(HISTORIA.PASOS[i].capitulo) >= 8:
			return i + 3
	return 99


func puede_cita(id):
	if not Juego.es_romance(id) or not ROMANCE.NPCS[id].pareja:
		return false
	if Juego.amistad_de(id) < 5:
		return false
	if Juego.datos.pareja != "" and Juego.datos.pareja != id:
		return false
	if Juego.datos.cita_hoy != "":
		return false
	return int(Juego.datos.corazones.get(id, 0)) < ROMANCE.CITAS[id].size()


func puede_confesar(id):
	if not Juego.es_romance(id) or not ROMANCE.NPCS[id].pareja:
		return false
	if Juego.datos.pareja != "" or not Juego.tiene("omamori"):
		return false
	return int(Juego.datos.corazones.get(id, 0)) >= 3 and int(Juego.datos.paso) >= paso_confesion()


func jugar_cita(id):
	var n = int(Juego.datos.corazones.get(id, 0))
	var cita = ROMANCE.CITAS[id][n]
	avisar("♥ Cita: " + cita.titulo)
	await decir(convertir(cita.antes))
	if cita.leccion != "" and not Juego.datos.lecciones.has(cita.leccion):
		await mostrar_leccion(cita.leccion)
	var resultado = await jugar_minijuego(items_de(cita.repaso), cita.rondas, cita.titulo)
	if resultado.abandonado or resultado.aciertos < cita.minimo:
		await decir(convertir([[id, "…また こんど ね。", "...mata kondo ne.", "...Mejor otro día, ¿sí?", "normal"]]))
		return
	if cita.leccion != "":
		completar_leccion(cita.leccion)
	Juego.datos.corazones[id] = n + 1
	Juego.datos.cita_hoy = id
	Juego.sumar_amistad(id, 5)
	Juego.sonido("logro")
	await decir(convertir(cita.despues))
	avisar("♥ " + str(n + 1) + " de 3 con " + nombre_de(id))
	guardar_partida()


func confesion(id):
	var c = ROMANCE.CONFESION[id]
	var lineas = convertir(c.antes)
	for l in lineas:
		l["sin_ayuda"] = true
	await decir(lineas)
	var bien = true
	for p in c.preguntas:
		var orden = range(p.opciones.size())
		orden.shuffle()
		var textos = []
		for k in orden:
			textos.append(p.opciones[k][0])
		Juego.hablar(p.jp)
		var i = await elegir(textos, p.jp)
		if not p.opciones[orden[i]][1]:
			bien = false
	if not bien:
		await decir(convertir(c.no))
		return
	Juego.quitar("omamori")
	Juego.datos.pareja = id
	Juego.sumar_amistad(id, 10)
	Juego.sonido("logro")
	await decir(convertir(c.si))
	if Juego.datos.final_visto:
		var epilogo = []
		for texto in ROMANCE.FINALES[id].con:
			epilogo.append(Juego.narrar(texto))
		await decir(epilogo)
	guardar_partida()


# ---------------- pausa, diario y repaso ----------------

func crear_pausa():
	capa_pausa = CanvasLayer.new()
	capa_pausa.layer = 15
	capa_pausa.visible = false
	add_child(capa_pausa)
	Juego.crear_fondo_oscuro(capa_pausa).color = Color(0, 0, 0, 0.5)

	var panel = Juego.crear_panel(Vector2(165, 6), Vector2(310, 348))
	capa_pausa.add_child(panel)
	var titulo = Juego.crear_etiqueta("Menú", 24, Color("#4a2e1e"))
	titulo.position = Vector2(0, 4)
	titulo.size = Vector2(310, 30)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(titulo)

	var lista = VBoxContainer.new()
	lista.position = Vector2(35, 38)
	lista.size = Vector2(240, 300)
	lista.add_theme_constant_override("separation", 5)
	panel.add_child(lista)

	boton_seguir = agregar_boton_pausa(lista, "Seguir jugando", cerrar_pausa)
	agregar_boton_pausa(lista, "Bolsa", func():
		cerrar_pausa()
		abrir_mochila()
	)
	agregar_boton_pausa(lista, "Diario", abrir_diario)
	agregar_boton_pausa(lista, "Repasar lecciones", abrir_repaso)
	agregar_boton_pausa(lista, "Mi progreso", abrir_progreso)
	boton_guardar = agregar_boton_pausa(lista, "Guardar partida", abrir_guardado)
	agregar_boton_pausa(lista, "Opciones", abrir_opciones)
	agregar_boton_pausa(lista, "Volver al título", volver_al_titulo)


func agregar_boton_pausa(lista, texto, funcion):
	var boton = Juego.crear_boton(texto, 16)
	boton.custom_minimum_size = Vector2(240, 33)
	boton.pressed.connect(funcion)
	lista.add_child(boton)
	return boton


func crear_controles_tactiles():
	var capa = CanvasLayer.new()
	capa.layer = 12
	add_child(capa)
	var flechas = [
		["flecha_arriba", "ui_up", Vector2(44, 236)],
		["flecha_abajo", "ui_down", Vector2(44, 300)],
		["flecha_izquierda", "ui_left", Vector2(12, 268)],
		["flecha_derecha", "ui_right", Vector2(76, 268)],
	]
	for flecha in flechas:
		var boton = TouchScreenButton.new()
		boton.texture_normal = load("res://assets/sprites/ui/" + flecha[0] + ".png")
		boton.action = flecha[1]
		boton.position = flecha[2]
		boton.passby_press = true
		capa.add_child(boton)
		controles.append(boton)
	var boton_a = TouchScreenButton.new()
	boton_a.texture_normal = load("res://assets/sprites/ui/boton_a.png")
	boton_a.action = "ui_accept"
	boton_a.position = Vector2(570, 280)
	boton_a.scale = Vector2(1.5, 1.5)
	capa.add_child(boton_a)


func abrir_pausa():
	if not Juego.puede_moverse():
		return
	Juego.ocupado = true
	boton_guardar.text = "Guardar partida"
	capa_pausa.visible = true
	boton_seguir.grab_focus()


func cerrar_pausa():
	capa_pausa.visible = false
	get_viewport().gui_release_focus()
	Juego.liberar()


func resumen_huerto():
	var cuenta = [0, 0, 0, 0, 0]
	for id in Juego.datos.huerto:
		var planta = Juego.datos.huerto[id]
		var dias = (Time.get_unix_time_from_system() - float(planta.repaso)) / 86400.0
		if dias >= 2.0:
			cuenta[4] += 1
		else:
			cuenta[int(planta.nivel)] += 1
	return str(Juego.datos.huerto.size()) + " plantas (" + str(cuenta[3]) + " con flor, " + str(cuenta[4]) + " marchitas)"


func abrir_diario():
	panel_abierto = true
	var diario = preload("res://scripts/diario.gd").new()
	capa_pausa.add_child(diario)
	diario.iniciar(self)
	await diario.cerrado
	diario.queue_free()
	panel_abierto = false
	boton_seguir.grab_focus()


func abrir_progreso():
	panel_abierto = true
	var capa = CanvasLayer.new()
	capa.layer = 30
	capa_pausa.add_child(capa)
	Juego.crear_fondo_oscuro(capa)
	var panel = Juego.crear_panel(Vector2(100, 16), Vector2(440, 328))
	capa.add_child(panel)
	Juego.crear_titulo(panel, "Mi progreso", 440)
	var kana = 0
	var palabras = 0
	var kanji = 0
	var n5 = 0
	var n4 = 0
	var total_n4 = 0
	for id in CURSO.ORDEN:
		var leccion = CURSO.LECCIONES[id]
		var es_n4 = leccion.titulo.begins_with("N4")
		if es_n4:
			total_n4 += 1
		if not Juego.datos.lecciones.has(id):
			continue
		if es_n4:
			n4 += 1
		else:
			n5 += 1
		if leccion.tipo == "kana":
			kana += leccion.items.size()
		elif leccion.titulo.begins_with("Kanji"):
			kanji += leccion.items.size()
		else:
			palabras += leccion.items.size()
	var total_n5 = CURSO.ORDEN.size() - total_n4
	var filas = [
		["Letras (hiragana y katakana)", str(kana)],
		["Palabras y frases", str(palabras)],
		["Kanji", str(kanji)],
		["Lecciones N5", str(n5) + " / " + str(total_n5)],
		["Lecciones N4", str(n4) + " / " + str(total_n4)],
		["Palabras para repasar hoy", str(Juego.pendientes_srs().size())],
	]
	for i in filas.size():
		var nombre = Juego.crear_etiqueta(filas[i][0], 16, Color("#4a2e1e"))
		nombre.position = Vector2(30, 52 + i * 28)
		panel.add_child(nombre)
		var valor = Juego.crear_etiqueta(filas[i][1], 16, Color("#8a3a3a"))
		valor.position = Vector2(330, 52 + i * 28)
		panel.add_child(valor)
	# barra del camino a N5
	var barra = ColorRect.new()
	barra.color = Color("#d8c8a8")
	barra.position = Vector2(30, 226)
	barra.size = Vector2(380, 12)
	panel.add_child(barra)
	var lleno = ColorRect.new()
	lleno.color = Color("#5a9a48")
	lleno.position = Vector2(30, 226)
	lleno.size = Vector2(380.0 * n5 / max(1, total_n5), 12)
	panel.add_child(lleno)
	var texto = Juego.crear_etiqueta("Camino al N5: " + str(int(100.0 * n5 / max(1, total_n5))) + "%", 14, Color("#4a2e1e"))
	texto.position = Vector2(30, 240)
	panel.add_child(texto)
	var repaso = Juego.crear_boton("Repaso del día", 16)
	repaso.position = Vector2(60, 280)
	repaso.size = Vector2(150, 32)
	repaso.disabled = Juego.pendientes_srs().size() == 0
	repaso.pressed.connect(func():
		capa.queue_free()
		capa_pausa.visible = false
		await repaso_del_dia()
		panel_abierto = false
	)
	panel.add_child(repaso)
	var volver = Juego.crear_boton("Volver", 16)
	volver.position = Vector2(230, 280)
	volver.size = Vector2(150, 32)
	volver.pressed.connect(func():
		capa.queue_free()
		panel_abierto = false
	)
	panel.add_child(volver)


func buscar_item(kana):
	for id in CURSO.ORDEN:
		for item in CURSO.LECCIONES[id].items:
			if item.kana == kana:
				return item
	return null


func repaso_del_dia():
	# repasa las palabras que fallaste antes
	var items = []
	for kana in Juego.pendientes_srs():
		var item = buscar_item(kana)
		if item != null:
			items.append(item)
	if items.size() == 0:
		await narrar("No hay nada para repasar hoy. ¡Buen trabajo!")
		return
	while items.size() < 4:
		items.append(items[randi() % items.size()])
	var resultado = await jugar_minijuego(items, min(10, items.size() + 2), "Repaso del día")
	if not resultado.abandonado:
		await narrar("Repasaste " + str(resultado.aciertos) + " palabras. Las que fallaste volverán mañana.")


func cocinar_con_hana():
	if Juego.hecho_hoy("cocina"):
		await decir(convertir([["hana", "また あしたね。", "mata ashita ne.", "Nos vemos mañana.", "feliz"]]))
		return
	var i = await elegir(["Cocinar con Hana", "Adiós"], "La cocina de Hana")
	if i != 0:
		return
	if not Juego.datos.lecciones.has("cocina"):
		await decir(convertir([["hana", "いっしょに りょうりしましょう。", "issho ni ryouri shimashou.", "Cocinemos juntos.", "feliz"]]))
		var aprendio = await aprender("cocina")
		if not aprendio:
			return
	var opciones = []
	var recetas = []
	for r in VECINOS.RECETAS:
		if r.get("secreto", false) and int(Juego.datos.paso) < paso_confesion() - 2:
			continue
		opciones.append(r.jp + " (" + r.es + ")")
		recetas.append(r)
	opciones.append("Mejor otro día")
	var cual = await elegir(opciones, "¿Qué cocinamos?")
	if cual >= recetas.size():
		return
	var bien = await usar_ventana("res://scripts/cocina.gd", [recetas[cual]])
	if bien == null:
		return
	Juego.marcar_hoy("cocina")
	if bien:
		Juego.dar(recetas[cual].objeto)
		Juego.sumar_amistad("hana", 2)
		await decir(convertir([["hana", "じょうずね！ もって いって。", "jouzu ne! motte itte.", "¡Qué bien te salió! Llévatelo.", "feliz"]]))
		avisar("Recibiste " + Juego.nombre_objeto(recetas[cual].objeto))
	else:
		await decir(convertir([["hana", "だいじょうぶ。また やりましょう。", "daijoubu. mata yarimashou.", "No pasa nada. Lo intentamos otra vez.", "normal"]]))


func abrir_repaso():
	panel_abierto = true
	var capa = CanvasLayer.new()
	capa.layer = 30
	capa_pausa.add_child(capa)
	Juego.crear_fondo_oscuro(capa)
	var panel = Juego.crear_panel(Vector2(120, 16), Vector2(400, 328))
	capa.add_child(panel)
	Juego.crear_titulo(panel, "Repasar lecciones", 400)
	var desliza = ScrollContainer.new()
	desliza.position = Vector2(20, 46)
	desliza.size = Vector2(360, 230)
	panel.add_child(desliza)
	var lista = VBoxContainer.new()
	lista.custom_minimum_size = Vector2(340, 0)
	lista.add_theme_constant_override("separation", 6)
	desliza.add_child(lista)
	if Juego.datos.lecciones.size() == 0:
		lista.add_child(Juego.crear_etiqueta("Todavía no hay lecciones.", 16, Color("#4a2e1e")))
	var primero = null
	for id in CURSO.ORDEN:
		if Juego.datos.lecciones.has(id):
			var boton = Juego.crear_boton(CURSO.LECCIONES[id].titulo, 16)
			boton.custom_minimum_size = Vector2(340, 32)
			boton.pressed.connect(func():
				capa.visible = false
				capa_pausa.visible = false
				var termino = await mostrar_leccion(id)
				var resultado = {"aciertos": 0}
				if termino:
					resultado = await jugar_minijuego(CURSO.LECCIONES[id].items, 8, CURSO.LECCIONES[id].titulo)
				if resultado.aciertos >= 5:
					Juego.datos.practicas[id] = int(Juego.datos.practicas.get(id, 0)) + 1
				capa.queue_free()
				panel_abierto = false
			)
			lista.add_child(boton)
			if primero == null:
				primero = boton
	var volver = Juego.crear_boton("Volver", 18)
	volver.position = Vector2(140, 286)
	volver.size = Vector2(120, 32)
	volver.pressed.connect(func():
		capa.queue_free()
		panel_abierto = false
		boton_seguir.grab_focus()
	)
	panel.add_child(volver)
	if primero != null:
		primero.grab_focus()
	else:
		volver.grab_focus()


func abrir_guardado():
	var ranuras = preload("res://scripts/panel_ranuras.gd").new()
	capa_pausa.add_child(ranuras)
	ranuras.iniciar("guardar")
	panel_abierto = true
	ranuras.cerrado.connect(func():
		panel_abierto = false
		ranuras.queue_free()
		boton_seguir.grab_focus()
	)
	ranuras.elegida.connect(func(numero):
		Juego.ranura_actual = numero
		guardar_partida()
		panel_abierto = false
		ranuras.queue_free()
		boton_guardar.text = "¡Guardado en ranura " + str(numero) + "!"
		boton_seguir.grab_focus()
	)


func abrir_opciones():
	var opciones = preload("res://scripts/panel_opciones.gd").new()
	capa_pausa.add_child(opciones)
	panel_abierto = true
	opciones.cerrado.connect(func():
		panel_abierto = false
		opciones.queue_free()
		boton_seguir.grab_focus()
	)


func volver_al_titulo():
	guardar_partida()
	capa_pausa.visible = false
	Juego.reloj_activo = false
	Juego.ambiente("")
	Juego.cambiar_escena("res://escenas/ui/titulo.tscn")
