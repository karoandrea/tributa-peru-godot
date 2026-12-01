extends Area2D

const TURNO := preload("res://scripts/turno_bodega.gd")
var jugador_cerca := false
var atendiendo := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	if body.name == "Player":
		jugador_cerca = true
		HUD.mostrar_mensaje("E · Atender en el mostrador",60)

func _on_body_exited(body: Node) -> void:
	if body.name == "Player":
		jugador_cerca = false
		HUD.ocultar_mensaje()

func _unhandled_input(event: InputEvent) -> void:
	if not jugador_cerca or atendiendo or not event.is_action_pressed("INTERACTUAR"): return
	get_viewport().set_input_as_handled()
	if GameState.apertura != GameState.Apertura.ABIERTA:
		HUD.mostrar_mensaje("Primero abre tu negocio. Visita " + GameState.objetivo_apertura() + ".", 4)
	elif GameState.stock <= 0: HUD.mostrar_mensaje("Compra canastas al proveedor.")
	elif GameState.ventas_hoy >= GameState.CLIENTES_POR_DIA: HUD.mostrar_mensaje("Terminaste el turno. Vuelve a casa a descansar.")
	else:
		atendiendo = true
		HUD.ocultar_mensaje()
		var turno := TURNO.new()
		turno.terminado.connect(fin_turno)
		add_child(turno)

func fin_turno(ok: bool, detalle: String) -> void:
	atendiendo = false
	if ok and GameState.ventas_hoy == GameState.CLIENTES_POR_DIA: detalle += " Turno completo."
	HUD.mostrar_mensaje(detalle,4)
