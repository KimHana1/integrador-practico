extends Label

@export var jugador: Node


func _ready() -> void:
	if jugador:
		jugador.tiempo_cambiado.connect(_actualizar_texto)


func _actualizar_texto(segundos: float) -> void:
	var total := ceili(segundos)
	var minutos := floori(total / 60.0)
	var segs := total % 60
	text = "%02d:%02d" % [minutos, segs]
