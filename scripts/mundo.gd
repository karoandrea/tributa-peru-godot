extends Node2D

const Punto := preload("res://regiones/selva/scripts/punto_interactivo.gd")
var oferta := ConfirmationDialog.new()
var guias: Array[Node2D] = []

func _ready():
	oferta.title = "La propuesta de Evasif"
	oferta.dialog_text = "Evasif quiere ocultar una venta. ¿Aceptas su propuesta?"
	oferta.ok_button_text = "Aceptar el atajo"
	oferta.cancel_button_text = "Mantener el registro"
	oferta.confirmed.connect(func():
		var cargo := mini(8, GameState.dinero)
		GameState.dinero -= cargo
		HUD.mostrar_mensaje("Registro incompleto: −S/ %d por corregir la venta." % cargo, 4.0)
	)
	add_child(oferta)
	for ficha in [["justus", "Justus", Vector2(68, -14)], ["evasif", "Evasif", Vector2(281, -18)]]:
		var guia := Punto.new()
		guia.setup([ficha[0], ficha[1], ficha[2], "historieta", ficha[0]])
		guia.scale = Vector2(1.18, 1.18)
		guia.z_index = 5
		add_child(guia)
		guias.append(guia)
	if GameState.tiene_spawn:
		$Player.global_position = GameState.spawn_pos
		GameState.tiene_spawn = false
	var fondo: Sprite2D = $Fondo
	var limites := Rect2(fondo.global_position, fondo.texture.get_size())
	$Player/Player.preparar_ciudad(limites)
	# Cuatro paredes externas dejan todo el tablero transitable hasta el borde.
	var borde := StaticBody2D.new()
	add_child(borde)
	# El follaje al norte del malecón forma un talud continuo.
	var bosque := CollisionPolygon2D.new()
	bosque.position = fondo.position
	bosque.polygon = PackedVector2Array([Vector2(765,0),Vector2(1520,0),Vector2(1520,540),Vector2(1442,540),Vector2(1430,340),Vector2(1360,334),Vector2(1354,160),Vector2(1040,158),Vector2(805,118),Vector2(765,86)])
	borde.add_child(bosque)
	var mitad := limites.get_center()
	for x in [limites.position.x-8,limites.end.x+8]:
		agregar_pared(borde,Vector2(x,mitad.y),Vector2(16,limites.size.y+32))
	for y in [limites.position.y-8,limites.end.y+8]:
		agregar_pared(borde,Vector2(mitad.x,y),Vector2(limites.size.x+32,16))

func agregar_pared(borde: StaticBody2D, centro: Vector2, tam: Vector2) -> void:
	var rect := RectangleShape2D.new()
	rect.size = tam
	var pared := CollisionShape2D.new()
	pared.shape = rect
	pared.position = centro
	borde.add_child(pared)




func _process(_delta: float) -> void:
	for guia in guias:
		guia.highlighted = guia.global_position.distance_to($Player/Player.global_position) < 35

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("INTERACTUAR"):
		for guia in guias:
			if guia.highlighted:
				if guia.id == "evasif":
					oferta.popup_centered()
				else:
					HUD.mostrar_mensaje("Justus: Revisa tu stock y sigue la marca dorada del mapa.", 3.5)
				get_viewport().set_input_as_handled()
				return
