class_name MenuVertical
extends VBoxContainer
## Lista de botones navegable con teclado o mando: muestra una flecha junto a la
## opción seleccionada y reproduce sonidos. Los botones son los hijos del contenedor.

const CURSOR: Texture2D = preload("res://assets/sprites/interfaz/cursor.png")

var _cursor: TextureRect


func _ready() -> void:
	_cursor = TextureRect.new()
	_cursor.texture = CURSOR
	_cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cursor.top_level = true
	add_child.call_deferred(_cursor)
	for boton in _botones():
		boton.focus_entered.connect(_al_enfocar.bind(boton))
		boton.mouse_entered.connect(boton.grab_focus)
		boton.pressed.connect(Sonido.reproducir.bind("menu_aceptar"))


## Da el foco a la primera opción (llamar al mostrar el menú).
func enfocar() -> void:
	var botones := _botones()
	if botones.size() > 0:
		botones[0].grab_focus.call_deferred()


func _al_enfocar(boton: Button) -> void:
	Sonido.reproducir("menu_mover", -6.0)
	_mover_cursor.call_deferred(boton)


func _mover_cursor(boton: Button) -> void:
	var rect := boton.get_global_rect()
	_cursor.global_position = Vector2(rect.position.x - 9.0, rect.position.y + 1.0).round()


func _botones() -> Array[Button]:
	var lista: Array[Button] = []
	for hijo in get_children():
		if hijo is Button and hijo.visible:
			lista.append(hijo)
	return lista
