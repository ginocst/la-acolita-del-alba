extends Control
## Sin vidas: reintentar el nivel desde el principio o volver al menú.

@onready var menu: MenuVertical = $Menu


func _ready() -> void:
	Musica.detener()
	EstadoJuego.cronometro_activo = false
	$Menu/Reintentar.pressed.connect(_reintentar)
	$Menu/MenuPrincipal.pressed.connect(Transicion.cambiar_escena.bind(EstadoJuego.ESCENA_TITULO))
	menu.enfocar()


func _reintentar() -> void:
	EstadoJuego.nueva_partida()
	Transicion.cambiar_escena(EstadoJuego.ESCENA_NIVEL)
