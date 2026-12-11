extends Area2D
## Frasco de aceite: recarga parte de la barra de la lámpara.

@export_range(0.0, 1.0) var cantidad: float = 0.35

var _id: String
var _recogido: bool = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	_id = String(get_path())
	if EstadoJuego.fue_recolectado(_id):
		queue_free()
		return
	body_entered.connect(_al_entrar)


func _al_entrar(cuerpo: Node2D) -> void:
	if _recogido or not cuerpo is Slania:
		return
	_recogido = true
	cuerpo.recargar_aceite(cantidad)
	EstadoJuego.recolectar(_id)
	Sonido.reproducir("frasco")
	TextoFlotante.crear(get_parent(), global_position + Vector2(0, -14), "+ACEITE")
	set_deferred("monitoring", false)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.2)
	tween.tween_callback(queue_free)
