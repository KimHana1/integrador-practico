extends CharacterBody2D

@export var velocidad: float = 40.0
@export var mira_a_la_izquierda: bool = true

var gravedad: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var direccion: int = -1
var atacando: bool = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var detector_borde: RayCast2D = $DetectorBorde
@onready var zona_muerte: Area2D = $ZonaMuerte


func _ready() -> void:
	zona_muerte.body_entered.connect(_al_tocar)
	sprite.animation_finished.connect(_al_terminar_animacion)
	sprite.sprite_frames.set_animation_loop("Attack", false)
	actualizar_orientacion()


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravedad * delta

	velocity.x = direccion * velocidad
	move_and_slide()

	var sin_suelo_adelante: bool = is_on_floor() and not detector_borde.is_colliding()
	if is_on_wall() or sin_suelo_adelante:
		girar()

	actualizar_animacion()


func actualizar_animacion() -> void:
	if atacando:
		return

	if not is_on_floor():
		sprite.play("Fall")
	elif abs(velocity.x) > 1.0:
		sprite.play("Run")
	else:
		sprite.play("Idle")


func girar() -> void:
	direccion *= -1
	actualizar_orientacion()


func actualizar_orientacion() -> void:
	detector_borde.position.x = abs(detector_borde.position.x) * direccion
	sprite.flip_h = (direccion > 0) if mira_a_la_izquierda else (direccion < 0)


func _al_tocar(cuerpo: Node2D) -> void:
	if cuerpo.has_method("matar"):
		atacando = true
		sprite.play("Attack")
		cuerpo.matar()


func _al_terminar_animacion() -> void:
	atacando = false
