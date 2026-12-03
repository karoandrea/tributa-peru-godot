extends Control

var fondo: Texture2D
var terreno := Rect2()
var sitios := PackedVector2Array()
var rotulos: Array[String] = []
var jugador := Vector2.ZERO
var destino := Vector2.ZERO
var nombre := ""

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	offset_left = -205
	offset_right = -12
	offset_top = 12
	offset_bottom = 125

func ubicar(actual: Vector2, meta: Vector2, titulo: String) -> void:
	if jugador == actual and destino == meta and nombre == titulo: return
	jugador = actual
	destino = meta
	nombre = titulo
	queue_redraw()

func proyectar(p: Vector2, limites: Rect2) -> Vector2:
	var uv := (p - limites.position) / limites.size
	return Vector2(10, 30) + uv * (size - Vector2(20, 40))

func _draw() -> void:
	if terreno.size.x <= 0 or nombre.is_empty(): return
	var limites := terreno if fondo else terreno.expand(jugador).expand(destino).grow(15)
	var oro := Color("#ffd16a")
	draw_rect(Rect2(Vector2.ZERO, size), Color("#102e4b"))
	draw_rect(Rect2(Vector2.ZERO, size), oro, false, 2)
	draw_string(ThemeDB.fallback_font, Vector2(8, 19), nombre, HORIZONTAL_ALIGNMENT_LEFT, size.x - 14, 13, oro)
	draw_rect(Rect2(Vector2(7, 26), size - Vector2(14, 33)), Color("#34645a"))
	if fondo: draw_texture_rect(fondo,Rect2(Vector2(10,30),size-Vector2(20,40)),false)
	for sitio in sitios:
		draw_rect(Rect2(proyectar(sitio, limites) - Vector2(2, 2), Vector2(4, 4)), Color("#97bca1"))
	var inicio := proyectar(jugador, limites)
	var fin := proyectar(destino, limites)
	draw_line(inicio, fin, oro, 2)
	var dir := inicio.direction_to(fin)
	if inicio.distance_to(fin) > 9:
		draw_colored_polygon(PackedVector2Array([fin, fin-dir*10+dir.orthogonal()*4, fin-dir*10-dir.orthogonal()*4]), oro)
	draw_arc(fin, 5, 0, TAU, 18, oro, 2)
	draw_circle(inicio, 4, Color.WHITE)
	for i in mini(rotulos.size(),sitios.size()):
		if rotulos[i] != nombre: continue
		var pos := proyectar(sitios[i],limites)
		var ancho := ThemeDB.fallback_font.get_string_size(rotulos[i],HORIZONTAL_ALIGNMENT_LEFT,-1,10).x
		var base := Vector2(clampf(pos.x-ancho/2,8,size.x-ancho-8),pos.y-6 if pos.y>49 else pos.y+13)
		draw_rect(Rect2(base-Vector2(2,10),Vector2(ancho+4,13)),Color("#102e4b"))
		draw_string(ThemeDB.fallback_font,base,rotulos[i],HORIZONTAL_ALIGNMENT_LEFT,-1,10,oro if rotulos[i]==nombre else Color.WHITE)
