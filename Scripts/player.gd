extends CharacterBody2D

signal vida_cambiada(vida_actual: int, vida_maxima: int)
signal murio

@export var velocidad_max: float = 160.0
@export var aceleracion: float = 1400.0
@export var friccion: float = 1800.0
@export var saltito: float = -380.0
@export var vida_maxima: int = 100
@export var dano_pico: int = 10
@export var intervalo_dano: float = 1.0
@export var tiene_espada: bool = false

const TIEMPO_COYOTE: float = 0.1
const TIEMPO_BUFFER_SALTO: float = 0.12

var gravedad: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var coyote: float = 0.0
var buffer_salto: float = 0.0
var vida: int = 0
var espera_dano: float = 0.0
var animacion_bloqueada: bool = false
var estaba_en_suelo: bool = true
var muerto: bool = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	vida = vida_maxima
	sprite.animation_finished.connect(_al_terminar_animacion)
	vida_cambiada.emit(vida, vida_maxima)


func _physics_process(delta: float) -> void:
	if muerto:
		aplicar_gravedad(delta)
		move_and_slide()
		return

	aplicar_gravedad(delta)
	actualizar_temporizadores(delta)
	saltar()
	mover_horizontal(delta)
	acciones()
	move_and_slide()
	revisar_aterrizaje()
	revisar_picos()
	actualizar_animacion()


func aplicar_gravedad(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravedad * delta


func actualizar_temporizadores(delta: float) -> void:
	espera_dano = max(espera_dano - delta, 0.0)

	if is_on_floor():
		coyote = TIEMPO_COYOTE
	else:
		coyote -= delta

	if Input.is_action_just_pressed("saltar"):
		buffer_salto = TIEMPO_BUFFER_SALTO
	else:
		buffer_salto -= delta


func saltar() -> void:
	if buffer_salto > 0.0 and coyote > 0.0:
		velocity.y = saltito
		buffer_salto = 0.0
		coyote = 0.0

	if Input.is_action_just_released("saltar") and velocity.y < 0.0:
		velocity.y *= 0.5


func mover_horizontal(delta: float) -> void:
	var direccion: float = Input.get_axis("izq", "der")

	if direccion != 0.0:
		velocity.x = move_toward(velocity.x, direccion * velocidad_max, aceleracion * delta)
		sprite.flip_h = direccion < 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, friccion * delta)


func acciones() -> void:
	if animacion_bloqueada:
		return

	if Input.is_action_just_pressed("golpe"):
		iniciar_accion("Attack1")


func nombre(base: String) -> String:
	var con_espada: String = base + "Sword"
	if tiene_espada and sprite.sprite_frames.has_animation(con_espada):
		return con_espada
	return base


func iniciar_accion(base: String) -> void:
	animacion_bloqueada = true
	var animacion: String = nombre(base)
	sprite.sprite_frames.set_animation_loop(animacion, false)
	sprite.play(animacion)


func _al_terminar_animacion() -> void:
	if muerto:
		get_tree().reload_current_scene.call_deferred()
		return
	animacion_bloqueada = false


func revisar_aterrizaje() -> void:
	if is_on_floor() and not estaba_en_suelo and not animacion_bloqueada:
		iniciar_accion("Ground")
	estaba_en_suelo = is_on_floor()


func actualizar_animacion() -> void:
	if animacion_bloqueada:
		return

	if not is_on_floor():
		if velocity.y < 0.0:
			sprite.play(nombre("Jump"))
		else:
			sprite.play(nombre("Fall"))
	elif abs(velocity.x) > 10.0:
		sprite.play(nombre("Run"))
	else:
		sprite.play(nombre("Idle"))


func revisar_picos() -> void:
	for i in get_slide_collision_count():
		var colision: KinematicCollision2D = get_slide_collision(i)
		var capa: TileMapLayer = colision.get_collider() as TileMapLayer
		if capa == null:
			continue

		var coords: Vector2i = capa.get_coords_for_body_rid(colision.get_collider_rid())
		var datos: TileData = capa.get_cell_tile_data(coords)
		if datos != null and datos.get_custom_data("pico"):
			recibir_dano(dano_pico)
			return


func recibir_dano(cantidad: int) -> void:
	if espera_dano > 0.0 or muerto:
		return

	espera_dano = intervalo_dano
	vida = max(vida - cantidad, 0)
	vida_cambiada.emit(vida, vida_maxima)

	if vida == 0:
		morir()
	else:
		iniciar_accion("Hit")


func morir() -> void:
	muerto = true
	velocity.x = 0.0
	sprite.sprite_frames.set_animation_loop("DeadHit", false)
	sprite.play("DeadHit")
	murio.emit()


func matar() -> void:
	if muerto:
		return

	vida = 0
	vida_cambiada.emit(vida, vida_maxima)
	morir()


func dar_espada() -> void:
	tiene_espada = true
