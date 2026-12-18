extends Control
## Sin vidas: reintentar el nivel actual desde el principio (con todas las vidas) o volver al menú.

@onready var menu: MenuVertical = $Menu


func _ready() -> void:
	Musica.detener()
	EstadoJuego.cronometro_activo = false
	$Menu/Reintentar.pressed.connect(_reintentar)
	$Menu/MenuPrincipal.pressed.connect(Transicion.cambiar_escena.bind(EstadoJuego.ESCENA_TITULO))
	menu.enfocar()


func _reintentar() -> void:
	if Transicion.ocupado:
		return
	EstadoJuego.nueva_partida(EstadoJuego.nivel_actual)
	Transicion.cambiar_escena(EstadoJuego.ruta_nivel_actual())
