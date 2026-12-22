extends "res://scripts/ventana_base.gd"

var cuento
var linea = 0
var pregunta = 0
var aciertos = 0
var mostrar_es = false


func iniciar(nuevo_cuento):
	cuento = nuevo_cuento
	armar("Biblioteca  ·  " + cuento.titulo, Color(0.95, 0.9, 0.8, 0.98))
	etiqueta_titulo.add_theme_color_override("font_color", Color("#4a2e1e"))
	etiqueta_texto.add_theme_color_override("font_color", Color("#6b4a2f"))
	etiqueta_grande.add_theme_font_size_override("font_size", 28)
	boton_salir.pressed.connect(func(): terminado.emit(aciertos))
	mostrar_es = Juego.ayuda_nivel("") < 2
	mostrar_linea()


func mostrar_linea():
	var l = cuento.lineas[linea]
	etiqueta_grande.text = l[0]
	Juego.hablar(l[0])
	etiqueta_texto.text = l[1] if mostrar_es else "(Pulsa «Traducción» si no entiendes)"
	poner_opciones(["Siguiente  →", "Traducción", "Escuchar otra vez"], func(i):
		if i == 0:
			siguiente()
		elif i == 1:
			etiqueta_texto.text = l[1]
		else:
			Juego.hablar(l[0])
	)


func siguiente():
	linea += 1
	if linea < cuento.lineas.size():
		mostrar_linea()
	else:
		mostrar_pregunta()


func mostrar_pregunta():
	var p = cuento.preguntas[pregunta]
	etiqueta_grande.text = p[0]
	Juego.hablar(p[0])
	etiqueta_texto.text = "Pregunta " + str(pregunta + 1) + " de " + str(cuento.preguntas.size())
	var opciones = p[1].duplicate()
	opciones.shuffle()
	var textos = []
	for o in opciones:
		textos.append(o[0])
	poner_opciones(textos, func(i): responder(opciones[i][1], p))


func responder(bien, p):
	limpiar_opciones()
	if bien:
		aciertos += 1
		Juego.sonido("correcto")
		etiqueta_texto.text = "¡Correcto!"
	else:
		Juego.sonido("error")
		for o in p[1]:
			if o[1]:
				etiqueta_texto.text = "La respuesta era: " + o[0]
	await esperar(1.4)
	pregunta += 1
	if pregunta < cuento.preguntas.size():
		mostrar_pregunta()
	else:
		etiqueta_grande.text = "おわり"
		etiqueta_texto.text = "Respondiste bien " + str(aciertos) + " de " + str(cuento.preguntas.size()) + "."
		await esperar(1.8)
		terminado.emit(aciertos)
