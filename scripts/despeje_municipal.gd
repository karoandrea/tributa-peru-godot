extends Control

signal completado
const N := 7
const TILE := 66
const ORIGEN := Vector2(20,38)
const CREMA := Color("#fff1d7")
const ORO := Color("#ffd078")
const TINTA := Color("#143748")
const CAJA := preload("res://assets/chest.png")
var avatar: Texture2D
var persona: Vector2i
var salida: Vector2i
var cajas: Array[Vector2i]
var depositos: Array[Vector2i]
var muros: Array[Vector2i]
var historial: Array = []
var mirando := 0
var animacion := 1.0
var origen_actor := Vector2.ZERO
var caja_animada := -1
var origen_caja := Vector2.ZERO
var aviso := ""
var terminado := false

func _ready() -> void:
	custom_minimum_size = Vector2(805,300)
	mouse_filter = Control.MOUSE_FILTER_STOP
	avatar = load("res://assets/mision/%s.png" % RutaT2.personaje)
	var reflejo := randi_range(0,1) == 1
	var arriba := randi_range(0,1)*2
	persona = Vector2i(6 if reflejo else 0,1)
	salida = Vector2i(6-persona.x,1)
	cajas = [Vector2i(2,1),Vector2i(4,1)]
	depositos = [Vector2i(2,arriba),Vector2i(4,2-arriba)]
	muros = [Vector2i(0,arriba),Vector2i(6,2-arriba)]
	queue_redraw()

func mover(dir: Vector2i) -> void:
	if terminado or absi(dir.x)+absi(dir.y)!=1: return
	var destino := persona+dir
	var tablero := Rect2i(0,0,N,3)
	if not tablero.has_point(destino) or destino in muros: return
	var caja := cajas.find(destino)
	var nuevo := destino+dir
	if caja >= 0 and (not tablero.has_point(nuevo) or nuevo in muros or nuevo in cajas):
		aviso = "Caja bloqueada. Rodea la caja o deshaz tu último paso."
		queue_redraw()
		return
	origen_actor = Vector2(persona)
	origen_caja = Vector2(destino)
	caja_animada = caja
	animacion = 0.0
	mirando = {Vector2i.DOWN:0, Vector2i.LEFT:1, Vector2i.RIGHT:2, Vector2i.UP:3}[dir]
	historial.append([persona,cajas.duplicate()])
	if caja >= 0: cajas[caja] = nuevo
	persona = destino
	aviso = ""
	if persona == salida:
		if guardadas() == 2:
			terminado = true
			completado.emit()
			return
		aviso = "Lleva las dos cajas a las marcas antes de salir."
	queue_redraw()

func guardadas() -> int:
	return int(cajas[0] in depositos)+int(cajas[1] in depositos)

func deshacer() -> void:
	if terminado or historial.is_empty(): return
	animacion = 1.0
	var previo: Array = historial.pop_back()
	persona = previo[0]
	cajas.assign(previo[1])
	aviso = ""
	queue_redraw()

func _input(event: InputEvent) -> void:
	if terminado or not is_visible_in_tree(): return
	if not event is InputEventKey or not event.pressed or event.echo: return
	var direcciones := {KEY_LEFT:Vector2i.LEFT,KEY_RIGHT:Vector2i.RIGHT,KEY_UP:Vector2i.UP,KEY_DOWN:Vector2i.DOWN}
	if direcciones.has(event.keycode):
		get_viewport().set_input_as_handled()
		mover(direcciones[event.keycode])
	elif event.keycode == KEY_BACKSPACE:
		get_viewport().set_input_as_handled()
		deshacer()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if Rect2(514,166,195,45).has_point(event.position): deshacer()
		else: mover(Vector2i(((event.position-ORIGEN)/TILE).floor())-persona)

func texto(pos: Vector2, t: String, tam: int, col: Color) -> void:
	draw_string(ThemeDB.fallback_font,pos,t,HORIZONTAL_ALIGNMENT_LEFT,-1,tam,col)

func _process(delta: float) -> void:
	if animacion < 1:
		animacion = minf(1,animacion+delta*7)
		queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0,0,size.x,248),TINTA.darkened(0.22))
	texto(Vector2(20,26),"Plano del almacén",19,ORO)
	for y in 3:
		for x in N:
			var celda := Vector2i(x,y)
			var p := ORIGEN+Vector2(celda)*TILE
			var rect := Rect2(p+Vector2.ONE,Vector2(TILE-2,TILE-2))
			draw_rect(rect,Color("#365565") if celda in muros else Color("#a9c4b3") if y == 1 else Color("#d9cfaa"))
			if celda in depositos:
				draw_rect(rect.grow(-4),Color("#127466"),false,4)
				draw_circle(rect.get_center(),8,Color("#127466"))
			if celda == salida: texto(p+Vector2(4,37),"SALIDA",15,TINTA)
	for i in cajas.size():
		var c := Vector2(cajas[i])
		if i == caja_animada: c = origen_caja.lerp(c,animacion)
		draw_texture_rect(CAJA,Rect2(ORIGEN+c*TILE+Vector2(9,9),Vector2(48,48)),false)
	var p_actor := origen_actor.lerp(Vector2(persona),animacion)
	var frame := 1 if animacion >= 1 else int(animacion*3)
	draw_texture_rect_region(avatar,Rect2(ORIGEN+p_actor*TILE,Vector2(TILE,TILE)),Rect2(frame*96,mirando*96,96,96))
	texto(Vector2(514,75),"Cajas guardadas: %d / 2" % guardadas(),21,ORO)
	texto(Vector2(514,113),"Marca verde = depósito",17,CREMA)
	texto(Vector2(514,142),"Empuja desde atrás.",17,CREMA)
	draw_rect(Rect2(514,166,195,45),Color("#275c6f"))
	texto(Vector2(535,195),"Deshacer un paso",17,CREMA)
	texto(Vector2(14,274),aviso if aviso else "Usa las flechas o toca una casilla vecina. Retroceso deshace un paso.",17,ORO)
