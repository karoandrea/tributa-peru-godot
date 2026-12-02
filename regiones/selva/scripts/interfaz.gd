extends CanvasLayer
signal action_requested(action: String)
var root: Control
var columna_guia := VBoxContainer.new()
var hud := PanelContainer.new()
var mochila: Label
var hud_title: Label
var hud_objective: Label
var wallet: Label
var hint: Label
var toast_label: Label
var dialog: PanelContainer
var dialog_title: Label
const RETRATOS := {"Mateo": preload("res://assets/mision/vecinos/mateo.png"), "Clarita": preload("res://assets/mision/vecinos/clarita.png"),
	"Justus": preload("res://assets/mision/vecinos/justus.png"), "Evasif": preload("res://assets/mision/vecinos/evasif.png")}
var retrato: TextureRect
var dialog_body: RichTextLabel
var buttons: VBoxContainer
var modal := false
var allow_close := true
var actions: Array[String] = []
var toast_seconds := 0.0

func _ready() -> void:
	root = Control.new()
	root.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.add_child(columna_guia)
	columna_guia.position = Vector2(12, 10)
	columna_guia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	columna_guia.add_child(hud)
	var borde := hud.get_theme_stylebox("panel").duplicate() as StyleBox
	for lado in [SIDE_TOP,SIDE_BOTTOM]: borde.set_content_margin(lado,4)
	for lado in [SIDE_LEFT,SIDE_RIGHT]: borde.set_content_margin(lado,9)
	hud.add_theme_stylebox_override("panel",borde)
	root.resized.connect(ajustar_guia)
	var hud_box := VBoxContainer.new()
	hud_box.add_theme_constant_override("separation", 1)
	hud.add_child(hud_box)
	hud_title = make_label("SELVA · NUEVA SEMILLA", 16)
	hud_title.add_theme_color_override("font_color", Color("#ffd16a"))
	var cabecera := HBoxContainer.new()
	hud_box.add_child(cabecera)
	hud_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cabecera.add_child(hud_title)
	wallet = make_label("", 13)
	wallet.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cabecera.add_child(wallet)
	hud_objective = make_label("", 14)
	hud_objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud_box.add_child(hud_objective)
	mochila = make_label("", 13)
	mochila.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mochila.add_theme_color_override("font_color",Color("#a8e9cd"))
	hud_box.add_child(mochila)
	ajustar_guia()
	hint = make_label("WASD / flechas · E conversar · J diario · H pista · K guardar · M música · ESC pausa", 14)
	hint.position = Vector2(18, 510)
	root.add_child(hint)
	toast_label = make_label("", 16)
	toast_label.position = Vector2(22, 465)
	toast_label.add_theme_color_override("font_color", Color("#ffdf8a"))
	root.add_child(toast_label)
	var shade := ColorRect.new()
	shade.name = "Shade"
	shade.color = Color(0.02, 0.08, 0.07, 0.65)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.visible = false
	root.add_child(shade)
	dialog = PanelContainer.new()
	dialog.position = Vector2(125, 125)
	dialog.size = Vector2(710, 375)
	dialog.visible = false
	root.add_child(dialog)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	dialog.add_child(content)
	dialog_title = make_label("", 21)
	dialog_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog_title.add_theme_color_override("font_color", Color("#ffd16a"))
	content.add_child(dialog_title)
	dialog_body = RichTextLabel.new()
	dialog_body.bbcode_enabled = true
	dialog_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog_body.add_theme_constant_override("line_separation", 4)
	dialog_body.custom_minimum_size = Vector2(674, 100)
	dialog_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dialog_body.add_theme_font_size_override("normal_font_size", 17)
	var fila := HBoxContainer.new()
	fila.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(fila)
	retrato = TextureRect.new()
	retrato.custom_minimum_size = Vector2(86, 96)
	retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fila.add_child(retrato)
	dialog_body.custom_minimum_size.x = 0
	dialog_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila.add_child(dialog_body)
	buttons = VBoxContainer.new()
	buttons.add_theme_constant_override("separation", 7)
	content.add_child(buttons)
	var note := make_label("1–3 elegir · Ratón disponible · ENTER continuar · ESC cerrar", 12)
	content.add_child(note)

