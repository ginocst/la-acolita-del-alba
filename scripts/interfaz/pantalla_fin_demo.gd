extends Control
## Pantalla de nivel completado: resumen de chispas y vidas perdidas.

@onready var menu: MenuVertical = $Menu


func _ready() -> void:
	Musica.reproducir("bosque")
	$Resumen/Chispas.text = "CHISPAS: %d / %d" % [EstadoJuego.chispas, EstadoJuego.chispas_totales_nivel]
	$Resumen/Caidas.text = "VIDAS PERDIDAS: %d" % EstadoJuego.muertes
	$Menu/VolverAJugar.pressed.connect(_volver_a_jugar)
	$Menu/MenuPrincipal.pressed.connect(Transicion.cambiar_escena.bind(EstadoJuego.ESCENA_TITULO))
	menu.enfocar()


func _volver_a_jugar() -> void:
	EstadoJuego.nueva_partida()
	Transicion.cambiar_escena(EstadoJuego.ESCENA_NIVEL)
