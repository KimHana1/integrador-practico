extends CharacterBody2D

@export var velocidad: float = 40.0
@export var mira_a_la_izquierda: bool = true
@export var distancia_patrulla: float = 100.0
@export var usar_detector_borde: bool = false

var gravedad: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var direccion: int = -1
var atacando: bool = false
var posicion_inicial_x: float
var cooldown_giro: float = 0.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var detector_borde: RayCast2D = $DetectorBorde
@onready var zona_muerte: Area2D = $ZonaMuerte


func _ready() -> void:
	motion_mode = MOTION_MODE_GROUNDED
	posicion_inicial_x = global_position.x
	zona_muerte.body_entered.connect(_al_tocar)
	sprite.animation_finished.connect(_al_terminar_animacion)
	sprite.sprite_frames.set_animation_loop("Attack", false)
	actualizar_orientacion()


func _physics_process(delta: float) -> void:
	if cooldown_giro > 0.0:
		cooldown_giro -= delta

	if not is_on_floor():
		velocity.y += gravedad * delta

	velocity.x = direccion * velocidad
	move_and_slide()
	revisar_colision_jugador()

	if cooldown_giro <= 0.0:
		var sin_suelo_adelante: bool = usar_detector_borde and is_on_floor() and not detector_borde.is_colliding()
		var limite_izquierdo: bool = direccion < 0 and global_position.x <= posicion_inicial_x - distancia_patrulla
		var limite_derecho: bool = direccion > 0 and global_position.x >= posicion_inicial_x + distancia_patrulla

		if is_on_wall() or sin_suelo_adelante or limite_izquierdo or limite_derecho:
			girar()

	actualizar_animacion()


func revisar_colision_jugador() -> void:
	for i in get_slide_collision_count():
		var colision := get_slide_collision(i)
		var cuerpo := colision.get_collider()
		if cuerpo != null and cuerpo.has_method("matar"):
			_al_tocar(cuerpo)
			return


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
	cooldown_giro = 0.15
	actualizar_orientacion()


func actualizar_orientacion() -> void:
	detector_borde.position.x = abs(detector_borde.position.x) * direccion
	detector_borde.force_raycast_update()
	sprite.flip_h = (direccion > 0) if mira_a_la_izquierda else (direccion < 0)


func _al_tocar(cuerpo: Node2D) -> void:
	if cuerpo.has_method("matar"):
		if not atacando:
			atacando = true
			sprite.play("Attack") #ya no doy massssssssss, estoy heca perxaaaa
		cuerpo.matar()


func _al_terminar_animacion() -> void:
	atacando = false
