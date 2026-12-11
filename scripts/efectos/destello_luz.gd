extends Node2D
## Onda del destello de luz: anillo animado + luz que se expande y se apaga.

@onready var anillo: AnimatedSprite2D = $Anillo
@onready var luz: PointLight2D = $Luz


func _ready() -> void:
	anillo.play(&"efecto")
	var tween := create_tween()
	tween.tween_property(luz, "texture_scale", 2.6, 0.18).from(0.6)
	tween.parallel().tween_property(luz, "energy", 0.0, 0.45).from(1.8)
	tween.tween_callback(queue_free)
