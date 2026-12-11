extends Node
## Reproductor de efectos de sonido (autoload "Sonido").
## Uso: Sonido.reproducir("salto"). Busca el archivo en assets/sonidos/<nombre>.wav.

const RUTA: String = "res://assets/sonidos/%s.wav"
const CANALES: int = 10

var _reproductores: Array[AudioStreamPlayer] = []
var _cache: Dictionary = {}
var _siguiente: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in CANALES:
		var reproductor := AudioStreamPlayer.new()
		add_child(reproductor)
		_reproductores.append(reproductor)


func reproducir(nombre: String, volumen_db: float = 0.0, tono: float = 1.0) -> void:
	var stream: AudioStream = _cache.get(nombre)
	if stream == null:
		stream = load(RUTA % nombre)
		if stream == null:
			push_warning("Sonido no encontrado: %s" % nombre)
			return
		_cache[nombre] = stream
	var reproductor := _reproductor_libre()
	reproductor.stream = stream
	reproductor.volume_db = volumen_db
	reproductor.pitch_scale = tono
	reproductor.play()


func _reproductor_libre() -> AudioStreamPlayer:
	for reproductor in _reproductores:
		if not reproductor.playing:
			return reproductor
	# Si todos están ocupados, se reutiliza el más antiguo.
	_siguiente = (_siguiente + 1) % CANALES
	return _reproductores[_siguiente]
