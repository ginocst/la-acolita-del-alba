extends CanvasLayer
## Menú de pausa (Esc / Start): Continuar, Controles, Reiniciar nivel, Menú principal.

@onready var panel: PanelContainer = $Centro/Panel
@onready var menu: MenuVertical = $Centro/Panel/Contenido/Menu
@onready var panel_controles: PanelContainer = $Centro/PanelControles


func _ready() -> void:
	visible = false
	$Centro/Panel/Contenido/Menu/Continuar.pressed.connect(_continuar)
	$Centro/Panel/Contenido/Menu/Controles.pressed.connect(_mostrar_controles)
	$Centro/Panel/Contenido/Menu/Reiniciar.pressed.connect(_reiniciar)
	$Centro/Panel/Contenido/Menu/MenuPrincipal.pressed.connect(_ir_al_menu)
	panel_controles.cerrado.connect(_al_cerrar_controles)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pausa") or Transicion.ocupado:
		return
	get_viewport().set_input_as_handled()
	if visible:
		_continuar()
	else:
		var slania := get_tree().get_first_node_in_group("jugador") as Slania
		if slania and not slania.esta_viva():
			return
		visible = true
		panel.visible = true
		get_tree().paused = true
		Sonido.reproducir("pausa")
		Musica.atenuar(true)
		menu.enfocar()


func _continuar() -> void:
	visible = false
	get_tree().paused = false
	Musica.atenuar(false)


func _mostrar_controles() -> void:
	panel.visible = false
	panel_controles.mostrar()


func _al_cerrar_controles() -> void:
	panel.visible = true
	menu.enfocar()


func _reiniciar() -> void:
	EstadoJuego.nueva_partida()
	Transicion.cambiar_escena(EstadoJuego.ESCENA_NIVEL)


func _ir_al_menu() -> void:
	Transicion.cambiar_escena(EstadoJuego.ESCENA_TITULO)
