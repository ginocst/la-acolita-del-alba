extends PanelContainer
## Panel con la lista de controles. Lo usan la pantalla de título y el menú de pausa.
## Se cierra con Esc, Enter o el botón B del mando, y avisa con la señal "cerrado".

signal cerrado


func _ready() -> void:
	visible = false


func mostrar() -> void:
	visible = true


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept") or event.is_action_pressed("pausa"):
		get_viewport().set_input_as_handled()
		visible = false
		Sonido.reproducir("menu_mover", -6.0)
		cerrado.emit()
