extends Node2D
## Señal de suelo. El vértice indica el punto de interacción real.
const NOCHE := Color("#102e4b")
const CREMA := Color("#fff3cf")
const ORO := Color("#ffcc64")
var titulo: String
var puerta := false

func _draw() -> void:
	var fuente := ThemeDB.fallback_font
	var ancho := fuente.get_string_size(titulo,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+22
	var caja := Rect2(-ancho/2,-45,ancho,21)
	var borde := ORO if puerta else Color("#8edbda")
	draw_rect(caja,NOCHE)
	draw_rect(caja,borde,false,1.5)
	draw_string(fuente,Vector2(caja.position.x,-30),titulo,HORIZONTAL_ALIGNMENT_CENTER,ancho,12,CREMA)
	draw_colored_polygon(PackedVector2Array([Vector2(-6,-22),Vector2(6,-22),Vector2(0,-15)]),borde)
	if puerta:
		draw_rect(Rect2(-13,-4,26,5),NOCHE)
		draw_line(Vector2(-12,-2),Vector2(12,-2),ORO,2)
