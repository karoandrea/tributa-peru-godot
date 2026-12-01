extends Area2D

@export var municipal := false
var cerca := false

func _ready() -> void:
	body_entered.connect(proximidad.bind(true))
	body_exited.connect(proximidad.bind(false))

func proximidad(cuerpo: Node, dentro: bool) -> void:
	if cuerpo.name != "Player": return
	cerca = dentro
	if dentro: HUD.mostrar_mensaje("E · " + ("Ventanilla de licencias" if municipal else "Orientación SUNAT"), 8)
	else: HUD.ocultar_mensaje()

func _unhandled_input(event: InputEvent) -> void:
	if not cerca or not event.is_action_pressed("INTERACTUAR"): return
	get_viewport().set_input_as_handled()
	if municipal and GameState.apertura == 0:
		HUD.mostrar_mensaje("Trae la ficha RUC de la bodega. Te esperan en SUNAT.", 5)
	elif GameState.apertura > int(municipal):
		HUD.mostrar_mensaje("Tu bodega ya tiene licencia. Puedes vender." if municipal else "Ficha RUC lista. La licencia se tramita en la municipalidad.", 5)
	else:
		var mesa := preload("res://scripts/expediente_costa.gd").new()
		mesa.municipal = municipal
		add_child(mesa)
