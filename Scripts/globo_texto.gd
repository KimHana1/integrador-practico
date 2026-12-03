extends PanelContainer

signal eligio_si
signal eligio_no

@onready var etiqueta: Label = $VBoxContainer/Texto
@onready var boton_si: Button = $VBoxContainer/HBoxContainer/BotonSi
@onready var boton_no: Button = $VBoxContainer/HBoxContainer/BotonNo


func _ready() -> void:
	boton_si.pressed.connect(func(): eligio_si.emit())
	boton_no.pressed.connect(func(): eligio_no.emit())
	visible = false


func mostrar_pregunta(texto: String) -> void:
	etiqueta.text = texto
	boton_si.visible = true
	boton_no.visible = true
	visible = true


func mostrar_mensaje(texto: String) -> void:
	etiqueta.text = texto
	boton_si.visible = false
	boton_no.visible = false
	visible = true


func ocultar() -> void:
	visible = false
