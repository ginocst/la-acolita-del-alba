extends CanvasLayer
## HUD del nivel: corazones, barra de aceite de la lámpara, vidas y chispas.
## Se conecta a las señales de Slania y del estado global (EstadoJuego).

const CORAZON_LLENO: Texture2D = preload("res://assets/sprites/interfaz/corazon_lleno.png")
const CORAZON_VACIO: Texture2D = preload("res://assets/sprites/interfaz/corazon_vacio.png")
const ANCHO_RELLENO: float = 46.0

var _aceite_bajo: bool = false
var _tiempo: float = 0.0

@onready var corazones: HBoxContainer = $Corazones
@onready var barra_aceite: TextureRect = $BarraAceite
@onready var relleno_aceite: TextureRect = $BarraAceite/Relleno
@onready var texto_vidas: Label = $Vidas/Texto
@onready var texto_chispas: Label = $Chispas/Texto


func _ready() -> void:
	EstadoJuego.chispas_cambiadas.connect(_al_cambiar_chispas)
	EstadoJuego.vidas_cambiadas.connect(_al_cambiar_vidas)
	_al_cambiar_chispas(EstadoJuego.chispas)
	_al_cambiar_vidas(EstadoJuego.vidas)


func conectar(slania: Slania) -> void:
	slania.vida_cambiada.connect(_al_cambiar_vida)
	slania.aceite_cambiado.connect(_al_cambiar_aceite.bind(slania.costo_destello))
	_al_cambiar_vida(slania.vida, slania.vida_maxima)
	_al_cambiar_aceite(slania.aceite, slania.costo_destello)


func _process(delta: float) -> void:
	_tiempo += delta
	# La barra parpadea cuando no alcanza para otro destello.
	relleno_aceite.modulate.a = 0.35 + 0.65 * absf(sin(_tiempo * 6.0)) if _aceite_bajo else 1.0


func _al_cambiar_vida(vida: int, vida_maxima: int) -> void:
	for corazon in corazones.get_children():
		corazon.queue_free()
	for i in vida_maxima:
		var corazon := TextureRect.new()
		corazon.texture = CORAZON_LLENO if i < vida else CORAZON_VACIO
		corazones.add_child(corazon)


func _al_cambiar_aceite(aceite: float, costo_destello: float) -> void:
	relleno_aceite.size.x = roundf(ANCHO_RELLENO * aceite)
	relleno_aceite.visible = aceite > 0.0
	_aceite_bajo = aceite + 0.001 < costo_destello


func _al_cambiar_vidas(vidas: int) -> void:
	texto_vidas.text = "x%d" % maxi(vidas, 0)


func _al_cambiar_chispas(chispas: int) -> void:
	texto_chispas.text = "%d/%d" % [chispas, EstadoJuego.chispas_totales_nivel]
