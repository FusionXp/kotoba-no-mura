extends "res://scripts/ventana_base.gd"

var receta
var indice = 0
var errores = 0
var correcta = ""


func iniciar(nueva_receta):
	receta = nueva_receta
	armar("Cocina con Hana  ·  " + receta.jp, Color(0.36, 0.22, 0.14, 0.97))
	boton_salir.pressed.connect(func(): terminado.emit(null))
	var plato = TextureRect.new()
	plato.texture = Juego.icono(receta.objeto)
	plato.position = Vector2(296, 36)
	plato.size = Vector2(48, 48)
	plato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plato.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(plato)
	etiqueta_grande.position.y = 90
	etiqueta_grande.add_theme_font_size_override("font_size", 30)
	mostrar_paso()


func mostrar_paso():
	var p = receta.pasos[indice]
	etiqueta_grande.text = p[0]
	Juego.hablar(p[0])
	etiqueta_texto.text = "Paso " + str(indice + 1) + " de " + str(receta.pasos.size()) + ". Lee la receta: ¿qué hay que hacer?"
	correcta = p[1]
	var opciones = mezclar(p[1], p[2])
	poner_opciones(opciones, func(i): responder(opciones[i]))


func responder(texto):
	limpiar_opciones()
	if texto == correcta:
		Juego.sonido("correcto")
		etiqueta_texto.text = "¡Bien! " + receta.pasos[indice][0] + " = " + correcta
	else:
		errores += 1
		Juego.sonido("error")
		etiqueta_texto.text = "¡Uy! Decía: " + correcta
	await esperar(1.4)
	indice += 1
	if indice < receta.pasos.size():
		mostrar_paso()
		return
	var bien = errores <= 1
	etiqueta_grande.text = receta.jp + (" ¡できた！" if bien else " …")
	etiqueta_texto.text = "¡Te quedó delicioso!" if bien else "Se quemó un poquito... Inténtalo otro día."
	await esperar(1.8)
	terminado.emit(bien)
