class_name TextoFlotante
extends Label
## Texto breve que sube y se desvanece (por ejemplo "PUNTO DE CONTROL").

const RUTA_ESCENA: String = "res://escenas/efectos/texto_flotante.tscn"


## Crea un texto flotante centrado sobre "posicion".
static func crear(padre: Node, posicion: Vector2, mensaje: String) -> void:
	# Se carga en tiempo de ejecución: precargar la propia escena crearía una referencia circular.
	var texto: TextoFlotante = load(RUTA_ESCENA).instantiate()
	texto.text = mensaje
	padre.add_child(texto)
	texto.position = (posicion - Vector2(texto.get_combined_minimum_size().x / 2.0, 0.0)).round()


func _ready() -> void:
	var tween := create_tween()
	tween.tween_property(self, "position:y", -14.0, 1.0).as_relative()
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.5).set_delay(0.5)
	tween.tween_callback(queue_free)
