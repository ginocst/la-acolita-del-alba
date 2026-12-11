extends Area2D
## Orbe oscuro lanzado por el Acólito de la Sombra.
## Daña a Slania al tocarla, se deshace contra el terreno y el bastón lo destruye.

const EFECTO_HUMO: PackedScene = preload("res://escenas/efectos/humo.tscn")

var velocidad: Vector2 = Vector2.ZERO
var _vida_restante: float = 4.0
var _deshecho: bool = false


func _ready() -> void:
	body_entered.connect(_al_tocar_cuerpo)


func _physics_process(delta: float) -> void:
	position += velocidad * delta
	_vida_restante -= delta
	if _vida_restante <= 0.0:
		_deshacer()


func _al_tocar_cuerpo(cuerpo: Node2D) -> void:
	if cuerpo is Slania:
		cuerpo.recibir_danio(1, global_position)
	_deshacer()


## El golpe de bastón de Slania lo destruye.
func recibir_golpe(_danio: int, _desde: Vector2) -> void:
	Sonido.reproducir("impacto", -6.0)
	_deshacer()


func _deshacer() -> void:
	if _deshecho:
		return
	_deshecho = true
	set_physics_process(false)
	set_deferred("monitoring", false)
	var efecto: Node2D = EFECTO_HUMO.instantiate()
	efecto.scale = Vector2(0.6, 0.6)
	get_parent().add_child(efecto)
	efecto.global_position = global_position
	queue_free()
