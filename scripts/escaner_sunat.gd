extends Control

signal completado

const PAPEL := Color("#fff1d7")
const AZUL := Color("#12334b")
const ORO := Color("#ffd078")
const VERDE := Color("#83e0b4")
const CAMPOS := ["Titular", "Actividad", "Domicilio fiscal"]
const CENTRO := 410.0
const RADIO := 78.0
var expediente: Array
var orden := [0,1,2]
var tarjetas: Array
var seleccion := -1
var ronda := 0
var tiempo := 0.0
var aviso := ""
var terminado := false

func _ready() -> void:
	custom_minimum_size = Vector2(805,292)
	mouse_filter = Control.MOUSE_FILTER_STOP
	orden.shuffle()
	preparar()

func preparar() -> void:
	var campo: int = orden[ronda]
	var alternativas: Array = [["Nora Rojas","Pablo Solís"],["Taller mecánico","Transporte de carga"],["Calle Arena 98","Jirón Luna 14"]][campo]
	tarjetas = alternativas.duplicate()
	tarjetas.append(expediente[campo])
	tarjetas.shuffle()
	tiempo = 0
	queue_redraw()

func _process(delta: float) -> void:
	tiempo += delta
	queue_redraw()

func centro_ficha() -> float:
	return 160.0 + 500.0 * pingpong(tiempo*(0.48+ronda*0.06),1.0)

func en_lector() -> bool:
	return absf(centro_ficha()-CENTRO) <= RADIO

func escanear(fila: int) -> void:
	if terminado or fila < 0 or fila >= tarjetas.size(): return
	if tarjetas[fila] != expediente[orden[ronda]]:
		aviso = "Esa ficha pertenece a otro expediente. Compara el dato de arriba."
	elif not en_lector():
		aviso = "Espera a que el punto de la ficha entre en la franja del lector."
	else:
		ronda += 1
		if ronda == 3:
			terminado = true
			set_process(false)
			completado.emit()
			return
		aviso = "Dato registrado. Busca ahora el siguiente."
		preparar()
	queue_redraw()

func _input(event: InputEvent) -> void:
	if terminado or not is_visible_in_tree(): return
	if not event is InputEventKey or not event.pressed or event.echo: return
	var dir := preload("res://scripts/direccion.gd").paso(event.keycode)
	if dir != Vector2i.ZERO:
		get_viewport().set_input_as_handled()
		seleccion = preload("res://scripts/direccion.gd").indice(seleccion,dir,1,3)
		queue_redraw()
	elif seleccion >= 0 and event.keycode in [KEY_ENTER,KEY_KP_ENTER]:
		get_viewport().set_input_as_handled()
		escanear(seleccion)
	elif event.keycode in [KEY_1,KEY_2,KEY_3]:
		get_viewport().set_input_as_handled()
		escanear(event.keycode-KEY_1)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var fila := floori((event.position.y-51)/58.0)
		if fila in range(3):
			accept_event()
			escanear(fila)

func texto(pos: Vector2, valor: String, tam: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font,pos,valor,HORIZONTAL_ALIGNMENT_LEFT,-1,tam,color)

func _draw() -> void:
	if terminado: return
	draw_rect(Rect2(0,0,size.x,235),AZUL)
	texto(Vector2(15,29),"%d / 3    ·    Busca %s:   %s" % [ronda+1,CAMPOS[orden[ronda]],expediente[orden[ronda]]],20,ORO)
	for i in 3:
		var y := 51.0+i*58
		draw_rect(Rect2(12,y,size.x-24,52),Color("#225468"))
		draw_rect(Rect2(CENTRO-RADIO,y,RADIO*2,52),Color("#34786e"))
		if seleccion == i: draw_rect(Rect2(12,y,size.x-24,52),ORO,false,3)
		texto(Vector2(24,y+32),str(i+1),20,PAPEL)
		var x := centro_ficha()
		draw_rect(Rect2(x-103,y+5,206,39),PAPEL)
		draw_string(ThemeDB.fallback_font,Vector2(x-100,y+31),tarjetas[i],HORIZONTAL_ALIGNMENT_CENTER,200,17,AZUL)
		draw_circle(Vector2(x,y+45),5,VERDE if en_lector() else ORO)
		draw_line(Vector2(CENTRO-RADIO,y),Vector2(CENTRO-RADIO,y+52),VERDE,2)
		draw_line(Vector2(CENTRO+RADIO,y),Vector2(CENTRO+RADIO,y+52),VERDE,2)
	texto(Vector2(12,261),aviso if aviso else "El punto bajo cada ficha indica cuándo puedes leerla.",17,ORO)
