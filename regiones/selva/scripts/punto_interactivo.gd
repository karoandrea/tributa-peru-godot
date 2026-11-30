extends Node2D
var id := ""
var title := ""
var kind := ""
var resource := ""
var marker := ""
var highlighted := false
var completed := false
var sprite: Texture2D
var clock := 0.0
var origen := Vector2.ZERO
var paso := 0.0

func setup(definition: Array) -> void:
	id = definition[0]
	title = definition[1]
	position = definition[2]
	kind = definition[3]
	resource = definition[4]
	origen = position
	clock = float(id.hash() % 71) / 10.0
	if kind in ["vecino", "historieta"]: sprite = load("res://assets/mision/vecinos/%s.png" % resource)
	if kind == "explorador": sprite = load("res://assets/mision/%s.png" % resource)

func _process(delta: float) -> void:
	clock += delta
	if kind == "explorador":
		var antes := position.x
		if not highlighted:
			position.x = move_toward(position.x, origen.x + sin(clock * 0.45) * 17.0, 11.0 * delta)
		paso = position.x - antes
	queue_redraw()

func _draw() -> void:
	if completed and id.begins_with("recycle_"): return
	if id == "capitana" and marker == "!":
		draw_texture_rect_region(preload("res://assets/mision/jaguar.png"), Rect2(-105, -65, 91, 65), Rect2(0, 0, 448, 320))
	if highlighted:
		draw_arc(Vector2.ZERO, 24, 0, TAU, 24, Color("#f8d67c"), 2)
	match kind:
		"explorador":
			var fila := 1 if paso < 0 else 2
			var frame := int(clock * 6.0) % 3
			if absf(paso) < 0.02:
				fila = 0
				frame = 1
			draw_texture_rect_region(sprite, Rect2(-32, -58, 64, 64), Rect2(frame * 96, fila * 96, 96, 96))
		"vecino", "historieta":
			var alto := 59.0 if id in ["justus", "evasif"] else 68.0
			var gesto: int = [0, 0, 1, 2, 2, 1][int(clock * (2.4 if highlighted else 1.75)) % 6]
			var respirar := 1.2 * sin(clock * 2.0)
			draw_texture_rect_region(sprite, Rect2(-alto / 2, -alto - respirar, alto, alto + respirar), Rect2(gesto * 256, 0, 256, 256))
		"light":
			draw_rect(Rect2(-3, -65, 6, 68), Color("#655e45"))
			draw_rect(Rect2(-10, -76, 20, 17), Color("#d6ba68"))
			draw_rect(Rect2(-7, -73, 14, 10), Color("#f1dd94"))
		"water":
			draw_rect(Rect2(-25, -9, 50, 16), Color("#7c8e7a"))
			draw_rect(Rect2(-16, -4, 32, 7), Color("#4b9dba"))
			draw_rect(Rect2(-3, -35, 6, 27), Color("#b6bdae"))
			draw_rect(Rect2(-3, -35, 19, 6), Color("#d4d5b8"))
		"notice":
			draw_rect(Rect2(-3, -24, 6, 28), Color("#835c36"))
			draw_rect(Rect2(-18, -46, 36, 29), Color("#f0dba6"))
			draw_string(ThemeDB.fallback_font, Vector2(-12, -25), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("#835233"))
		"cargo":
			for p in [Vector2(-22, -22), Vector2(5, -22), Vector2(-8, -44)]:
				draw_rect(Rect2(p, Vector2(25, 25)), Color("#b78d52"))
				draw_rect(Rect2(p, Vector2(25, 25)), Color("#6c5133"), false, 2)
				draw_line(p + Vector2(3, 3), p + Vector2(22, 22), Color("#785b36"), 2)
		"paper":
			draw_rect(Rect2(-9, -18, 18, 22), Color("#eee1b6"))
			for y in [-12, -7, -2]: draw_rect(Rect2(-5, y, 10, 2), Color("#96866b"))
		"plastic":
			draw_rect(Rect2(-4, -22, 8, 6), Color("#d5d7aa"))
			draw_rect(Rect2(-7, -16, 14, 22), Color("#7bb6bd"))
			draw_rect(Rect2(-7, -9, 14, 8), Color("#dae0b7"))
		"organic":
			draw_colored_polygon(PackedVector2Array([Vector2(-12, 0), Vector2(-2, -14), Vector2(13, -5), Vector2(5, 6)]), Color("#e7bc52"))
		"bin":
			draw_rect(Rect2(-15, -28, 30, 32), Color(resource).darkened(0.15))
			draw_rect(Rect2(-18, -32, 36, 7), Color(resource))
			draw_rect(Rect2(-7, -18, 14, 12), Color("#edf0cd"))
			for x in [-9, 8]: draw_rect(Rect2(x, 3, 5, 5), Color("#344b3e"))
		"crossing":
			draw_rect(Rect2(-3, -27, 6, 30), Color("#9f8c60"))
			draw_rect(Rect2(-16, -51, 32, 29), Color("#347899"))
			draw_line(Vector2(-9, -29), Vector2(9, -45), Color("#f4edcf"), 3)
	if not marker.is_empty():
		var altura := 70.0 if kind in ["vecino", "historieta", "explorador", "light"] else 48.0
		var y := -altura - 15.0 + sin(clock * 3) * 1.5
		draw_circle(Vector2(0, y), 12, Color("#e9c66c") if marker == "!" else Color("#6ebcc0"))
		draw_string(ThemeDB.fallback_font, Vector2(-12, y + 6), marker, HORIZONTAL_ALIGNMENT_CENTER, 24, 18, Color("#173c35"))
	if highlighted or kind == "bin":
		var font := ThemeDB.fallback_font
		var text := ("E · " if highlighted else "") + title
		var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		draw_rect(Rect2(-width / 2 - 6, 14, width + 12, 23), Color("#193e35"))
		draw_string(font, Vector2(-width / 2, 30), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#ffedbf"))
