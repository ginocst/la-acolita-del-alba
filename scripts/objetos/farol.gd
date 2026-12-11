extends Area2D
## Farol pequeño: punto de control.
## Se enciende al pasar junto a él, guarda el punto de reaparición y restaura parte
## del aceite. Si Slania muere, reaparece en el último farol encendido.

@export_range(0.0, 1.0) var aceite_restaurado: float = 0.5

var encendido: bool = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var luz: PointLight2D = $Luz


func _ready() -> void:
	body_entered.connect(_al_entrar)
	if EstadoJuego.farol_encendido(name):
		_encender(false)
	else:
		sprite.play(&"apagado")
		luz.enabled = false


func _al_entrar(cuerpo: Node2D) -> void:
	if not cuerpo is Slania:
		return
	var slania := cuerpo as Slania
	if encendido:
		# Un farol ya encendido igual actualiza el punto de reaparición.
		slania.establecer_punto_reaparicion(global_position)
		return
	_encender(true)
	slania.recargar_aceite(aceite_restaurado)
	slania.establecer_punto_reaparicion(global_position)
	EstadoJuego.registrar_punto_control(name, global_position)


func _encender(con_efecto: bool) -> void:
	encendido = true
	sprite.play(&"encendido")
	luz.enabled = true
	if con_efecto:
		Sonido.reproducir("farol")
		TextoFlotante.crear(get_parent(), global_position + Vector2(0, -34), "PUNTO DE CONTROL")
		luz.energy = 0.0
		var tween := create_tween()
		tween.tween_property(luz, "energy", 1.0, 0.5)
