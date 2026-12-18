extends Control
## Pantalla de título: Jugar, Elegir nivel, Controles y Salir.

var _desplazamiento: float = 0.0

@onready var menu: MenuVertical = $Menu
@onready var menu_niveles: MenuVertical = $MenuNiveles
@onready var panel_controles: PanelContainer = $PanelControles
@onready var fondo_lejano: Sprite2D = $Fondo/ArbolesLejanos
@onready var fondo_medio: Sprite2D = $Fondo/ArbolesMedios
@onready var fondo_cercano: Sprite2D = $Fondo/ArbolesCercanos


func _ready() -> void:
	Musica.reproducir("bosque")
	$Menu/Jugar.pressed.connect(_jugar.bind(0))
	$Menu/ElegirNivel.pressed.connect(_mostrar_niveles.bind(true))
	$Menu/Controles.pressed.connect(_mostrar_controles)
	$Menu/Salir.pressed.connect(get_tree().quit)
	$MenuNiveles/Nivel1.pressed.connect(_jugar.bind(0))
	$MenuNiveles/Nivel2.pressed.connect(_jugar.bind(1))
	$MenuNiveles/Volver.pressed.connect(_mostrar_niveles.bind(false))
	panel_controles.cerrado.connect(_al_cerrar_controles)
	menu_niveles.visible = false
	menu.enfocar()


func _unhandled_input(event: InputEvent) -> void:
	if menu_niveles.visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_mostrar_niveles(false)


func _process(delta: float) -> void:
	# Fondo que avanza lentamente (parallax manual con regiones repetidas).
	_desplazamiento += delta * 12.0
	for par in [[fondo_lejano, 0.25], [fondo_medio, 0.5], [fondo_cercano, 0.75]]:
		var capa: Sprite2D = par[0]
		capa.region_rect.position.x = roundf(_desplazamiento * par[1])


func _jugar(nivel: int) -> void:
	if Transicion.ocupado:
		return
	EstadoJuego.nueva_partida(nivel)
	Transicion.cambiar_escena(EstadoJuego.ruta_nivel_actual())


func _mostrar_niveles(mostrar: bool) -> void:
	menu.visible = not mostrar
	menu_niveles.visible = mostrar
	(menu_niveles if mostrar else menu).enfocar()


func _mostrar_controles() -> void:
	menu.visible = false
	panel_controles.mostrar()


func _al_cerrar_controles() -> void:
	menu.visible = true
	menu.enfocar()
