extends AnimatableBody2D
## Raíz móvil. Plataforma que va y vuelve entre su
## posición inicial y "desplazamiento", con una pausa en cada extremo. Slania se mueve con ella.

## Recorrido desde la posición inicial, en píxeles (por ejemplo (128, 0) = 8 tiles a la derecha).
@export var desplazamiento: Vector2 = Vector2(128, 0)
## Segundos que tarda en recorrer el trayecto en un sentido.
@export var duracion: float = 2.0
## Segundos de espera en cada extremo.
@export var pausa: float = 0.6


func _ready() -> void:
	var inicio := position
	var tween := create_tween().set_loops()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_interval(pausa)
	tween.tween_property(self, "position", inicio + desplazamiento, duracion).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_interval(pausa)
	tween.tween_property(self, "position", inicio, duracion).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
