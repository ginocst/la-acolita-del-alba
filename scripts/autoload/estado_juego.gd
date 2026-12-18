extends Node
## Estado global de la partida (autoload "EstadoJuego").
##
## Vive fuera de las escenas, por lo que sobrevive cuando el nivel se recarga al morir.
## Guarda el nivel actual, las vidas, el último punto de control (farol) y lo recolectado.
## Las vidas se conservan de un nivel al siguiente; lo demás se reinicia en cada nivel.
## Lo recolectado después del último farol queda "pendiente": si Slania muere, se pierde
## y los objetos vuelven a aparecer; al encender un farol, se confirma.

signal chispas_cambiadas(total: int)
signal vidas_cambiadas(total: int)

const VIDAS_INICIALES: int = 3
const ESCENA_TITULO: String = "res://escenas/interfaz/pantalla_titulo.tscn"
## Niveles del Mundo 1, en orden.
const NIVELES: Array[Dictionary] = [
	{"ruta": "res://escenas/niveles/bosque_plata_umbria.tscn", "nombre": "1-1  CLARO DEL BOSQUE"},
	{"ruta": "res://escenas/niveles/ruinas_elficas.tscn", "nombre": "1-2  RUINAS ÉLFICAS"},
]
const ESCENA_GAME_OVER: String = "res://escenas/interfaz/pantalla_game_over.tscn"
const ESCENA_FIN_DEMO: String = "res://escenas/interfaz/pantalla_fin_demo.tscn"

var nivel_actual: int = 0
var vidas: int = VIDAS_INICIALES
var chispas: int = 0
var chispas_totales_nivel: int = 0
var muertes: int = 0
var tiempo: float = 0.0
var cronometro_activo: bool = false
## Se muestra el nombre del nivel solo al empezarlo, no al reaparecer tras morir.
var mostrar_titulo_nivel: bool = true

var hay_punto_control: bool = false
var punto_control: Vector2 = Vector2.ZERO
var faroles_encendidos: Array[String] = []

var _recolectados: Array[String] = []
var _recolectados_pendientes: Array[String] = []
var _chispas_confirmadas: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE


func _process(delta: float) -> void:
	if cronometro_activo:
		tiempo += delta


## Partida nueva desde un nivel (por defecto el 1-1), con todas las vidas.
func nueva_partida(nivel: int = 0) -> void:
	vidas = VIDAS_INICIALES
	vidas_cambiadas.emit(vidas)
	preparar_nivel(nivel)


## Deja el estado listo para empezar un nivel desde el principio. Conserva las vidas.
func preparar_nivel(nivel: int) -> void:
	nivel_actual = clampi(nivel, 0, NIVELES.size() - 1)
	mostrar_titulo_nivel = true
	chispas = 0
	_chispas_confirmadas = 0
	muertes = 0
	tiempo = 0.0
	hay_punto_control = false
	punto_control = Vector2.ZERO
	faroles_encendidos.clear()
	_recolectados.clear()
	_recolectados_pendientes.clear()
	chispas_cambiadas.emit(chispas)


## Prepara un nivel y cambia a su escena con un fundido.
## Si ya hay un fundido en curso no hace nada (así el estado no cambia sin cambiar la escena).
func ir_a_nivel(nivel: int) -> void:
	if Transicion.ocupado:
		return
	preparar_nivel(nivel)
	Transicion.cambiar_escena(ruta_nivel_actual())


func ruta_nivel_actual() -> String:
	return NIVELES[nivel_actual]["ruta"]


func nombre_nivel_actual() -> String:
	return NIVELES[nivel_actual]["nombre"]


func hay_siguiente_nivel() -> bool:
	return nivel_actual + 1 < NIVELES.size()


func registrar_punto_control(id_farol: String, posicion: Vector2) -> void:
	hay_punto_control = true
	punto_control = posicion
	if id_farol not in faroles_encendidos:
		faroles_encendidos.append(id_farol)
	# Lo recolectado hasta aquí queda guardado.
	_recolectados.append_array(_recolectados_pendientes)
	_recolectados_pendientes.clear()
	_chispas_confirmadas = chispas


func farol_encendido(id_farol: String) -> bool:
	return id_farol in faroles_encendidos


func recolectar(id_objeto: String, valor_chispas: int = 0) -> void:
	if id_objeto != "":
		_recolectados_pendientes.append(id_objeto)
	if valor_chispas != 0:
		chispas += valor_chispas
		chispas_cambiadas.emit(chispas)


func fue_recolectado(id_objeto: String) -> bool:
	return id_objeto in _recolectados


## Descuenta una vida. Devuelve true si todavía quedan vidas.
func perder_vida() -> bool:
	muertes += 1
	vidas -= 1
	chispas = _chispas_confirmadas
	_recolectados_pendientes.clear()
	vidas_cambiadas.emit(vidas)
	chispas_cambiadas.emit(chispas)
	return vidas > 0


func tiempo_formateado() -> String:
	var total: int = int(tiempo)
	return "%02d:%02d" % [total / 60, total % 60]
