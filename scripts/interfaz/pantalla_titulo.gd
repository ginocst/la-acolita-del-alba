extends Control
## Pantalla de título: Jugar, Controles y Salir.

var _desplazamiento: float = 0.0

@onready var menu: MenuVertical = $Menu
@onready var panel_controles: PanelContainer = $PanelControles
@onready var fondo_lejano: Sprite2D = $Fondo/ArbolesLejanos
@onready var fondo_medio: Sprite2D = $Fondo/ArbolesMedios
@onready var fondo_cercano: Sprite2D = $Fondo/ArbolesCercanos


func _ready() -> void:
	Musica.reproducir("bosque")
	$Menu/Jugar.pressed.connect(_jugar)
	$Menu/Controles.pressed.connect(_mostrar_controles)
	$Menu/Salir.pressed.connect(get_tree().quit)
	panel_controles.cerrado.connect(_al_cerrar_controles)
	menu.enfocar()


func _process(delta: float) -> void:
	# Fondo que avanza lentamente (parallax manual con regiones repetidas).
	_desplazamiento += delta * 12.0
	for par in [[fondo_lejano, 0.25], [fondo_medio, 0.5], [fondo_cercano, 0.75]]:
		var capa: Sprite2D = par[0]
		capa.region_rect.position.x = roundf(_desplazamiento * par[1])


func _jugar() -> void:
	EstadoJuego.nueva_partida()
	Transicion.cambiar_escena(EstadoJuego.ESCENA_NIVEL)


func _mostrar_controles() -> void:
	menu.visible = false
	panel_controles.mostrar()


func _al_cerrar_controles() -> void:
	menu.visible = true
	menu.enfocar()
