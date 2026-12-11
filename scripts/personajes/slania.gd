class_name Slania
extends CharacterBody2D
## Protagonista: Slania Albaluz, la Portadora del Alba.
##
## Movimiento (izquierda, derecha, salto de altura variable), golpe de bastón, destello de
## luz con gasto de aceite, daño, muerte y animaciones.

signal vida_cambiada(vida: int, vida_maxima: int)
signal aceite_cambiado(aceite: float)
signal murio

enum Estado { NORMAL, ATACANDO, DESTELLO, HERIDA, MUERTA, VICTORIA }

const EFECTO_DESTELLO: PackedScene = preload("res://escenas/efectos/destello.tscn")

@export_group("Movimiento horizontal")
## Velocidad máxima al correr, en píxeles por segundo.
@export var velocidad_maxima: float = 90.0
## Qué tan rápido alcanza la velocidad máxima.
@export var aceleracion: float = 800.0
## Qué tan rápido se detiene al soltar la dirección.
@export var friccion: float = 1000.0

@export_group("Salto")
## Impulso vertical inicial (con estos valores sube unos 47 px, casi 3 tiles).
@export var fuerza_salto: float = 260.0
@export var gravedad: float = 720.0
@export var velocidad_caida_maxima: float = 300.0
## Al soltar el salto durante la subida, la velocidad se multiplica por este factor.
@export_range(0.0, 1.0) var corte_salto: float = 0.5
## Margen para saltar justo después de dejar una plataforma.
@export var tiempo_coyote: float = 0.08
## Margen para registrar el salto si se presiona un poco antes de tocar el suelo.
@export var tiempo_buffer_salto: float = 0.1

@export_group("Vida")
## Corazones.
@export var vida_maxima: int = 5
## Segundos sin recibir daño después de un golpe.
@export var tiempo_invulnerable: float = 1.2
## Impulso que recibe Slania al ser golpeada.
@export var retroceso: Vector2 = Vector2(110.0, -140.0)

@export_group("Golpe de bastón")
@export var danio_baston: int = 1
## Duración total del ataque, en segundos.
@export var duracion_ataque: float = 0.28
## Ventana (en segundos desde el inicio) en la que el bastón hace daño.
@export var ventana_golpe: Vector2 = Vector2(0.04, 0.22)

@export_group("Destello de luz")
## Fracción de la barra de aceite que gasta cada destello (0.25 = un cuarto).
@export_range(0.0, 1.0) var costo_destello: float = 0.25
## Radio en píxeles en el que el destello afecta a los enemigos.
@export var radio_destello: float = 60.0
## Radio en el que el destello revela plataformas ocultas.
@export var radio_revelar: float = 90.0
@export var duracion_destello: float = 0.35

@export_group("Reaparición")
## Si Slania cae por debajo de esta altura (en un foso), pierde un corazón y vuelve
## al último farol. El nivel lo ajusta automáticamente según su tamaño.
@export var limite_caida_y: float = 400.0

var vida: int
var aceite: float = 1.0
var estado: Estado = Estado.NORMAL
var mirando_derecha: bool = true

var _contador_coyote: float = 0.0
var _contador_buffer: float = 0.0
var _tiempo_estado: float = 0.0
var _invulnerable: float = 0.0
var _destello_lanzado: bool = false
var _golpeados: Array[Node] = []
var _estaba_en_suelo: bool = true
var _punto_reaparicion: Vector2

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox_baston: Area2D = $HitboxBaston
@onready var forma_baston: CollisionShape2D = $HitboxBaston/CollisionShape2D
@onready var hurtbox: Area2D = $Hurtbox
@onready var luz_lampara: PointLight2D = $LuzLampara


func _ready() -> void:
	add_to_group("jugador")
	vida = vida_maxima
	if EstadoJuego.hay_punto_control:
		global_position = EstadoJuego.punto_control
	_punto_reaparicion = global_position
	_orientar(true)


func _physics_process(delta: float) -> void:
	_tiempo_estado += delta
	_actualizar_invulnerabilidad(delta)
	_aplicar_gravedad(delta)

	match estado:
		Estado.NORMAL:
			_procesar_salto(delta)
			_procesar_movimiento_horizontal(delta)
			_procesar_acciones()
		Estado.ATACANDO:
			_procesar_ataque(delta)
		Estado.DESTELLO:
			_frenar(delta)
			if not _destello_lanzado and _tiempo_estado >= 0.08:
				_lanzar_destello()
			if _tiempo_estado >= duracion_destello:
				_cambiar_estado(Estado.NORMAL)
		Estado.HERIDA:
			if _tiempo_estado >= 0.35:
				_cambiar_estado(Estado.NORMAL)
		Estado.MUERTA, Estado.VICTORIA:
			_frenar(delta)

	move_and_slide()
	_detectar_aterrizaje()
	_comprobar_contacto_enemigos()
	_comprobar_caida()
	_actualizar_animacion()


