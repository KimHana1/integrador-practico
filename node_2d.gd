extends Control

@export_file("*.tscn") var escena_juego: String

@onready var titulo: Label = $VBoxContainer/Label
@onready var boton_play: Button = $VBoxContainer/Jugar
@onready var boton_salir: Button = $VBoxContainer/Salir


func _ready() -> void:
	boton_play.pressed.connect(_al_presionar_play)
	if boton_salir:
		boton_salir.pressed.connect(_al_presionar_salir)
	animar_ola_titulo()


func animar_ola_titulo() -> void:
	# Esperamos 1 frame para que el VBoxContainer calcule el tamaño y posición final
	await get_tree().process_frame
	titulo.pivot_offset = titulo.size / 2.0
	var y_inicial := titulo.position.y

	# Sube y baja suave
	var tween_pos := create_tween().set_loops()
	tween_pos.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween_pos.tween_property(titulo, "position:y", y_inicial - 10.0, 1.0)
	tween_pos.tween_property(titulo, "position:y", y_inicial, 1.0)

	# Balanceo leve (rotación desfasada para efecto de agua)
	titulo.rotation_degrees = -2.5
	var tween_rot := create_tween().set_loops()
	tween_rot.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween_rot.tween_property(titulo, "rotation_degrees", 2.5, 1.3)
	tween_rot.tween_property(titulo, "rotation_degrees", -2.5, 1.3)


func _al_presionar_play() -> void:
	if escena_juego != "":
		get_tree().change_scene_to_file(escena_juego)


func _al_presionar_salir() -> void:
	get_tree().quit()
