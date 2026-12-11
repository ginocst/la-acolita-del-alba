extends Node
## Música de fondo. Una sola pista a la vez, que se repite sin corte.
## Musica.reproducir("bosque") carga res://assets/musica/bosque.ogg; si ya suena, no la reinicia.

const VOLUMEN_NORMAL := -9.0
const VOLUMEN_PAUSA := -20.0

var _actual: String = ""
var _tween: Tween
@onready var _reproductor := AudioStreamPlayer.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_reproductor)
	_reproductor.volume_db = VOLUMEN_NORMAL


func reproducir(nombre: String) -> void:
	if nombre == _actual and _reproductor.playing:
		_fundir_a(VOLUMEN_NORMAL, 0.4)
		return
	var pista := load("res://assets/musica/%s.ogg" % nombre) as AudioStreamOggVorbis
	if pista == null:
		return
	pista.loop = true
	_actual = nombre
	_reproductor.stream = pista
	_reproductor.volume_db = VOLUMEN_NORMAL - 20.0
	_reproductor.play()
	_fundir_a(VOLUMEN_NORMAL, 0.8)


## Baja la música hasta silenciarla y la detiene.
func detener(duracion: float = 0.8) -> void:
	_actual = ""
	_fundir_a(-60.0, duracion).tween_callback(_reproductor.stop)


## Baja el volumen mientras el juego está en pausa.
func atenuar(activo: bool) -> void:
	if _actual != "":
		_fundir_a(VOLUMEN_PAUSA if activo else VOLUMEN_NORMAL, 0.25)


func _fundir_a(volumen: float, duracion: float) -> Tween:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_reproductor, "volume_db", volumen, duracion)
	return _tween
