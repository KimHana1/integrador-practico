extends CharacterBody2D

@export var velocidad_giro: float = 140.0
@export var aceleracion: float = 400.0
@export var radio: float = 12.0
@export var animacion_reposo: String = "Idle"
@export var animacion_giro: String = "Attack"

var gravedad: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var objetivo: Node2D = null

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var vision: Area2D = $Vision
@onready var zona_muerte: Area2D = $ZonaMuerte


func _ready() -> void:
	vision.body_entered.connect(_al_ver)
	vision.body_exited.connect(_al_perder)
	zona_muerte.body_entered.connect(_al_tocar)
	sprite.sprite_frames.set_animation_loop(animacion_giro, true)
	sprite.sprite_frames.set_animation_loop(animacion_reposo, true)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravedad * delta

	if objetivo != null:
		var direccion: float = signf(objetivo.global_position.x - global_position.x)
		velocity.x = move_toward(velocity.x, direccion * velocidad_giro, aceleracion * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, aceleracion * delta)

	move_and_slide()
	actualizar_giro(delta)
	actualizar_animacion()


func actualizar_giro(delta: float) -> void:
	sprite.rotation += velocity.x * delta / radio

	if objetivo == null and abs(velocity.x) < 5.0:
		sprite.rotation = lerp_angle(sprite.rotation, 0.0, 10.0 * delta)


func actualizar_animacion() -> void:
	var nombre: String = animacion_giro if objetivo != null else animacion_reposo
	if sprite.sprite_frames.has_animation(nombre):
		sprite.play(nombre)


func _al_ver(cuerpo: Node2D) -> void:
	if cuerpo.has_method("matar"):
		objetivo = cuerpo


func _al_perder(cuerpo: Node2D) -> void:
	if cuerpo == objetivo:
		objetivo = null


func _al_tocar(cuerpo: Node2D) -> void:
	if cuerpo.has_method("matar"):
		cuerpo.matar()