# ------------------------------------------------------------------ movimiento

func _aplicar_gravedad(delta: float) -> void:
	if not is_on_floor():
		velocity.y = minf(velocity.y + gravedad * delta, velocidad_caida_maxima)


func _procesar_salto(delta: float) -> void:
	if is_on_floor():
		_contador_coyote = tiempo_coyote
	else:
		_contador_coyote -= delta

	if Input.is_action_just_pressed("saltar"):
		_contador_buffer = tiempo_buffer_salto
	else:
		_contador_buffer -= delta

	if _contador_buffer > 0.0 and _contador_coyote > 0.0:
		velocity.y = -fuerza_salto
		_contador_buffer = 0.0
		_contador_coyote = 0.0
		Sonido.reproducir("salto", -4.0)

	# Altura variable: soltar el botón corta el salto.
	if Input.is_action_just_released("saltar") and velocity.y < 0.0:
		velocity.y *= corte_salto


func _procesar_movimiento_horizontal(delta: float) -> void:
	var direccion: float = Input.get_axis("mover_izquierda", "mover_derecha")
	if not is_zero_approx(direccion):
		velocity.x = move_toward(velocity.x, direccion * velocidad_maxima, aceleracion * delta)
		_orientar(direccion > 0.0)
	else:
		_frenar(delta)


func _frenar(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, friccion * delta)


func _orientar(derecha: bool) -> void:
	mirando_derecha = derecha
	var lado: float = 1.0 if derecha else -1.0
	sprite.flip_h = not derecha
	# El bastón ocupa el lado izquierdo del sprite: se compensa para que el cuerpo
	# quede centrado sobre la colisión en ambas direcciones.
	sprite.offset.x = -2.0 * lado
	forma_baston.position.x = 19.0 * lado
	luz_lampara.position.x = 8.0 * lado


func _detectar_aterrizaje() -> void:
	var en_suelo := is_on_floor()
	if en_suelo and not _estaba_en_suelo and estado != Estado.MUERTA:
		Sonido.reproducir("aterrizar", -10.0)
	_estaba_en_suelo = en_suelo


# ------------------------------------------------------------------ acciones

func _procesar_acciones() -> void:
	if Input.is_action_just_pressed("atacar"):
		_cambiar_estado(Estado.ATACANDO)
		_golpeados.clear()
		Sonido.reproducir("golpe_baston", -3.0)
	elif Input.is_action_just_pressed("destello"):
		if aceite + 0.001 >= costo_destello:
			_cambiar_estado(Estado.DESTELLO)
			_destello_lanzado = false
		else:
			Sonido.reproducir("sin_aceite")


func _procesar_ataque(delta: float) -> void:
	# En el aire se conserva el impulso; en el suelo Slania se planta para golpear.
	if is_on_floor():
		_frenar(delta)
	if _tiempo_estado >= ventana_golpe.x and _tiempo_estado <= ventana_golpe.y:
		for area in hitbox_baston.get_overlapping_areas():
			var objetivo: Node = area if area.has_method("recibir_golpe") else area.get_parent()
			if objetivo in _golpeados or not objetivo.has_method("recibir_golpe"):
				continue
			_golpeados.append(objetivo)
			objetivo.recibir_golpe(danio_baston, global_position)
	if _tiempo_estado >= duracion_ataque:
		_cambiar_estado(Estado.NORMAL)


func _lanzar_destello() -> void:
	_destello_lanzado = true
	_cambiar_aceite(aceite - costo_destello)
	Sonido.reproducir("destello")
	var centro: Vector2 = global_position + Vector2(10.0 if mirando_derecha else -10.0, -14.0)
	var efecto: Node2D = EFECTO_DESTELLO.instantiate()
	get_parent().add_child(efecto)
	efecto.global_position = centro
	for enemigo in get_tree().get_nodes_in_group("enemigos"):
		if enemigo.global_position.distance_to(centro) <= radio_destello:
			enemigo.recibir_luz(centro)
	for objeto in get_tree().get_nodes_in_group("revelable_por_luz"):
		if objeto.global_position.distance_to(centro) <= radio_revelar:
			objeto.revelar()


