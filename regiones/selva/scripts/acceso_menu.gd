extends Node2D

const LOGO := preload("res://assets/logo.png")
const NOMBRES := ["Selva", "el sendero del jaguar", "Sierra", "el vuelo del cóndor", "Costa · Malecón", "Costa · Bodega", "Costa · Negocio", "el tesoro de todos"]

func _ready() -> void:
	var boton := Button.new()
	boton.position = Vector2(300, 362)
	boton.size = Vector2(360, 52)
	boton.text = "Continuar en " + NOMBRES[RutaT2.etapa] if RutaT2.etapa > 0 else "Entrar a la Selva"
	add_child(boton)
	boton.pressed.connect(func(): get_tree().change_scene_to_file(RutaT2.ETAPAS[RutaT2.etapa]))
	boton.grab_focus()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color("#102e4b"))
	draw_texture_rect(LOGO, Rect2(436, 70, 88, 88), false)
	draw_string(ThemeDB.fallback_font, Vector2(0, 225), "Misión Perú", HORIZONTAL_ALIGNMENT_CENTER, 960, 54, Color("#ffd16a"))
	draw_string(ThemeDB.fallback_font, Vector2(0, 273), "El tesoro de todos", HORIZONTAL_ALIGNMENT_CENTER, 960, 25, Color("#fdf4df"))
	draw_string(ThemeDB.fallback_font, Vector2(0, 322), "1. Selva     →     2. Sierra     →     3. Costa", HORIZONTAL_ALIGNMENT_CENTER, 960, 20, Color("#ffd16a"))
