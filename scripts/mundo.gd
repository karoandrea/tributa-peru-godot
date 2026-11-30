extends Node2D

const Punto := preload("res://regiones/selva/scripts/punto_interactivo.gd")
var guias: Array[Node2D] = []

func _ready():
	for ficha in [["justus", "Justus", Vector2(144, -22)], ["evasif", "Evasif", Vector2(264, -84)]]:
		var guia := Punto.new()
		guia.setup([ficha[0], ficha[1], ficha[2], "historieta", ficha[0]])
		guia.scale = Vector2(0.65, 0.65)
		guia.z_index = 5
		add_child(guia)
		guias.append(guia)
	if GameState.tiene_spawn:
		$Player.global_position = GameState.spawn_pos
		GameState.tiene_spawn = false




func _process(_delta: float) -> void:
	for guia in guias:
		guia.highlighted = guia.global_position.distance_to($Player/Player.global_position) < 35

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("INTERACTUAR"):
		for guia in guias:
			if guia.highlighted:
				HUD.mostrar_mensaje("Justus: Revisa tu stock y sigue la marca dorada del mapa." if guia.id == "justus" else "Evasif: ¿Y si vendes sin registrar? Tú decides cómo cuidar tu negocio.", 3.5)
				get_viewport().set_input_as_handled()
				return
