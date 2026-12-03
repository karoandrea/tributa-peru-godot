extends Control
var columna_guia := VBoxContainer.new()
var hud := PanelContainer.new()
var mochila: Label
var hud_title: Label
var hud_objective: Label
var wallet: Label
var hint: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(columna_guia)
	columna_guia.position = Vector2(12, 10)
	columna_guia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	columna_guia.add_child(hud)
	var borde := hud.get_theme_stylebox("panel").duplicate() as StyleBox
	for lado in [SIDE_TOP,SIDE_BOTTOM]: borde.set_content_margin(lado,4)
	for lado in [SIDE_LEFT,SIDE_RIGHT]: borde.set_content_margin(lado,9)
	hud.add_theme_stylebox_override("panel",borde)
	resized.connect(ajustar_guia)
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
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	hint.offset_left = 18
	hint.offset_top = -30
	hint.add_theme_color_override("font_outline_color",Color("#102e4b"))
	hint.add_theme_constant_override("outline_size",3)
	add_child(hint)

func ajustar_guia() -> void:
	columna_guia.size.x = minf(520,size.x*0.53)

func make_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	return label
