extends Area2D

@export var precio_pocion: int = 5
@export var multiplicador_tiempo: float = 2.0
@export var solo_una_vez: bool = true

var jugador_cerca: Node2D = null
var pocion_vendida: bool = false

@onready var globo = $GloboTexto


func _ready() -> void:
	body_entered.connect(_al_entrar)
	body_exited.connect(_al_salir)
	globo.eligio_si.connect(_al_elegir_si)
	globo.eligio_no.connect(_al_elegir_no)


func _al_entrar(cuerpo: Node2D) -> void:
	if not (cuerpo.has_method("gastar_monedas") and cuerpo.has_method("acelerar_tiempo")):
		return

	jugador_cerca = cuerpo
	if solo_una_vez and pocion_vendida:
		globo.mostrar_mensaje("Ya no tengo más pociones.")
	else:
		globo.mostrar_pregunta("¿Querés comprar una poción?")


func _al_salir(cuerpo: Node2D) -> void:
	if cuerpo == jugador_cerca:
		jugador_cerca = null
		globo.ocultar()


func _al_elegir_si() -> void:
	if jugador_cerca == null:
		return

	if jugador_cerca.gastar_monedas(precio_pocion):
		jugador_cerca.acelerar_tiempo(multiplicador_tiempo)
		pocion_vendida = true
		globo.mostrar_mensaje("¡Acá tenés tu poción!")
	else:
		var faltan: int = maxi(precio_pocion - jugador_cerca.monedas, 1)
		if faltan == 1:
			globo.mostrar_mensaje("Te falta 1 moneda.")
		else:
			globo.mostrar_mensaje("Te faltan %d monedas." % faltan)


func _al_elegir_no() -> void:
	globo.ocultar()
