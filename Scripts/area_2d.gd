extends Area2D

@export var valor: int = 1

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	body_entered.connect(_al_tocar)
	sprite.play("gira")


func _al_tocar(cuerpo: Node2D) -> void:
	if cuerpo.has_method("agregar_moneda"):
		cuerpo.agregar_moneda(valor)
		queue_free()
