extends Area2D
## Chispa: moneda del juego para comprar mejoras a la Abuela Dana.

## Las chispas colocadas en el nivel son persistentes: si se recogen y luego se enciende
## un farol, no vuelven a aparecer. Las que sueltan los enemigos no lo son.
@export var persistente: bool = true
@export var valor: int = 1

var _id: String
var _tiempo: float = 0.0
var _recogida: bool = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	_id = String(get_path()) if persistente else ""
	if persistente and EstadoJuego.fue_recolectado(_id):
		queue_free()
		return
	_tiempo = randf() * TAU
	body_entered.connect(_al_entrar)
	if not persistente:
		# Pequeño salto al aparecer desde un enemigo derrotado.
		var tween := create_tween()
		tween.tween_property(self, "position:y", position.y - 10.0, 0.18).set_ease(Tween.EASE_OUT)
		tween.tween_property(self, "position:y", position.y, 0.22).set_ease(Tween.EASE_IN)


func _process(delta: float) -> void:
	_tiempo += delta
	sprite.position.y = roundf(sin(_tiempo * 3.0) * 1.5)


func _al_entrar(cuerpo: Node2D) -> void:
	if _recogida or not cuerpo is Slania:
		return
	_recogida = true
	EstadoJuego.recolectar(_id, valor)
	Sonido.reproducir("chispa", -4.0, randf_range(0.95, 1.08))
	set_deferred("monitoring", false)
	var tween := create_tween().set_parallel()
	tween.tween_property(sprite, "position:y", sprite.position.y - 10.0, 0.25)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.25)
	tween.chain().tween_callback(queue_free)
