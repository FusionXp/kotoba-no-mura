extends "res://scripts/ventana_base.gd"

const PRODUCTOS = ["onigiri", "pan", "leche", "te", "dango", "chocolate", "ichigo", "ringo", "mikan", "tamago"]
const UNO = ["", "いち", "に", "さん", "よん", "ご", "ろく", "なな", "はち", "きゅう"]
const CIEN = ["", "ひゃく", "にひゃく", "さんびゃく", "よんひゃく", "ごひゃく", "ろっぴゃく", "ななひゃく", "はっぴゃく", "きゅうひゃく"]
const MIL = ["", "せん", "にせん", "さんぜん", "よんせん", "ごせん", "ろくせん", "ななせん", "はっせん", "きゅうせん"]
const CLIENTES = 6

var cliente = 0
var ganado = 0
var correcta = ""


func iniciar():
	armar("Caja del konbini  ·  レジ", Color(0.2, 0.42, 0.32, 0.97))
	boton_salir.pressed.connect(func(): terminado.emit(-1))
	nuevo_cliente()


func leer(n):
	var texto = MIL[n / 1000] + CIEN[(n / 100) % 10]
	var dieces = (n / 10) % 10
	if dieces > 0:
		texto += ("" if dieces == 1 else UNO[dieces]) + "じゅう"
	texto += UNO[n % 10]
	return texto


func nuevo_cliente():
	cliente += 1
	var total = 0
	var lista = ""
	for k in randi_range(1, 3):
		var id = PRODUCTOS[randi() % PRODUCTOS.size()]
		var precio = int(Juego.OBJETOS.OBJETOS[id].precio)
		total += precio
		lista += Juego.OBJETOS.OBJETOS[id].jp + " " + str(precio) + "円   "
	var otras = [str(total + 100) + " 円", str(max(10, total - 10)) + " 円"]
	if cliente % 2 == 1:
		etiqueta_grande.text = leer(total) + " えん"
		etiqueta_texto.text = "Cliente " + str(cliente) + " de " + str(CLIENTES) + ":  " + lista + "\nEl total está escrito en japonés. ¿Cuánto es?"
		correcta = str(total) + " 円"
		var opciones = mezclar(correcta, otras)
		poner_opciones(opciones, func(i): responder(opciones[i]))
	else:
		etiqueta_grande.text = str(total) + " 円"
		etiqueta_texto.text = "Cliente " + str(cliente) + " de " + str(CLIENTES) + ":  " + lista + "\nDile el total al cliente en japonés."
		correcta = leer(total) + " えん"
		var opciones = mezclar(correcta, [leer(total + 100) + " えん", leer(max(10, total - 10)) + " えん"])
		poner_opciones(opciones, func(i): responder(opciones[i]))
	Juego.hablar("いらっしゃいませ")


func responder(texto):
	limpiar_opciones()
	if texto == correcta:
		ganado += 25
		Juego.sonido("monedas")
		etiqueta_texto.text = "¡Correcto! ありがとうございました。"
	else:
		Juego.sonido("error")
		etiqueta_texto.text = "Era: " + correcta
	Juego.hablar(correcta.replace(" 円", "えん"))
	await esperar(1.5)
	if cliente < CLIENTES:
		nuevo_cliente()
	else:
		etiqueta_grande.text = "おつかれさま！"
		etiqueta_texto.text = "Terminó tu turno. Ganaste " + str(ganado) + " 円."
		await esperar(1.8)
		terminado.emit(ganado)
