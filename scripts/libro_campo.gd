extends CanvasLayer

# Región, título, enseñanza, ubicación.
const PAGINAS := {
	"boleta": ["Selva","Tu boleta","La boleta deja constancia de una venta al consumidor final. Compara el producto, la cantidad y el total con lo que compraste.","En el camino del colegio"],
	"importe": ["Selva","El total de la compra","Multiplica la cantidad por el precio de una unidad. Si llevas tres mangos de S/ 2, la línea de la boleta suma S/ 6.","En el mercado"],
	"ruc": ["Sierra","RUC 10 y RUC 20","El RUC tiene 11 dígitos. El de una persona natural peruana con DNI empieza por 10. El de una persona jurídica, como una sociedad, empieza por 20. Abrir una tienda por tu cuenta no te convierte en sociedad.","En la avenida de la plaza de la Sierra; también hay una copia camino a SUNAT en la Costa"],
	"domicilio": ["Sierra","Domicilio fiscal","Es la dirección que declaras ante SUNAT para fines tributarios. Al llenar una ficha, copia la dirección declarada por el titular.","Cerca del registro"],
	"sol": ["Costa","Tu Clave SOL","Es la contraseña para entrar a SUNAT Operaciones en Línea y hacer trámites. Es privada. Si otra persona te ayuda, conserva tú el control del acceso.","Camino a la oficina SUNAT"],
	"rebajas": ["Costa","Rebajas en la boleta","Revisa cada línea antes de emitir la boleta. Si vendes tres bolsas a S/ 7 y ofreces S/ 4 de rebaja por toda la línea, registra S/ 17. El total debe coincidir con lo que cobraste.","Junto a la entrada de la bodega"],
	"abonos": ["Costa","El abono y la venta","En una venta con billetera digital, revisa la operación y el importe en los movimientos de la tienda. Luego emite la boleta al consumidor final. Al cerrar el turno, cuenta esa venta una sola vez.","En la calle del proveedor"],
	"licencia": ["Costa","La licencia del local","La municipalidad otorga la licencia de funcionamiento del establecimiento. La ficha RUC identifica al contribuyente ante SUNAT. Son dos pasos distintos.","Frente a la municipalidad"]
}
var escena: Node
var region := ""
var boton := Button.new()
var velo := ColorRect.new()
var indice := VBoxContainer.new()
var encabezado := Label.new()
var contenido := Label.new()
var aviso := PanelContainer.new()
var voz := Label.new()
var cara := TextureRect.new()
var segundos := 0.0
var pausa_previa := false
var suspendidos := {}
var hojas_mapa := {}
var ultimo := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 48
	add_child(boton)
	boton.text = "Libro · L"
	boton.focus_mode = Control.FOCUS_NONE
	boton.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	boton.offset_left = -107
	boton.offset_right = -8
	boton.offset_top = -40
	boton.offset_bottom = -6
	boton.pressed.connect(alternar)
	aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(aviso)
	aviso.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	aviso.offset_left = 12
	aviso.offset_right = 448
	aviso.offset_top = -77
	aviso.offset_bottom = -8
	var fila := HBoxContainer.new()
	fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	aviso.add_child(fila)
	cara.custom_minimum_size = Vector2(48,48)
	cara.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cara.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cara.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_child(cara)
	voz.custom_minimum_size.x = 347
	voz.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	voz.add_theme_font_size_override("font_size",15)
	fila.add_child(voz)
	aviso.hide()
	add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.color = Color("#132e40")
	velo.hide()
	var mesa := HBoxContainer.new()
	velo.add_child(mesa)
	mesa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mesa.offset_left = 48
	mesa.offset_top = 72
	mesa.offset_right = -48
	mesa.offset_bottom = -64
	mesa.add_theme_constant_override("separation", 30)
	mesa.add_child(indice)
	indice.custom_minimum_size.x = 265
	var papel := PanelContainer.new()
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color("#fff0ce")
	estilo.set_content_margin_all(28)
	papel.add_theme_stylebox_override("panel",estilo)
	papel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mesa.add_child(papel)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation",18)
	papel.add_child(columna)
	columna.add_child(encabezado)
	columna.add_child(contenido)
	for texto in [encabezado,contenido]:
		texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		texto.add_theme_color_override("font_color",Color("#173648"))
	encabezado.add_theme_font_size_override("font_size",26)
	contenido.add_theme_font_size_override("font_size",21)
	var salir := Button.new()
	salir.text = "Cerrar libro · L / Esc"
	velo.add_child(salir)
	salir.position = Vector2(48,16)
	salir.pressed.connect(alternar)

