extends CharacterBody2D

const CUADROS_CAMINAR = [1, 2, 3, 4]

var velocidad = 75.0
var aceleracion = 900.0
var direccion = 0
var paso = 0
var tiempo_paso = 0.0
var capas = []
var tiempo_pisada = 0.0


func _ready():
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var forma = CollisionShape2D.new()
	var rectangulo = RectangleShape2D.new()
	rectangulo.size = Vector2(10, 6)
	forma.shape = rectangulo
	forma.position = Vector2(0, -3)
	add_child(forma)

	var sombra = Sprite2D.new()
	sombra.texture = load("res://assets/sprites/personajes/sombra.png")
	sombra.position = Vector2(0, -1)
	add_child(sombra)

	capas = Juego.agregar_capas_jugador(self, Juego.datos)
	poner_cuadro(0)


func poner_cuadro(cuadro):
	for capa in capas:
		capa.frame = direccion * 5 + cuadro


func _physics_process(delta):
	var entrada = Vector2.ZERO
	if Juego.puede_moverse():
		entrada = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

	velocity = velocity.move_toward(entrada * velocidad, aceleracion * delta)
	move_and_slide()

	if entrada.length() < 0.1:
		paso = 0
		tiempo_paso = 0.0
		poner_cuadro(0)
		return

	if abs(entrada.x) > abs(entrada.y):
		if entrada.x < 0:
			direccion = 2
		else:
			direccion = 3
	else:
		if entrada.y < 0:
			direccion = 1
		else:
			direccion = 0

	tiempo_pisada += delta
	if tiempo_pisada > 0.3:
		tiempo_pisada = 0.0
		Juego.paso()

	tiempo_paso += delta
	if tiempo_paso > 0.12:
		tiempo_paso = 0.0
		paso = (paso + 1) % 4
	poner_cuadro(CUADROS_CAMINAR[paso])


func actualizar_ropa():
	for capa in capas:
		capa.queue_free()
	capas = Juego.agregar_capas_jugador(self, Juego.datos)
	poner_cuadro(0)
