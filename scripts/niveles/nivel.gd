extends Node2D
## Script común de los niveles: conecta el HUD, ajusta la cámara al tamaño del terreno
## y maneja la muerte de Slania (reaparecer en el último farol o fin del juego).

## Cantidad de chispas colocadas en el nivel (para el contador del HUD).
@export var chispas_totales: int = 0

@onready var slania: Slania = $Slania
@onready var hud: CanvasLayer = $HUD
@onready var terreno: TileMapLayer = $Terreno
@onready var camara: Camera2D = $Slania/Camera2D


func _ready() -> void:
	Musica.reproducir("bosque")
	EstadoJuego.chispas_totales_nivel = chispas_totales
	EstadoJuego.chispas_cambiadas.emit(EstadoJuego.chispas)
	EstadoJuego.cronometro_activo = true
	hud.conectar(slania)
	slania.murio.connect(_al_morir_slania)
	_ajustar_limites()
	camara.reset_smoothing()


## Los límites de la cámara y la altura de caída salen del tamaño del terreno pintado,
## así el nivel se puede alargar en el editor sin tocar el código.
func _ajustar_limites() -> void:
	var usado: Rect2i = terreno.get_used_rect()
	var tam: Vector2i = terreno.tile_set.tile_size
	camara.limit_left = usado.position.x * tam.x
	camara.limit_right = usado.end.x * tam.x
	camara.limit_top = usado.position.y * tam.y
	camara.limit_bottom = usado.end.y * tam.y
	slania.limite_caida_y = usado.end.y * tam.y + 24.0
	$LimitesNivel/Derecha.position.x = usado.end.x * tam.x


func _al_morir_slania() -> void:
	await get_tree().create_timer(1.5).timeout
	if EstadoJuego.perder_vida():
		Transicion.recargar_escena()
	else:
		Transicion.cambiar_escena(EstadoJuego.ESCENA_GAME_OVER)
