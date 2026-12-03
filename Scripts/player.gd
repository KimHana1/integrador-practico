extends CharacterBody2D

signal vida_cambiada(vida_actual: int, vida_maxima: int)
signal monedas_cambiadas(cantidad: int)
signal tiempo_cambiado(segundos: float)
signal murio

@export var velocidad_max := 160.0
@export var aceleracion := 1400.0
@export var friccion := 1800.0
@export var saltito := -380.0
@export var velocidad_dash := 340.0
@export var duracion_dash := 0.18
@export var espera_dash := 0.5
@export var altura_escalon := 36.0
@export var vida_maxima := 100
@export var dano_pico := 10
@export var intervalo_dano := 1.0
@export var tiene_espada := false
@export var tiempo_limite := 60.0

var gravedad: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var vida := 0
var monedas := 0
var tiempo_restante := 0.0
var velocidad_tiempo := 1.0
var coyote := 0.0
var buffer_salto := 0.0
var espera_dano := 0.0
var tiempo_dash := 0.0
var recarga_dash := 0.0
var dir_dash := 1.0
var dash_aereo := false
var doble_salto := false
var bloqueado := false
var en_suelo := true
var muerto := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	vida = vida_maxima
	tiempo_restante = tiempo_limite
	sprite.animation_finished.connect(_al_terminar_animacion)
	vida_cambiada.emit(vida, vida_maxima)
	monedas_cambiadas.emit(monedas)
	tiempo_cambiado.emit(tiempo_restante)


func _physics_process(delta: float) -> void:
	if not is_on_floor() and tiempo_dash <= 0.0:
		velocity.y += gravedad * delta
	if muerto:
		move_and_slide()
		return

	tiempo_restante = maxf(tiempo_restante - delta * velocidad_tiempo, 0.0)
	tiempo_cambiado.emit(tiempo_restante)
	if tiempo_restante <= 0.0:
		matar()
		return

	espera_dano = maxf(espera_dano - delta, 0.0)
	tiempo_dash = maxf(tiempo_dash - delta, 0.0)
	recarga_dash = maxf(recarga_dash - delta, 0.0)
	coyote = 0.1 if is_on_floor() else coyote - delta
	buffer_salto = 0.12 if Input.is_action_just_pressed("saltar") else buffer_salto - delta
	if is_on_floor():
		dash_aereo = false

	var entrada := Input.get_axis("izq", "der")
	if Input.is_action_just_pressed("dash") and recarga_dash <= 0.0 and tiempo_dash <= 0.0 and not dash_aereo and not bloqueado:
		dir_dash = entrada if entrada != 0.0 else (-1.0 if sprite.flip_h else 1.0)
		tiempo_dash = duracion_dash
		recarga_dash = espera_dash
		doble_salto = true
		dash_aereo = not is_on_floor()

	if buffer_salto > 0.0 and (coyote > 0.0 or (doble_salto and not is_on_floor())):
		if coyote <= 0.0:
			doble_salto = false
		velocity.y = saltito
		buffer_salto = 0.0
		coyote = 0.0
		tiempo_dash = 0.0
	if Input.is_action_just_released("saltar") and velocity.y < 0.0:
		velocity.y *= 0.5

	if tiempo_dash > 0.0:
		sprite.flip_h = dir_dash < 0.0
		velocity = Vector2(dir_dash * velocidad_dash, 0.0)
	elif entrada != 0.0:
		velocity.x = move_toward(velocity.x, entrada * velocidad_max, aceleracion * delta)
		sprite.flip_h = entrada < 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, friccion * delta)

	if Input.is_action_just_pressed("golpe") and not bloqueado:
		iniciar("Attack1")

	move_and_slide()

	if tiempo_dash > 0.0 and is_on_wall():
		subir_escalon()
	if is_on_floor() and not en_suelo:
		doble_salto = false
		if not bloqueado:
			iniciar("Ground")
	en_suelo = is_on_floor()

	revisar_picos()
	animar()


func subir_escalon() -> void:
	var arriba := Vector2(0.0, -altura_escalon)
	if not test_move(global_transform, arriba) and not test_move(global_transform.translated(arriba), Vector2(dir_dash * 4.0, 0.0)):
		global_position += arriba


func nombre(base: String) -> String:
	var con_espada := base + "Sword"
	return con_espada if tiene_espada and sprite.sprite_frames.has_animation(con_espada) else base


func iniciar(base: String) -> void:
	bloqueado = true
	var anim := nombre(base)
	sprite.sprite_frames.set_animation_loop(anim, false)
	sprite.play(anim)


func animar() -> void:
	if bloqueado:
		return
	var anim := "Idle"
	if tiempo_dash > 0.0 or (is_on_floor() and absf(velocity.x) > 10.0):
		anim = "Run"
	elif not is_on_floor():
		anim = "Jump" if velocity.y < 0.0 else "Fall"
	sprite.play(nombre(anim))


func _al_terminar_animacion() -> void:
	if muerto:
		get_tree().reload_current_scene.call_deferred()
	else:
		bloqueado = false


func revisar_picos() -> void:
	for i in get_slide_collision_count():
		var colision := get_slide_collision(i)
		var capa := colision.get_collider() as TileMapLayer
		if capa == null:
			continue
		var datos := capa.get_cell_tile_data(capa.get_coords_for_body_rid(colision.get_collider_rid()))
		if datos and datos.get_custom_data("pico"):
			recibir_dano(dano_pico)
			return


func recibir_dano(cantidad: int) -> void:
	if espera_dano > 0.0 or muerto:
		return
	espera_dano = intervalo_dano
	vida = maxi(vida - cantidad, 0)
	vida_cambiada.emit(vida, vida_maxima)
	if vida == 0:
		morir()
	else:
		iniciar("Hit")


func morir() -> void:
	muerto = true
	tiempo_dash = 0.0
	velocity.x = 0.0
	sprite.sprite_frames.set_animation_loop("DeadHit", false)
	sprite.play("DeadHit")
	murio.emit()


func matar() -> void:
	if not muerto:
		vida = 0
		vida_cambiada.emit(vida, vida_maxima)
		morir()


func dar_espada() -> void:
	tiene_espada = true


func agregar_moneda(cantidad: int = 1) -> void:
	monedas += cantidad
	monedas_cambiadas.emit(monedas)


func tiene_monedas(cantidad: int) -> bool:
	return monedas >= cantidad


func gastar_monedas(cantidad: int) -> bool:
	if monedas < cantidad:
		return false
	monedas -= cantidad
	monedas_cambiadas.emit(monedas)
	return true


func acelerar_tiempo(multiplicador: float = 2.0) -> void:
	velocidad_tiempo *= multiplicador