func configurar(mundo: Node, zona: String) -> void:
	escena = mundo
	region = zona
	var lugares := {}
	match zona:
		"Selva": lugares = {"boleta":Vector2(545,386),"importe":Vector2(556,850)}
		"Sierra": lugares = {"ruc":Vector2(690,650),"domicilio":Vector2(1245,590)}
		"Costa":
			if mundo.scene_file_path.ends_with("/mundo.tscn"):
				lugares = {"ruc":Vector2(-135,140),"sol":Vector2(-204,151),"licencia":Vector2(392,153),"rebajas":Vector2(230,-35),"abonos":Vector2(-230,-20)}
	for id in lugares:
		if id in RutaT2.hojas: continue
		var hoja := Sprite2D.new()
		hoja.texture = preload("res://assets/paper.png")
		hoja.scale = Vector2(1.3,1.3)
		hoja.z_index = 10
		mundo.add_child(hoja)
		hoja.position = lugares[id]
		var rotulo := Label.new()
		rotulo.text = "Hoja del libro"
		rotulo.add_theme_font_size_override("font_size",11)
		rotulo.add_theme_constant_override("outline_size",4)
		rotulo.position = Vector2(-37,-28)
		hoja.add_child(rotulo)
		hojas_mapa[id] = [hoja,lugares[id]]

func _process(delta: float) -> void:
	if not is_instance_valid(escena) or velo.visible: return
	segundos = maxf(0,segundos-delta)
	aviso.visible = segundos > 0
	if hojas_mapa.is_empty(): return
	var activa := not get_tree().paused
	var jugador := Vector2.ZERO
	match region:
		"Selva":
			activa = activa and not escena.ui.modal and escena.juego == null
			jugador = escena.player.position
		"Sierra":
			activa = activa and escena.mode == ""
			jugador = escena.player
		"Costa": jugador = escena.get_node("Player/Player").global_position
	for id in hojas_mapa.keys():
		var hoja: Sprite2D = hojas_mapa[id][0]
		var lugar: Vector2 = hojas_mapa[id][1]
		hoja.visible = activa
		if region == "Sierra": hoja.position = lugar-Vector2(escena.camera)
		if activa and jugador.distance_to(lugar) <= 36:
			RutaT2.hojas.append(id)
			RutaT2.guardar()
			ultimo = id
			hoja.queue_free()
			hojas_mapa.erase(id)
			decir("", "Hoja añadida: " + PAGINAS[id][1] + ". Abre el libro con L.")

func decir(quien: String, mensaje: String) -> void:
	cara.visible = not quien.is_empty()
	if cara.visible:
		var atlas := AtlasTexture.new()
		atlas.atlas = load("res://assets/mision/vecinos/%s.png" % quien.to_lower())
		atlas.region = Rect2(256,0,256,256)
		cara.texture = atlas
	voz.text = mensaje if quien.is_empty() else quien + ": " + mensaje
	segundos = 6.5
	aviso.show()

func alternar() -> void:
	if velo.visible:
		for nodo in suspendidos:
			if is_instance_valid(nodo): nodo.process_mode = suspendidos[nodo]
		suspendidos.clear()
		get_tree().paused = pausa_previa
		velo.hide()
		return
	pausa_previa = get_tree().paused
	get_tree().paused = true
	# Algunas oficinas procesan entradas incluso con el mapa pausado.
	for n in [escena] + escena.find_children("*","Node",true,false):
		if n == escena or n.process_mode in [Node.PROCESS_MODE_ALWAYS,Node.PROCESS_MODE_WHEN_PAUSED]:
			suspendidos[n] = n.process_mode
			n.process_mode = Node.PROCESS_MODE_DISABLED
	velo.show()
	for hijo in indice.get_children():
		indice.remove_child(hijo)
		hijo.queue_free()
	var titulo := Label.new()
	titulo.text = "Libro de campo · %d/%d" % [RutaT2.hojas.size(),PAGINAS.size()]
	indice.add_child(titulo)
	var numero := 0
	for id in PAGINAS:
		numero += 1
		var b := Button.new()
		b.text = PAGINAS[id][1] if id in RutaT2.hojas else "%02d · %s · Por descubrir" % [numero,PAGINAS[id][0]]
		b.pressed.connect(leer.bind(id))
		indice.add_child(b)
	leer(ultimo if not ultimo.is_empty() else (RutaT2.hojas.back() if not RutaT2.hojas.is_empty() else "boleta"))

func leer(id: String) -> void:
	var pagina: Array = PAGINAS[id]
	var encontrada: bool = id in RutaT2.hojas
	encabezado.text = pagina[1] if encontrada else "Una hoja en " + pagina[0]
	contenido.text = pagina[2] if encontrada else "Pista para encontrarla:\n"+pagina[3]+". Acércate a la hoja para guardarla."

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	if event.keycode == KEY_L or (velo.visible and event.keycode == KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		alternar()
