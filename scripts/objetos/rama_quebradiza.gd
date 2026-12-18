extends StaticBody2D
## Rama quebradiza. Al pararse encima, cruje y tiembla
## un momento y luego se rompe y cae. Reaparece después de unos segundos.

enum Estado { INTACTA, TEMBLANDO, ROTA }

## Segundos que aguanta desde que Slania la pisa hasta que se rompe.
@export var tiempo_aguante: float = 0.5
## Segundos que tarda en volver a aparecer después de romperse.
@export var tiempo_reaparicion: float = 3.0

var estado: Estado = Estado.INTACTA
var _reloj: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var forma: CollisionShape2D = $CollisionShape2D
@onready var sensor: Area2D = $Sensor


func _physics_process(delta: float) -> void:
	match estado:
		Estado.INTACTA:
			if _slania_encima():
				estado = Estado.TEMBLANDO
				_reloj = tiempo_aguante
				Sonido.reproducir("rama_cruje")
		Estado.TEMBLANDO:
			_reloj -= delta
			sprite.position.x = [-1.0, 1.0][int(_reloj * 30.0) % 2]
			if _reloj <= 0.0:
				_romper()
		Estado.ROTA:
			_reloj -= delta
			if _reloj <= 0.0:
				_reaparecer()


func _slania_encima() -> bool:
	for cuerpo in sensor.get_overlapping_bodies():
		if cuerpo is Slania and cuerpo.is_on_floor() and cuerpo.esta_viva():
			return true
	return false


func _romper() -> void:
	estado = Estado.ROTA
	_reloj = tiempo_reaparicion
	sprite.position.x = 0.0
	forma.set_deferred("disabled", true)
	Sonido.reproducir("rama_rompe")
	var tween := create_tween().set_parallel()
	tween.tween_property(sprite, "position:y", 40.0, 0.45).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.45)


func _reaparecer() -> void:
	# No reaparece si Slania está justo en ese lugar, para no atraparla dentro.
	if not sensor.get_overlapping_bodies().filter(func(c): return c is Slania).is_empty():
		_reloj = 0.3
		return
	estado = Estado.INTACTA
	sprite.position = Vector2.ZERO
	forma.set_deferred("disabled", false)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate:a", 1.0, 0.3)
