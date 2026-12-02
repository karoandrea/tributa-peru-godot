extends Node2D

const MAR := Color("#19686b")
const CREMA := Color("#ffedc0")
const CORAL := Color("#ce7351")
const MADERA := Color("#79513a")

func _draw() -> void:
	# Alfombra tejida en el pasillo de entrada.
	draw_rect(Rect2(957,382,164,44), MADERA)
	draw_rect(Rect2(959,384,160,40), MAR)
	for y in [387,419]:
		draw_line(Vector2(960,y),Vector2(1118,y),CREMA,2)
	for x in range(970,1116,16):
		var c := Vector2(x,404)
		draw_colored_polygon(PackedVector2Array([c+Vector2(-6,0),c+Vector2(0,-5),c+Vector2(6,0),c+Vector2(0,5)]),CORAL)
	# Friso de azulejos del malecón.
	for x in range(768,1350,12):
		draw_rect(Rect2(x,87,11,5),MAR if x % 24 == 0 else CORAL)
	if "letrero" in RutaT2.mejoras:
		draw_rect(Rect2(980,35,190,43),MADERA)
		draw_rect(Rect2(983,38,184,37),MAR)
		draw_rect(Rect2(986,41,178,31),CREMA,false,1)
		draw_string(ThemeDB.fallback_font,Vector2(987,62),"Bodega del malecón",HORIZONTAL_ALIGNMENT_CENTER,176,15,CREMA)
	if "toldos" in RutaT2.mejoras:
		for x in [779,955,1115]:
			for i in range(8):
				var tono := CREMA if i % 2 else CORAL
				draw_rect(Rect2(x+i*8,167,8,10),tono)
				draw_circle(Vector2(x+i*8+4,177),4,tono)
	if "vitrina" in RutaT2.mejoras:
		draw_rect(Rect2(1258,297,54,20),MADERA)
		draw_rect(Rect2(1260,298,50,16),Color("#9fd4ce"))
		for i in range(5):
			var fruta := Vector2(1266+9*i,309)
			draw_circle(fruta+Vector2(0,1),4.5,MADERA)
			draw_circle(fruta,4,CORAL if i%2 else Color("#ebbb54"))
			draw_circle(fruta-Vector2(1,1),1,CREMA)
			draw_line(fruta-Vector2(0,3),fruta+Vector2(2,-6),MAR,2)
		draw_line(Vector2(1261,300),Vector2(1308,300),Color.WHITE,1)
