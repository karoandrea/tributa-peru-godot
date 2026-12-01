extends CanvasLayer

var municipal := false
var paso := 0
var local: String
var titular: String
var fondo := ColorRect.new()
var opciones: Array = []
var respuesta := ""
var botones := VBoxContainer.new()
var titulo := Label.new()
var consigna := Label.new()
var ficha := Label.new()
var aviso := Label.new()
var plano := GridContainer.new()
var posicion := 0
var huellas := [0]
var salida := 0
var bloques: Array = []
var cerrado := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 16
	get_tree().paused = true
	var rng := GameState.azar_costa(5,0)
	local = ["Calle Las Redes 24","Jirón del Faro 16","Pasaje Coral 38","Avenida del Puerto 52"][rng.randi_range(0,3)]
	titular = ["Rosa Flores","Elena Díaz","Lucía Ríos","Diego Vega"][rng.randi_range(0,3)]
	var corredor := rng.randi_range(1,3)
	posicion = 0
	salida = 14
	for i in 15:
		var fila := floori(i/5.0)
		var col := i%5
		if (fila == 0 and col > corredor) or (fila == 1 and col != corredor) or (fila == 2 and col < corredor):
			bloques.append(i)
	fondo.color = Color("#143748")
	add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margen := VBoxContainer.new()
	fondo.add_child(margen)
	margen.position = Vector2(64,30)
	margen.size = Vector2(832,475)
	margen.add_theme_constant_override("separation",10)
	for item in [titulo,ficha,consigna,botones,plano,aviso]:
		margen.add_child(item)
	titulo.add_theme_font_size_override("font_size",29)
	titulo.modulate = Color("#ffd273")
	ficha.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	consigna.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso.modulate = Color("#ffd273")
	plano.columns = 5
	var salir := Button.new()
	salir.text = "Volver · Esc"
	salir.position = Vector2(792,24)
	salir.size = Vector2(132,43)
	fondo.add_child(salir)
	salir.pressed.connect(cerrar)
	mostrar()

func limpiar(grupo: Control) -> void:
	for hijo in grupo.get_children():
		grupo.remove_child(hijo)
		hijo.queue_free()

func mostrar() -> void:
	limpiar(botones)
	limpiar(plano)
	aviso.text = ""
	titulo.text = "Municipalidad · Licencias" if municipal else "SUNAT · Centro de servicios"
	ficha.text = "Expediente de la bodega familiar\nTitular: %s   ·   Local: %s" % [titular,local]
	if paso == 3:
		consigna.text = "Licencia de funcionamiento otorgada en la simulación. Para este local de riesgo bajo, la inspección de seguridad es posterior. ¡Abre la caja y recibe a tu primer cliente!" if municipal else "Ficha RUC lista. Ya identificaste al negocio ante SUNAT. Lleva la ficha al módulo de licencias de la municipalidad."
		agregar("Volver al barrio" if municipal else "Seguir el minimapa", cerrar)
		return
	if municipal:
		match paso:
			0: tarjetas("El local fue clasificado de riesgo bajo. Adjunta a la solicitud los datos del negocio que registraste.", "%s · %s" % [titular,local], ["Proveedor · Muelle 7", "%s · otro domicilio" % titular])
			1:
				consigna.text = "Prepara el local para la declaración de seguridad. Traza una ruta libre desde CAJA hasta SALIDA tocando casillas vecinas."
				for i in 15:
					var b := Button.new()
					b.custom_minimum_size = Vector2(133,46)
					b.text = "Estante" if i in bloques else ("Estás aquí" if i == posicion else ("SALIDA" if i == salida else ("CAJA" if i == 0 else "Pasillo")))
					if i == posicion:
						b.icon = load("res://assets/mision/%s.png" % RutaT2.personaje)
						b.expand_icon = true
						b.add_theme_constant_override("icon_max_width",31)
					elif i in bloques:
						b.icon = preload("res://assets/chest.png")
						b.expand_icon = true
						b.add_theme_constant_override("icon_max_width",26)
					elif i in huellas:
						b.text = "•  Paso"
						b.modulate = Color("#8be4d1")
					if i == salida: b.modulate = Color("#ffd273")
					b.disabled = i in bloques
					plano.add_child(b)
					b.pressed.connect(caminar.bind(i))
			2: tarjetas("Ruta despejada. Presenta el expediente para obtener el permiso de apertura del local.", "Solicitar licencia de funcionamiento", ["Solicitar otro RUC", "Emitir una boleta de venta"])
	else:
		match paso:
			0: tarjetas("La bodega tiene un solo local y vende a familias. Sus compras y ventas mensuales son de S/ 3 000 cada una. El titular quiere acogerse al régimen simplificado para pequeños comercios. Elige ese régimen.", "Nuevo RUS", ["Impuesto predial", "Licencia municipal"])
			1: tarjetas("Prepara la inscripción al RUC. Elige la actividad que realizará esta bodega.", "Venta minorista de alimentos", ["Transporte de pasajeros", "Fabricación de muebles"])
			2: tarjetas("La titular o el titular usa el local como domicilio fiscal. Traslada la dirección del expediente a la ficha.", local, ["Calle del Astillero 117","Muelle de Carga 80"])

func agregar(t: String, accion: Callable) -> void:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size.y = 44
	botones.add_child(b)
	b.pressed.connect(accion)

func tarjetas(leyenda: String, correcta: String, distractores: Array) -> void:
	consigna.text = leyenda
	respuesta = correcta
	opciones = distractores.duplicate()
	opciones.append(correcta)
	opciones.shuffle()
	for opcion in opciones: agregar(opcion, elegir.bind(opcion))

func elegir(opcion: String) -> void:
	if opcion != respuesta:
		aviso.text = "Revisa los datos de la bodega y la función de esta ventanilla."
		return
	avanzar()

func caminar(i: int) -> void:
	if i in bloques or absi(i%5-posicion%5)+absi(floori(i/5.0)-floori(posicion/5.0)) != 1:
		aviso.text = "Avanza por un pasillo contiguo, sin cruzar estantes."
		return
	posicion = i
	if not huellas.has(i): huellas.append(i)
	if i == salida: avanzar()
	else: mostrar()

func avanzar() -> void:
	paso += 1
	if paso == 3: GameState.acreditar(int(municipal))
	mostrar()

func cerrar() -> void:
	if cerrado: return
	cerrado = true
	get_tree().paused = false
	HUD.mostrar_mensaje("Sigue la flecha del minimapa.",3)
	queue_free()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		cerrar()
