extends Enemigo
## Acólito de la Sombra: seguidor encapuchado de Morvain que lanza orbes oscuros.
## Función en el juego: ataque a distancia; obliga a esquivar.
## Es una criatura de la Sombra: el destello lo aturde y además lo daña.

const ORBE: PackedScene = preload("res://escenas/enemigos/orbe_oscuro.tscn")

## Distancia a la que empieza a disparar.
@export var distancia_ataque: float = 150.0
## Segundos entre disparos.
@export var intervalo_disparo: float = 2.4
@export var velocidad_orbe: float = 70.0

var _espera: float = 1.0
var _lanzando: float = 0.0
var _orbe_pendiente: bool = false
var _objetivo: Vector2


func _comportamiento(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 300.0 * delta)
	if esta_aturdido():
		sprite.play(&"quieto")
		sprite.speed_scale = 0.0
		return
	sprite.speed_scale = 1.0

	var jugador := _jugador()
	if jugador and jugador.esta_viva():
		var distancia := jugador.global_position - global_position
		sprite.flip_h = distancia.x < 0.0
		if absf(distancia.x) < distancia_ataque and absf(distancia.y) < 90.0:
			_espera -= delta
			if _espera <= 0.0:
				_espera = intervalo_disparo
				_lanzando = 0.5
				_orbe_pendiente = true
				_objetivo = jugador.global_position + Vector2(0.0, -12.0)

	if _lanzando > 0.0:
		_lanzando -= delta
		if _orbe_pendiente and _lanzando <= 0.3:
			_orbe_pendiente = false
			_disparar()
		sprite.play(&"lanzar")
	else:
		sprite.play(&"quieto")


func _disparar() -> void:
	var lado: float = -1.0 if sprite.flip_h else 1.0
	var salida := global_position + Vector2(14.0 * lado, -12.0)
	var direccion := (_objetivo - salida).normalized()
	# Limita el ángulo para que los orbes vayan más bien horizontales (se pueden esquivar).
	direccion.y = clampf(direccion.y, -0.5, 0.5)
	var orbe: Node2D = ORBE.instantiate()
	orbe.velocidad = direccion.normalized() * velocidad_orbe
	get_parent().add_child(orbe)
	orbe.global_position = salida
	Sonido.reproducir("orbe", -4.0)