# ------------------------------------------------------------------ vida

func recibir_danio(cantidad: int, desde: Vector2) -> void:
	if estado == Estado.MUERTA or estado == Estado.VICTORIA or _invulnerable > 0.0:
		return
	_cambiar_vida(vida - cantidad)
	Sonido.reproducir("danio")
	_sacudir_camara()
	if vida <= 0:
		_morir()
		return
	_invulnerable = tiempo_invulnerable
	var lado: float = signf(global_position.x - desde.x)
	if lado == 0.0:
		lado = -1.0 if mirando_derecha else 1.0
	velocity = Vector2(retroceso.x * lado, retroceso.y)
	_cambiar_estado(Estado.HERIDA)


func recargar_aceite(cantidad: float) -> void:
	_cambiar_aceite(aceite + cantidad)


func establecer_punto_reaparicion(posicion: Vector2) -> void:
	_punto_reaparicion = posicion


func celebrar() -> void:
	_cambiar_estado(Estado.VICTORIA)
	_invulnerable = 0.0
	sprite.visible = true


func esta_viva() -> bool:
	return estado != Estado.MUERTA


func _morir() -> void:
	_cambiar_estado(Estado.MUERTA)
	_invulnerable = 0.0
	sprite.visible = true
	velocity.x = 0.0
	Sonido.reproducir("muerte")
	murio.emit()


func _comprobar_contacto_enemigos() -> void:
	if _invulnerable > 0.0 or estado == Estado.MUERTA or estado == Estado.VICTORIA:
		return
	for area in hurtbox.get_overlapping_areas():
		var enemigo := area.get_parent() as Enemigo
		if enemigo == null or not enemigo.puede_danar():
			continue
		recibir_danio(enemigo.danio_contacto, area.global_position)
		return


func _comprobar_caida() -> void:
	if global_position.y <= limite_caida_y or estado == Estado.MUERTA:
		return
	_cambiar_vida(vida - 1)
	Sonido.reproducir("danio")
	if vida <= 0:
		velocity = Vector2.ZERO
		_morir()
		return
	global_position = _punto_reaparicion
	velocity = Vector2.ZERO
	_invulnerable = tiempo_invulnerable
	_cambiar_estado(Estado.NORMAL)
	var camara := get_node_or_null("Camera2D") as Camera2D
	if camara:
		camara.reset_smoothing()


func _actualizar_invulnerabilidad(delta: float) -> void:
	if _invulnerable <= 0.0:
		return
	_invulnerable -= delta
	# Parpadeo: visible/invisible cada 0.08 s.
	sprite.visible = _invulnerable <= 0.0 or int(_invulnerable / 0.08) % 2 == 0


func _cambiar_vida(valor: int) -> void:
	vida = clampi(valor, 0, vida_maxima)
	vida_cambiada.emit(vida, vida_maxima)


func _cambiar_aceite(valor: float) -> void:
	aceite = clampf(valor, 0.0, 1.0)
	aceite_cambiado.emit(aceite)


func _sacudir_camara() -> void:
	var camara := get_node_or_null("Camera2D") as Camera2D
	if camara == null:
		return
	var tween := create_tween()
	for i in 4:
		tween.tween_property(camara, "offset", Vector2(randf_range(-3, 3), randf_range(-3, 3)) + Vector2(0, -20), 0.03)
	tween.tween_property(camara, "offset", Vector2(0, -20), 0.03)


# ------------------------------------------------------------------ animación

func _cambiar_estado(nuevo: Estado) -> void:
	estado = nuevo
	_tiempo_estado = 0.0


func _actualizar_animacion() -> void:
	var animacion: StringName
	match estado:
		Estado.ATACANDO:
			animacion = &"atacar"
		Estado.DESTELLO:
			animacion = &"destello"
		Estado.HERIDA:
			animacion = &"danio"
		Estado.MUERTA:
			animacion = &"muerte"
		_:
			if not is_on_floor():
				animacion = &"saltar" if velocity.y < 0.0 else &"caer"
			elif absf(velocity.x) > 8.0:
				animacion = &"correr"
			else:
				animacion = &"reposo"
	if sprite.animation != animacion:
		sprite.play(animacion)
	# La lámpara brilla más mientras se lanza el destello.
	luz_lampara.energy = 1.6 if estado == Estado.DESTELLO else 0.9
