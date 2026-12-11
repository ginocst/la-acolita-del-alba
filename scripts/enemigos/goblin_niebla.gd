extends Enemigo
## Goblin de niebla: criatura pequeña que patrulla y embiste al ver a Slania.
## Función en el juego: presión por cantidad; enseña el uso del bastón.

@export var velocidad_patrulla: float = 26.0
@export var velocidad_carga: float = 60.0
## Distancia horizontal a la que detecta a Slania.
@export var distancia_vision: float = 80.0
## Dirección inicial: -1 izquierda, 1 derecha.
@export_range(-1, 1, 2) var direccion: int = -1

var _espera_giro: float = 0.0

@onready var sensor_borde: RayCast2D = $SensorBorde


func _comportamiento(delta: float) -> void:
	_espera_giro -= delta
	if esta_aturdido():
		velocity.x = move_toward(velocity.x, 0.0, 400.0 * delta)
		_animar(&"aturdido")
		return

	var velocidad := velocidad_patrulla
	var jugador := _jugador()
	if jugador and jugador.esta_viva():
		var distancia := jugador.global_position - global_position
		if absf(distancia.x) < distancia_vision and absf(distancia.y) < 28.0:
			direccion = 1 if distancia.x > 0.0 else -1
			velocidad = velocidad_carga

	sensor_borde.position.x = 7.0 * direccion
	var hay_borde := is_on_floor() and not sensor_borde.is_colliding()
	if is_on_floor() and (is_on_wall() or hay_borde) and _espera_giro <= 0.0:
		if velocidad == velocidad_carga:
			velocidad = 0.0          # no se lanza al vacío persiguiendo a Slania
		else:
			direccion *= -1
			_espera_giro = 0.3
	velocity.x = direccion * velocidad
	sprite.flip_h = direccion < 0
	sprite.speed_scale = 1.8 if velocidad == velocidad_carga else 1.0
	_animar(&"caminar" if velocidad > 0.0 else &"aturdido")


func _aplicar_danio(danio: int) -> void:
	super(danio)
	if not _muerto:
		_animar(&"danio")


func _animar(animacion: StringName) -> void:
	if sprite.animation != animacion and not (sprite.animation == &"danio" and _retroceso > 0.0):
		sprite.play(animacion)
