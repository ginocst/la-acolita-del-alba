extends Enemigo
## Espectro: recuerdo olvidado hecho sombra. Flota, atraviesa paredes y persigue a
## Slania cuando se acerca. El bastón solo lo empuja: únicamente muere con la luz.

@export var velocidad: float = 30.0
## Distancia a la que empieza a perseguir.
@export var radio_deteccion: float = 90.0
## No se aleja más que esto de su punto de origen.
@export var distancia_maxima: float = 150.0

var _origen: Vector2
var _tiempo: float = 0.0


func _ready() -> void:
	super()
	_origen = global_position


func _comportamiento(delta: float) -> void:
	_tiempo += delta
	if esta_aturdido():
		velocity = velocity.move_toward(Vector2.ZERO, 200.0 * delta)
		sprite.modulate.a = 0.4
		return

	var objetivo := _origen + Vector2(0.0, sin(_tiempo * 2.0) * 5.0)
	var jugador := _jugador()
	if jugador and jugador.esta_viva():
		var cerca := jugador.global_position.distance_to(global_position) < radio_deteccion
		var dentro := jugador.global_position.distance_to(_origen) < distancia_maxima
		if cerca and dentro:
			objetivo = jugador.global_position + Vector2(0.0, -14.0)
	var hacia := objetivo - global_position
	var deseada := hacia.limit_length(1.0) * velocidad if hacia.length() > 2.0 else Vector2.ZERO
	velocity = velocity.move_toward(deseada, 120.0 * delta)
	if absf(velocity.x) > 2.0:
		sprite.flip_h = velocity.x < 0.0
	sprite.modulate.a = 0.75 + 0.2 * sin(_tiempo * 3.0)


func _morir() -> void:
	Sonido.reproducir("espectro_disipado")
	super()
