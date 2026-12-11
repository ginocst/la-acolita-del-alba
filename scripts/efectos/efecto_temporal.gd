extends AnimatedSprite2D
## Efecto visual de un solo uso (humo, impacto, destello): se reproduce y desaparece.


func _ready() -> void:
	animation_finished.connect(queue_free)
	play(&"efecto")
