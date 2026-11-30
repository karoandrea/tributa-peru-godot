extends CanvasLayer

@onready var etiqueta = $Etiqueta
@onready var oscuro = $Oscuro
@onready var mensaje = $Mensaje
var mapa := preload("res://scripts/minimapa.gd").new()
var costa: Node
var destinos := {}
var avatar: Node2D
var id_mensaje = 0
var cambiando = false


func _ready():
	add_child(mapa)
	mapa.hide()
	oscuro.modulate.a = 0.0
	hide()
	get_tree().scene_changed.connect(_actualizar_visibilidad)

func _actualizar_visibilidad():
	var escena = get_tree().current_scene
	costa = escena
	avatar = null
	destinos.clear()
	mapa.hide()
	if escena != null and escena.scene_file_path in ["res://esenas/mundo.tscn", "res://esenas/tienda.tscn", "res://esenas/casa.tscn"]:
		avatar = escena.get_node("Player/Player")
		var archivo: String = escena.scene_file_path.get_file()
		var rutas: Dictionary = {"mundo.tscn": {"Tienda":"Area2D", "Proveedor":"Proveedor", "Casa":"Area2D2"},
			"tienda.tscn":{"Mostrador":"Mostrador", "Salida":"Area2D"}, "casa.tscn":{"Cama":"Area_cama","Salida":"Area2D"}}[archivo]
		mapa.sitios.clear()
		mapa.terreno = Rect2(avatar.global_position, Vector2.ONE)
		for sitio in rutas:
			var pos: Vector2 = escena.get_node(rutas[sitio] + "/CollisionShape2D").global_position
			destinos[sitio] = pos
			mapa.sitios.append(pos)
			mapa.terreno = mapa.terreno.expand(pos)
		mapa.terreno = mapa.terreno.grow(45)
		mapa.show()
	visible = escena != null and escena.scene_file_path.begins_with("res://esenas/")

func fundir_a_negro(duracion = 0.6):
	var t = create_tween()
	t.tween_property(oscuro, "modulate:a", 1.0, duracion)
	await t.finished

func aclarar(duracion = 0.6):
	var t = create_tween()
	t.tween_property(oscuro, "modulate:a", 0.0, duracion)
	await t.finished

func cambiar_escena(ruta, duracion = 0.4, con_estadisticas = true):
	if cambiando:
		return
	cambiando = true
	await fundir_a_negro(duracion)
	get_tree().change_scene_to_file(ruta)
	etiqueta.visible = con_estadisticas
	await get_tree().process_frame
	await get_tree().process_frame
	await aclarar(duracion)
	cambiando = false

func _process(_delta):
	if is_instance_valid(avatar):
		var descansar: bool = GameState.ventas_hoy >= GameState.CLIENTES_POR_DIA
		var objetivo := ""
		if destinos.has("Tienda"):
			objetivo = "Casa" if descansar else ("Proveedor" if GameState.stock <= 0 else "Tienda")
		elif destinos.has("Mostrador"):
			objetivo = "Salida" if descansar or GameState.stock <= 0 else "Mostrador"
		else:
			objetivo = "Cama" if descansar else "Salida"
		mapa.ubicar(avatar.global_position, destinos[objetivo], objetivo)
	etiqueta.text = "COSTA · MI NEGOCIO\nDinero: S/ %d\nDía: %d/%d   Mes: %d/%d\nStock: %d   Clientes hoy: %d/%d\nCobro a fin de mes: S/ %d" % [
		GameState.dinero,
		GameState.dia, GameState.DIAS_POR_MES,
		GameState.mes, GameState.MESES_PARA_GANAR,
		GameState.stock,
		GameState.ventas_hoy, GameState.CLIENTES_POR_DIA,
		GameState.cobro_mes
	]

func mostrar_mensaje(texto, duracion = 2.0):
	mensaje.text = texto
	id_mensaje += 1
	var mi_id = id_mensaje
	await get_tree().create_timer(duracion).timeout
	if mi_id == id_mensaje:
		mensaje.text = ""

func ocultar_mensaje():
	id_mensaje += 1
	mensaje.text = ""
