extends Area2D

@export var monedas_necesarias: int = 5
@export var consumir_monedas: bool = true
@export var multiplicador_tiempo: float = 2.0


func _ready() -> void:
	body_entered.connect(_al_tocar)


func _al_tocar(cuerpo: Node2D) -> void:
	if not cuerpo.has_method("tiene_monedas") or not cuerpo.has_method("acelerar_tiempo"):
		return

	var puede_obtenerla: bool
	if consumir_monedas:
		puede_obtenerla = cuerpo.gastar_monedas(monedas_necesarias)
	else:
		puede_obtenerla = cuerpo.tiene_monedas(monedas_necesarias)

	if puede_obtenerla:
		cuerpo.acelerar_tiempo(multiplicador_tiempo)
		queue_free()
