extends CanvasLayer

var municipal := false
var paso := 0
var revision_digital := 0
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
var credencial := ColorRect.new()
var superficie := ColorRect.new()
var mesa := VBoxContainer.new()
var progreso := Label.new()
var juego: Control
var cerrado := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 16
	get_tree().paused = true
	var rng := GameState.azar_costa(5,0)
	local = ["Calle Las Redes 24","Jirón del Faro 16","Pasaje Coral 38","Avenida del Puerto 52"][rng.randi_range(0,3)]
	titular = ["Rosa Flores","Elena Díaz","Lucía Ríos","Diego Vega"][rng.randi_range(0,3)]
	fondo.color = Color("#16384a")
	add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.add_child(titulo)
	titulo.position = Vector2(44,23)
	titulo.add_theme_font_size_override("font_size",29)
	titulo.add_theme_color_override("font_color",Color("#ffd16a"))
	fondo.add_child(progreso)
	progreso.position = Vector2(46,68)
	progreso.add_theme_font_size_override("font_size",17)
	credencial.color = Color("#fff0ce")
	credencial.position = Vector2(44,108)
	credencial.size = Vector2(242,338)
	fondo.add_child(credencial)
	var foto := TextureRect.new()
	var atlas := AtlasTexture.new()
	var vecino: String = {"Rosa Flores":"rosa","Elena Díaz":"elena","Lucía Ríos":"lucia","Diego Vega":"diego"}[titular]
	atlas.atlas = load("res://assets/mision/vecinos/%s.png" % vecino)
	atlas.region = Rect2(0,0,256,256)
	foto.texture = atlas
	foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	foto.position = Vector2(58,12)
	foto.size = Vector2(126,126)
	credencial.add_child(foto)
	credencial.add_child(ficha)
	ficha.position = Vector2(16,146)
	ficha.size.x = 210
	ficha.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ficha.add_theme_font_size_override("font_size",17)
	ficha.add_theme_color_override("font_color",Color("#16384a"))
	superficie.color = Color("#365e59")
	fondo.add_child(superficie)
	superficie.add_child(mesa)
	mesa.position = Vector2(20,14)
	mesa.add_theme_constant_override("separation",10)
	for item in [consigna,botones,aviso]: mesa.add_child(item)
	consigna.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	consigna.add_theme_font_size_override("font_size",19)
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso.add_theme_font_size_override("font_size",16)
	aviso.add_theme_color_override("font_color",Color("#ffd16a"))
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
	juego = null
	aviso.text = ""
	titulo.text = "Municipalidad · Licencias" if municipal else "SUNAT · Centro de servicios"
	var fases := ["Identificar el local","Despejar el pasillo","Solicitar la licencia"] if municipal else ["Elegir el régimen","Escanear la ficha","Registrar la bodega"]
	progreso.text = "Paso %d de 3   ·   %s" % [paso+1,fases[paso]] if paso < 3 else "Trámite completado"
	ficha.text = "Bodega familiar\n\nTitular\n%s\n\nLocal\n%s" % [titular,local]
	credencial.visible = paso != 1
	superficie.position = Vector2(44 if paso == 1 else 300,104)
	superficie.size = Vector2(872 if paso == 1 else 616,372 if paso == 1 else 342)
	mesa.size = Vector2(superficie.size.x-40,0)
	if paso == 3:
		consigna.text = "Licencia de funcionamiento otorgada en la simulación. Para este local de riesgo bajo, la inspección de seguridad es posterior. ¡Abre la caja y recibe a tu primer cliente!" if municipal else "Ficha RUC lista. Ya identificaste al negocio ante SUNAT. Lleva la ficha al módulo de licencias de la municipalidad."
		agregar("Volver al barrio" if municipal else "Seguir el minimapa", cerrar)
		return
	if municipal:
		match paso:
			0: tarjetas("El local fue clasificado de riesgo bajo. Adjunta a la solicitud los datos del negocio que registraste.", "%s · %s" % [titular,local], ["Proveedor · Muelle 7", "%s · otro domicilio" % titular])
			1:
				consigna.text = "Despeja el pasillo: empuja cada caja hasta un depósito verde y camina a la salida."
				iniciar_juego(preload("res://scripts/despeje_municipal.gd").new())
			2: tarjetas("Ruta despejada. Presenta el expediente para obtener el permiso de apertura del local.", "Solicitar licencia de funcionamiento", ["Solicitar otro RUC", "Emitir una boleta de venta"])
	else:
		match paso:
			0: tarjetas("La familia tiene una sola bodega. Cada mes compra por S/ 3 000 y vende por S/ 3 000 a sus vecinos. ¿Qué régimen simplificado puede elegir?", "Nuevo RUS", ["Impuesto predial", "Licencia municipal"])
			1:
				consigna.text = "Escanea tres datos de la ficha RUC. Cuando el punto entre en la franja verde, toca la fila correcta o pulsa 1, 2 o 3."
				var escaner := preload("res://scripts/escaner_sunat.gd").new()
				escaner.expediente = [titular,"Venta de alimentos",local]
				iniciar_juego(escaner)
			2:
				if revision_digital == 0:
					tarjetas("La titular es una persona natural peruana con DNI. ¿Qué ficha corresponde a su bodega? Puedes consultar el libro (L).", "Ficha personal · RUC 10…", ["Ficha de una sociedad · RUC 20…"])
				elif revision_digital == 1:
					RutaT2.interviene("Evasif","¡Dame tu Clave SOL! Yo hago el trámite por ti.")
					tarjetas("Evasif se ofrece a entrar al portal por la titular. ¿Cómo proteges el acceso?", "La titular usa su Clave SOL en privado", ["Entregarle la contraseña a Evasif","Escribir la clave en el mostrador"])
				else:
					consigna.text = "La titular puede entrar al portal con su propio acceso. Revisa el expediente antes de recoger la ficha."
					consigna.text += "\n\nActividad: venta de alimentos. Régimen: Nuevo RUS."
					agregar("Registrar la bodega y recoger la ficha RUC", avanzar)

func iniciar_juego(nuevo: Control) -> void:
	juego = nuevo
	juego.connect("completado", avanzar, CONNECT_ONE_SHOT)
	botones.add_child(juego)


func agregar(t: String, accion: Callable) -> void:
	var b := Button.new()
	b.text = t
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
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
		if not municipal and paso == 2:
			var pista := "¿Quién figura como titular: una persona con DNI o una sociedad?" if revision_digital == 0 else "La titular puede pedir orientación y escribir ella misma su contraseña."
			RutaT2.interviene("Justus",pista)
		return
	if not municipal and paso == 2 and revision_digital < 2:
		revision_digital += 1
		mostrar()
	else: avanzar()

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
	if juego == null and event is InputEventKey and event.pressed and not event.echo and preload("res://scripts/direccion.gd").navegar(botones,event.keycode):
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		cerrar()
