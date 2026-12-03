extends Area2D

@export var dano := 10

func _physics_process(_delta: float) -> void:
	for cuerpo in get_overlapping_bodies():
		if cuerpo.has_method("recibir_dano"):
			cuerpo.recibir_dano(dano)
