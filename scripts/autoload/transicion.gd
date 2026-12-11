extends CanvasLayer
## Fundido a negro entre escenas (autoload "Transicion").

const DURACION: float = 0.35

var ocupado: bool = false

@onready var cortina: ColorRect = $Cortina


func cambiar_escena(ruta: String) -> void:
	if ocupado:
		return
	ocupado = true
	await _fundir(1.0)
	get_tree().paused = false
	get_tree().change_scene_to_file(ruta)
	await _esperar_escena()
	await _fundir(0.0)
	ocupado = false


func recargar_escena() -> void:
	if ocupado:
		return
	ocupado = true
	await _fundir(1.0)
	get_tree().paused = false
	get_tree().reload_current_scene()
	await _esperar_escena()
	await _fundir(0.0)
	ocupado = false


func _esperar_escena() -> void:
	await get_tree().process_frame
	await get_tree().process_frame


func _fundir(alfa: float) -> void:
	var tween := create_tween()
	tween.tween_property(cortina, "color:a", alfa, DURACION)
	await tween.finished