func make_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	return label

func show_dialog(data: Dictionary, closable: bool = true) -> void:
	if data.is_empty():
		close_dialog()
		return
	modal = true
	allow_close = closable
	root.get_node("Shade").show()
	dialog.show()
	dialog_title.text = data.get("title", "Selva")
	retrato.hide()
	for nombre in RETRATOS:
		if dialog_title.text.begins_with(nombre):
			var atlas := AtlasTexture.new()
			atlas.atlas = RETRATOS[nombre]
			atlas.region = Rect2(256, 0, 256, 256)
			retrato.texture = atlas
			retrato.show()
			break
	var cuerpo := str(data.get("body", ""))
	if not cuerpo.contains("\n"):
		cuerpo = cuerpo.replace(". ¿", ".\n¿")
	dialog_body.text = cuerpo
	dialog_body.scroll_to_line(0)
	actions.clear()
	for child in buttons.get_children():
		buttons.remove_child(child)
		child.queue_free()
	var options: Array = data.get("options", [])
	if options.is_empty(): options = [{"label": "Continuar", "action": "close"}]
	for i in range(options.size()):
		var entry: Dictionary = options[i]
		var action: String = entry["action"]
		actions.append(action)
		var button := Button.new()
		button.custom_minimum_size = Vector2(674, 43)
		button.focus_mode = Control.FOCUS_NONE
		var label := make_label("%d · %s" % [i + 1, entry["label"]], 15)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.position = Vector2(12, 3)
		label.size = Vector2(650, 37)
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if action.begins_with("hero:"):
			var icono := TextureRect.new()
			icono.texture = load("res://assets/mision/%s_retrato.png" % action.get_slice(":", 1))
			icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icono.position = Vector2(8, 2)
			icono.size = Vector2(40, 39)
			icono.mouse_filter = Control.MOUSE_FILTER_IGNORE
			button.add_child(icono)
			label.position.x = 58
			label.size.x = 604
		var alto := maxf(43.0, label.get_theme_font("font").get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, label.size.x, 15).y + 10)
		button.custom_minimum_size.y = alto
		label.size.y = alto - 6
		button.add_child(label)
		button.pressed.connect(func() -> void: action_requested.emit(action))
		buttons.add_child(button)

func close_dialog() -> void:
	modal = false
	dialog.hide()
	root.get_node("Shade").hide()
	actions.clear()

func handle_key(code: Key) -> bool:
	if not modal: return false
	# Una opción puede cambiar la escena al emitir action_requested.
	get_viewport().set_input_as_handled()
	if preload("res://scripts/direccion.gd").navegar(buttons,code): return true
	if code == KEY_ESCAPE:
		if allow_close: action_requested.emit("close")
		return true
	var index := -1
	if code in [KEY_1, KEY_KP_1]: index = 0
	if code in [KEY_2, KEY_KP_2]: index = 1
	if code in [KEY_3, KEY_KP_3]: index = 2
	if code == KEY_ENTER or code == KEY_KP_ENTER:
		if actions.size() == 1: index = 0
	if index >= 0 and index < actions.size(): action_requested.emit(actions[index])
	return true

func ajustar_guia() -> void:
	columna_guia.size.x = minf(520, root.size.x * 0.53)

func update_hud(state: RefCounted) -> void:
	var stage: int = state.mission()
	hud_title.text = "SELVA · " + ("Región completada" if stage == 5 else "%d/5 · %s" % [stage + 1, state.TITLES[stage]])
	hud_objective.text = state.objetivo_breve()
	wallet.text = "%d monedas · %d ★" % [int(state.data["coins"]), int(state.data["stars"])]
	var materiales := PackedStringArray()
	for tipo in state.residuos_en_mochila(): materiales.append(state.RESIDUOS[tipo])
	mochila.text = "En la mochila: " + " · ".join(materiales)
	mochila.visible = not materiales.is_empty()

func toast(text: String) -> void:
	toast_label.text = text
	toast_seconds = 4.0

func _process(delta: float) -> void:
	toast_seconds = maxf(0, toast_seconds - delta)
	toast_label.visible = toast_seconds > 0 and not modal
