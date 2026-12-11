class_name Enemigo
extends CharacterBody2D
## Base común de los enemigos.
##
## Cada enemigo hereda de esta clase y solo implementa su comportamiento en
## _comportamiento(delta). Aquí se resuelve lo compartido: vida, daño recibido,
## aturdimiento por el destello, parpadeo, retroceso y muerte.
##
## La escena de cada enemigo necesita:
##   - AnimatedSprite2D (con el material de parpadeo).
##   - Area2D "Cuerpo": daña a Slania al tocarla y recibe los golpes del bastón.

const EFECTO_HUMO: PackedScene = preload("res://escenas/efectos/humo.tscn")
const EFECTO_IMPACTO: PackedScene = preload("res://escenas/efectos/impacto.tscn")
const CHISPA: PackedScene = preload("res://escenas/objetos/chispa.tscn")

@export_group("Vida y daño")
## Golpes de bastón que resiste.
@export var vida_maxima: int = 2
## Corazones que quita a Slania al tocarla.
@export var danio_contacto: int = 1
## Si es true, el bastón no le hace daño (solo lo empuja).
@export var inmune_al_baston: bool = false
## Si es true, el destello de luz lo destruye de inmediato.
@export var muere_con_luz: bool = false
## Daño extra que le hace el destello (criaturas de la Sombra).
@export var danio_por_luz: int = 0
## Segundos que queda aturdido por el destello.
@export var duracion_aturdimiento: float = 1.6
@export var chispas_al_morir: int = 1
## Qué tan lejos sale empujado al recibir un golpe de bastón.
@export var empuje_golpe: float = 140.0

@export_group("Física")
@export var gravedad: float = 600.0
@export var usa_gravedad: bool = true

var vida: int
var aturdido: float = 0.0
var _retroceso: float = 0.0
var _muerto: bool = false
var _material: ShaderMaterial

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var cuerpo: Area2D = $Cuerpo


func _ready() -> void:
	add_to_group("enemigos")
	vida = vida_maxima
	_material = sprite.material as ShaderMaterial


func _physics_process(delta: float) -> void:
	if _muerto:
		return
	if usa_gravedad and not is_on_floor():
		velocity.y = minf(velocity.y + gravedad * delta, 300.0)
	if aturdido > 0.0:
		aturdido -= delta
	if _retroceso > 0.0:
		_retroceso -= delta
		velocity.x = move_toward(velocity.x, 0.0, 300.0 * delta)
	else:
		_comportamiento(delta)
	move_and_slide()


## Lo implementa cada enemigo.
func _comportamiento(_delta: float) -> void:
	pass


## Slania solo recibe daño si el enemigo está activo: no mientras está aturdido ni
## mientras retrocede por un golpe (así no daña justo después de ser golpeado).
func puede_danar() -> bool:
	return not _muerto and aturdido <= 0.0 and _retroceso <= 0.0


func esta_aturdido() -> bool:
	return aturdido > 0.0


func recibir_golpe(danio: int, desde: Vector2) -> void:
	if _muerto:
		return
	_empujar(desde, empuje_golpe)
	if inmune_al_baston:
		Sonido.reproducir("baston_rebota")
		_parpadear(Color(0.6, 0.7, 1.0))
		return
	_crear_efecto(EFECTO_IMPACTO, global_position + Vector2(0, -8))
	_aplicar_danio(danio)


func recibir_luz(_desde: Vector2) -> void:
	if _muerto:
		return
	if muere_con_luz:
		_aplicar_danio(vida)
		return
	aturdido = duracion_aturdimiento
	_parpadear(Color(1.0, 0.95, 0.7))
	if danio_por_luz > 0:
		_aplicar_danio(danio_por_luz)


func _aplicar_danio(danio: int) -> void:
	vida -= danio
	_parpadear(Color.WHITE)
	if vida <= 0:
		_morir()
	else:
		Sonido.reproducir("impacto")


func _empujar(desde: Vector2, fuerza: float) -> void:
	var lado: float = signf(global_position.x - desde.x)
	velocity.x = (lado if lado != 0.0 else 1.0) * fuerza
	_retroceso = 0.35


func _morir() -> void:
	_muerto = true
	cuerpo.set_deferred("monitorable", false)
	Sonido.reproducir("enemigo_muere")
	_crear_efecto(EFECTO_HUMO, global_position + Vector2(0, -8))
	for i in chispas_al_morir:
		var chispa: Node2D = CHISPA.instantiate()
		chispa.persistente = false
		chispa.position = position + Vector2(randf_range(-6, 6), -12)
		get_parent().call_deferred("add_child", chispa)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.15)
	tween.tween_callback(queue_free)


func _parpadear(color: Color) -> void:
	if _material == null:
		return
	_material.set_shader_parameter("color_parpadeo", color)
	var tween := create_tween()
	tween.tween_method(func(v: float): _material.set_shader_parameter("intensidad", v), 1.0, 0.0, 0.25)


func _crear_efecto(escena: PackedScene, posicion: Vector2) -> void:
	var efecto: Node2D = escena.instantiate()
	get_parent().add_child(efecto)
	efecto.global_position = posicion


func _jugador() -> Slania:
	return get_tree().get_first_node_in_group("jugador") as Slania
