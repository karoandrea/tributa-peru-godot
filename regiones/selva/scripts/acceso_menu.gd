extends Node2D

var eligiendo := false

func _ready() -> void:
	for i in RutaT2.AVATARES.size():
		var id: String = RutaT2.AVATARES[i]
		var boton := Button.new()
		boton.position = Vector2(280 + i * 212, 166)
		boton.size = Vector2(188, 239)
		boton.tooltip_text = "Jugar con " + id.capitalize()
		boton.text = id.capitalize()
		boton.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		boton.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		boton.expand_icon = true
		var vista := AtlasTexture.new()
		vista.atlas = load("res://assets/mision/%s.png" % id)
		vista.region = Rect2(96, 0, 96, 96)
		boton.icon = vista
		boton.add_theme_font_size_override("font_size", 24)
		add_child(boton)
		boton.pressed.connect(elegir.bind(id))
		if i == 0: boton.grab_focus()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_1, KEY_KP_1]: elegir("mateo")
		elif event.keycode in [KEY_2, KEY_KP_2]: elegir("clarita")

func elegir(id: String) -> void:
	if eligiendo: return
	eligiendo = true
	RutaT2.personaje = id
	RutaT2.seleccion_inicial = RutaT2.etapa == 0
	RutaT2.guardar()
	get_tree().call_deferred("change_scene_to_file", RutaT2.ETAPAS[RutaT2.etapa])

func _draw() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color("#102e4b"))
	draw_string(ThemeDB.fallback_font, Vector2(0, 83), "Misión Perú", HORIZONTAL_ALIGNMENT_CENTER, 960, 27, Color("#ffd16a"))
	draw_string(ThemeDB.fallback_font, Vector2(0, 135), "Elige tu personaje", HORIZONTAL_ALIGNMENT_CENTER, 960, 41, Color("#fdf4df"))
	draw_string(ThemeDB.fallback_font, Vector2(0, 451), "Haz clic en un personaje o pulsa 1 o 2", HORIZONTAL_ALIGNMENT_CENTER, 960, 17, Color("#fdf4df"))
