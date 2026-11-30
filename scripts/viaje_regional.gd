extends Node2D

const JAGUAR := preload("res://assets/mision/jaguar.png")
const CONDOR := preload("res://assets/mision/condor.png")
@export var vuelo := false
var tiempo := 0.0
var avatar: Texture2D
var jinete: Texture2D
var continuar := Button.new()

func _ready() -> void:
	avatar = load("res://assets/mision/%s.png" % RutaT2.personaje)
	if not vuelo: jinete = load("res://assets/mision/%s_montado.png" % RutaT2.personaje)
	continuar.position = Vector2(340, 445)
	continuar.size = Vector2(280, 50)
	continuar.text = "Llegar a la Costa" if vuelo else "Llegar a la Sierra"
	continuar.pressed.connect(func(): RutaT2.avanzar(4 if vuelo else 2))
	continuar.hide()
	add_child(continuar)

func _process(delta: float) -> void:
	tiempo += delta
	if tiempo >= 2.4 and not continuar.visible:
		continuar.show()
		continuar.grab_focus()
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color("#f2d8a8") if vuelo else Color("#b7dacc"))
	draw_circle(Vector2(775, 145), 49, Color("#ffe8ad"))
	for fila in range(3):
		var suelo := 295.0 + fila * 56
		var c := [Color("#91aba1"), Color("#608a81"), Color("#3b6863")][fila] as Color
		for i in range(-1, 7):
			var x := i * 220.0 - fmod(tiempo * (8 + fila * 6), 220.0)
			draw_colored_polygon(PackedVector2Array([Vector2(x - 120, 540), Vector2(x + 80, suelo - 90), Vector2(x + 280, 540)]), c)
	draw_rect(Rect2(0, 381, 960, 159), Color("#38798b") if vuelo else Color("#836847"))
	var x := lerpf(155, 594, smoothstep(0, 2.4, tiempo))
	var y := (244.0 + sin(tiempo * 2) * 9) if vuelo else (348.0 - absf(sin(tiempo * 7.0)) * 5)
	var centro := Vector2(x, y)
	var animal := CONDOR if vuelo else JAGUAR
	var cuadro := int(tiempo * 2.6) % 2 if vuelo else int(sin(tiempo * 7.0) > 0)
	draw_texture_rect_region(animal, Rect2(centro - Vector2(112, 80), Vector2(224, 160)), Rect2(cuadro * 448, 0, 448, 320))
	if not vuelo:
		var fase := tiempo * 7.0
		# La cadera pivota sobre el centro de la manta en cada postura del jaguar.
		var silla := centro + Vector2(-13 + cuadro * 7, -19 + cuadro * 2)
		draw_set_transform(silla + Vector2(0, sin(2 * fase - 0.5) * 1.4), 0.04 * cos(fase))
		draw_texture_rect(jinete, Rect2(-45, -57, 90, 90), false)
		draw_set_transform(Vector2.ZERO)
	else:
		draw_texture_rect_region(avatar, Rect2(centro - Vector2(26, 60), Vector2(52, 59)), Rect2(96, 192, 96, 96))
	draw_rect(Rect2(0, 0, 960, 100), Color("#102e4b"))
	draw_string(ThemeDB.fallback_font, Vector2(38, 42), "El vuelo del cóndor" if vuelo else "El sendero del jaguar", HORIZONTAL_ALIGNMENT_LEFT, -1, 29, Color("#ffd16a"))
	draw_string(ThemeDB.fallback_font, Vector2(39, 77), "Sierra → Costa   ·   Rumbo al malecón" if vuelo else "Selva → Sierra   ·   Rumbo a Villa Emprende", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#fdf4df"))
