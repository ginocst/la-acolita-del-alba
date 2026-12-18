extends Control
## Pantalla de nivel completado: resumen de chispas y vidas perdidas.
## Si hay otro nivel, ofrece seguir; si es el último, muestra "Continuará...".

@onready var menu: MenuVertical = $Menu


func _ready() -> void:
	Musica.reproducir("bosque")
	$Resumen/Chispas.text = "CHISPAS: %d / %d" % [EstadoJuego.chispas, EstadoJuego.chispas_totales_nivel]
	$Resumen/Caidas.text = "VIDAS PERDIDAS: %d" % EstadoJuego.muertes
	$Nivel.text = EstadoJuego.nombre_nivel_actual()
	var hay_siguiente := EstadoJuego.hay_siguiente_nivel()
	$Menu/Siguiente.visible = hay_siguiente
	$Continuara.visible = not hay_siguiente
	$Menu/Siguiente.pressed.connect(EstadoJuego.ir_a_nivel.bind(EstadoJuego.nivel_actual + 1))
	$Menu/VolverAJugar.pressed.connect(_volver_a_jugar)
	$Menu/MenuPrincipal.pressed.connect(Transicion.cambiar_escena.bind(EstadoJuego.ESCENA_TITULO))
	menu.enfocar()


func _volver_a_jugar() -> void:
	EstadoJuego.ir_a_nivel(EstadoJuego.nivel_actual)
