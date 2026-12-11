extends StaticBody2D
## Plataforma oculta: rama invisible que el destello de luz revela
## Antes de revelarse no tiene colisión
## y solo se insinúa con un leve brillo.

var revelada: bool = false
var _tiempo: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var forma: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	add_to_group("revelable_por_luz")
	forma.disabled = true
	sprite.modulate = Color(0.7, 0.8, 1.0, 0.12)


func _process(delta: float) -> void:
	if revelada:
		return
	_tiempo += delta
	sprite.modulate.a = 0.08 + 0.08 * (0.5 + 0.5 * sin(_tiempo * 2.5))


func revelar() -> void:
	if revelada:
		return
	revelada = true
	forma.set_deferred("disabled", false)
	Sonido.reproducir("plataforma_revelada")
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.6)
