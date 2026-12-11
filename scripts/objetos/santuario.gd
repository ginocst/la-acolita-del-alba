extends Area2D
## Santuario del Ancestro: meta de la demo. Al llegar, termina el nivel.
## (En el juego completo, aquí comienza el combate contra Ancestro Corteza Negra.)

var _activado: bool = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var luz: PointLight2D = $Luz


func _ready() -> void:
	body_entered.connect(_al_entrar)
	sprite.play(&"dormido")


func _al_entrar(cuerpo: Node2D) -> void:
	if _activado or not cuerpo is Slania or not cuerpo.esta_viva():
		return
	_activado = true
	cuerpo.celebrar()
	sprite.play(&"activo")
	EstadoJuego.cronometro_activo = false
	Musica.detener(0.3)
	Sonido.reproducir("victoria")
	var tween := create_tween()
	tween.tween_property(luz, "energy", 1.4, 0.8)
	tween.tween_interval(1.6)
	tween.tween_callback(Transicion.cambiar_escena.bind(EstadoJuego.ESCENA_FIN_DEMO))
