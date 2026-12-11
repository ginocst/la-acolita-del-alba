extends Node2D
## Fulgor: fuego fatuo que acompaña a Slania. No combate;
## flota a su espalda e ilumina un poco el camino.

## Personaje al que sigue (Slania).
@export var objetivo: Slania
## Posición relativa a Slania cuando mira a la derecha (se refleja al girar).
@export var desplazamiento: Vector2 = Vector2(-16.0, -34.0)
@export var suavizado: float = 5.0
@export var amplitud_flotacion: float = 2.0
@export var velocidad_flotacion: float = 3.0

var _tiempo: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	if objetivo:
		global_position = _posicion_meta()


func _process(delta: float) -> void:
	if objetivo == null:
		return
	_tiempo += delta
	var meta := _posicion_meta()
	# Si Slania reaparece lejos (por ejemplo, al caer a un foso), Fulgor la alcanza de inmediato.
	if global_position.distance_to(meta) > 200.0:
		global_position = meta
	global_position = global_position.lerp(meta, 1.0 - exp(-suavizado * delta))
	# Flotación suave redondeada a píxeles enteros para respetar el pixel art.
	sprite.position.y = roundf(sin(_tiempo * velocidad_flotacion) * amplitud_flotacion)


func _posicion_meta() -> Vector2:
	var lado: float = 1.0 if objetivo.mirando_derecha else -1.0
	return objetivo.global_position + Vector2(desplazamiento.x * lado, desplazamiento.y)
