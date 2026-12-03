extends CanvasLayer

@onready var etiqueta = $Etiqueta
@onready var oscuro = $Oscuro
@onready var mensaje = $Mensaje
var guia := preload("res://scripts/guia_regional.gd").new()
var mapa := preload("res://scripts/minimapa.gd").new()
var costa: Node
var destinos := {}
var avatar: Node2D
var id_mensaje = 0
var cambiando = false
var ultimo_estado := PackedInt32Array()


func _ready():
	var fondo := StyleBoxFlat.new()
	fondo.bg_color = Color("#102e4b")
	fondo.set_content_margin_all(8)
	etiqueta.add_theme_stylebox_override("normal", fondo)
	etiqueta.position = Vector2(10,10)
	mensaje.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	mensaje.offset_left = 15
	mensaje.offset_right = -15
	mensaje.offset_top = -53
	mensaje.offset_bottom = -8
	mensaje.scale = Vector2.ONE
	mensaje.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(guia)
	guia.add_child(mapa)
	etiqueta.hide()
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
		var rutas: Dictionary = {"mundo.tscn": {"Tienda":"Area2D", "Proveedor":"Proveedor", "Casa":"Area2D2","SUNAT":"SUNAT","Municipalidad":"Municipalidad"},
			"tienda.tscn":{"Mostrador":"Mostrador", "Salida":"Area2D"}, "casa.tscn":{"Cama":"Area_cama","Salida":"Area2D"}}[archivo]
		mapa.fondo = null
		mapa.rotulos.clear()
		mapa.sitios.clear()
		mapa.terreno = Rect2(avatar.global_position, Vector2.ONE)
		for sitio in rutas:
			var pos: Vector2 = escena.get_node(rutas[sitio] + "/CollisionShape2D").global_position
			destinos[sitio] = pos
			mapa.sitios.append(pos)
			mapa.rotulos.append(sitio)
			var senal := preload("res://scripts/senal_costa.gd").new()
			senal.puerta = sitio in ["Tienda","Casa","Salida"]
			senal.titulo = {"Tienda":"ENTRADA · MI TIENDA","Casa":"ENTRADA · MI CASA","Salida":"SALIDA","SUNAT":"SUNAT · RUC","Municipalidad":"MUNICIPALIDAD · LICENCIAS","Proveedor":"PROVEEDOR","Mostrador":"CAJA · ATENDER","Cama":"DESCANSAR"}[sitio]
			escena.add_child(senal)
			senal.global_position = pos
			senal.z_index = 12
			mapa.terreno = mapa.terreno.expand(pos)
		mapa.terreno = mapa.terreno.grow(45)
		mapa.show()
		if archivo == "mundo.tscn":
			var fondo: Sprite2D = escena.get_node("Fondo")
			mapa.fondo = fondo.texture
			mapa.terreno = Rect2(fondo.global_position,fondo.texture.get_size())
			mostrar_mensaje("Abre la bodega familiar. Sigue el minimapa hasta " + GameState.objetivo_apertura() + "." if GameState.apertura < 2 else "Busca tu tienda en el minimapa.",5.0)
	guia.visible = is_instance_valid(avatar)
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
	guia.visible = con_estadisticas
	await get_tree().process_frame
	await get_tree().process_frame
	await aclarar(duracion)
	cambiando = false

func _process(_delta):
	if not visible: return
	if is_instance_valid(avatar):
		var descansar: bool = GameState.ventas_hoy >= GameState.CLIENTES_POR_DIA
		var objetivo := ""
		if destinos.has("Tienda"):
			objetivo = "Casa" if descansar else ("Proveedor" if GameState.stock <= 0 else "Tienda")
			if GameState.apertura < 2: objetivo = GameState.objetivo_apertura()
		elif destinos.has("Mostrador"):
			objetivo = "Salida" if descansar or GameState.stock <= 0 or GameState.apertura < 2 else "Mostrador"
		else:
			objetivo = "Cama" if descansar else "Salida"
		guia.hud_objective.text = "Sigue el minimapa hasta " + objetivo + "."
		guia.hint.text = "WASD / flechas · E interactuar · L libro"
		guia.hint.visible = destinos.has("Tienda")
		mapa.ubicar(avatar.global_position, destinos[objetivo], objetivo)
	var estado := PackedInt32Array([GameState.dinero,GameState.dia,GameState.mes,GameState.stock,GameState.ventas_hoy,GameState.cobro_mes])
	if estado == ultimo_estado: return
	ultimo_estado = estado
	guia.hud_title.text = "COSTA · Mes %d · Día %d" % [GameState.mes,GameState.dia]
	guia.wallet.text = "Caja: S/ %d" % GameState.dinero
	guia.mochila.text = "%d %s · %d/3 clientes · Cobro mensual S/ %d" % [GameState.stock,"canasta" if GameState.stock==1 else "canastas",GameState.ventas_hoy,GameState.cobro_mes]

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
