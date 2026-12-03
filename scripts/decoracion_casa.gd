extends Node2D

func _ready() -> void:
	var menu := preload("res://scripts/mejoras_bodega.gd").new()
	menu.hogar = true
	add_child(menu)
	menu.instalada.connect(queue_redraw)

func _draw() -> void:
	if "alfombra" in RutaT2.mejoras:
		draw_rect(Rect2(493,453,74,34),Color("#26685f"))
		for x in range(501,563,12):
			draw_colored_polygon(PackedVector2Array([Vector2(x,461),Vector2(x+5,470),Vector2(x,479),Vector2(x-5,470)]),Color("#ffd16a"))
	if "tapiz" in RutaT2.mejoras:
		draw_line(Vector2(532,354),Vector2(522,373),Color("#79472d"),4)
		draw_line(Vector2(566,354),Vector2(574,373),Color("#79472d"),4)
		draw_rect(Rect2(514,327,68,34),Color("#854b36"))
		draw_rect(Rect2(517,330,62,28),Color("#9bd7d1"))
		draw_circle(Vector2(561,340),6,Color("#ffda71"))
		draw_rect(Rect2(517,349,62,9),Color("#287183"))
		for x in range(522,571,13): draw_line(Vector2(x,352),Vector2(x+7,352),Color("#d4f4e8"),1)
	if "maceta" in RutaT2.mejoras:
		for i in 5:
			var p := Vector2(461+i*5,393-(i%3)*4)
			draw_line(p+Vector2(0,18),p,Color("#398063"),2)
			draw_line(p+Vector2(0,14),p+Vector2(4,9),Color("#52895d"),2)
			draw_circle(p,4,Color("#da8764"))
			draw_circle(p,2,Color("#ffdc87"))
		draw_colored_polygon(PackedVector2Array([Vector2(455,407),Vector2(487,407),Vector2(484,421),Vector2(459,421)]),Color("#955c40"))
		draw_rect(Rect2(453,406,35,4),Color("#c98459"))
