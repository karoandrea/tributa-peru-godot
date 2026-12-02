extends Control
## Talleres de las misiones 1, 4 y 5 de la Sierra.
signal victoria
signal salir
signal fallo
const NOCHE := Color("#16384a")
const CREMA := Color("#fff0ce")
const ORO := Color("#ffd16a")
const AGUA := Color("#76d4bd")
const TABLA := Rect2(75, 151, 810, 291)
const PASO := 56
const ORIGEN := Vector2(300, 177)
const CALLEJONES := [Vector2i(1,0),Vector2i(3,0),Vector2i(3,1),Vector2i(1,2),Vector2i(2,2),Vector2i(4,2)]
const PUESTOS := [Vector2i(2,0),Vector2i(0,3),Vector2i(5,0)]
const NOMBRES := ["Orientación", "Registro", "Festival"]
const VALORES := [1, 2, 5, 10]
var mision: int
var ronda := 0
var sellos := 0
var tiempo := 0.0
var importe := 0
var fichas: Array[int] = []
var casilla := Vector2i.ZERO
var entregas := 0
var pasos := 0
const LIMITE_PASOS := 21
var cerrado := false
var aviso := ""
var pausa := 0.0
var avatar: Texture2D

func boton(texto: String, zona: Rect2, accion: Callable) -> void:
	var b := Button.new()
	b.text = texto
	b.position = zona.position
	b.size = zona.size
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(accion)
	add_child(b)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	avatar = load("res://assets/mision/%s.png" % RutaT2.personaje)
	boton("Volver al mapa",Rect2(746,19,152,43),cancelar)
	match mision:
		1: boton("Estampar sello  ·  Espacio",Rect2(326,389,308,45),estampar)
		4:
			for i in 4:
				boton("S/ %d" % VALORES[i],Rect2(174+i*156,308,138,46),agregar.bind(VALORES[i]))
			boton("Quitar última",Rect2(248,379,207,44),quitar)
			boton("Cerrar caja",Rect2(498,379,207,44),cobrar)

func cancelar() -> void:
	if cerrado: return
	cerrado = true
	salir.emit()

func ganar() -> void:
	if cerrado: return
	cerrado = true
	victoria.emit()

func _process(delta: float) -> void:
	tiempo += delta
	pausa = maxf(0, pausa-delta)
	queue_redraw()

func puntero() -> float:
	return 192 + 576 * pingpong(tiempo * (0.52 + sellos * 0.14), 1.0)

func marca() -> float:
	return [385.0, 620.0, 460.0][mini(sellos,2)]

func margen_sello() -> int:
	return 40 - 7 * sellos

func estampar() -> void:
	if cerrado or pausa > 0: return
	pausa = 0.55
	if absf(puntero()-marca()) > margen_sello():
		aviso = "Fuera de la marca. Espera la siguiente pasada."
		fallo.emit()
	else:
		sellos += 1
		aviso = "Sello alineado."
		if sellos == 3: ganar()

func agregar(valor: int) -> void:
	if cerrado: return
	if fichas.size() >= (4 if ronda == 0 else 3):
		aviso = "Bandeja llena. Retira una moneda y prueba otra combinación."
		return
	fichas.append(valor)
	importe += valor
	aviso = ""

func quitar() -> void:
	if not fichas.is_empty(): importe -= fichas.pop_back()

func cobrar() -> void:
	if cerrado or pausa > 0: return
	if importe == (18 if ronda == 0 else 9):
		ganar()
	else:
		aviso = "Revisa el impuesto y ajusta las monedas."
		pausa = 0.7
		fallo.emit()

func mover(paso: Vector2i) -> void:
	if cerrado or abs(paso.x)+abs(paso.y) != 1: return
	var destino := casilla + paso
	if not Rect2i(0,0,6,4).has_point(destino) or destino in CALLEJONES: return
	casilla = destino
	pasos += 1
	if casilla == PUESTOS[entregas]:
		entregas += 1
		if entregas == PUESTOS.size():
			ganar()
			return
	if pasos >= LIMITE_PASOS:
		pasos = 0
		entregas = 0
		casilla = Vector2i.ZERO
		aviso = "Se acabaron los pasos. Planea una ruta más corta."
		fallo.emit()

func _gui_input(event: InputEvent) -> void:
	if mision == 5 and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var destino := Vector2i(((event.position-ORIGEN)/PASO).floor())
		mover(destino-casilla)
		accept_event()

func _input(event: InputEvent) -> void:
	if cerrado or not event is InputEventKey or not event.pressed or event.echo: return
	get_viewport().set_input_as_handled()
	if mision != 5 and preload("res://scripts/direccion.gd").navegar(self,event.keycode): return
	if event.keycode == KEY_ESCAPE:
		cancelar()
		return
	match mision:
		1:
			if event.keycode in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]: estampar()
		4:
			var teclas := [KEY_1,KEY_2,KEY_3,KEY_4]
			if event.keycode in teclas: agregar(VALORES[teclas.find(event.keycode)])
			elif event.keycode == KEY_BACKSPACE: quitar()
			elif event.keycode in [KEY_ENTER,KEY_KP_ENTER]: cobrar()
		5:
			match event.keycode:
				KEY_UP, KEY_W: mover(Vector2i.UP)
				KEY_DOWN, KEY_S: mover(Vector2i.DOWN)
				KEY_LEFT, KEY_A: mover(Vector2i.LEFT)
				KEY_RIGHT, KEY_D: mover(Vector2i.RIGHT)

func texto(p: Vector2, t: String, tam: int, color: Color = CREMA) -> void:
	draw_string(ThemeDB.fallback_font,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,tam,color)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),NOCHE)
	var titulo: String = {1:"Imprenta de la plaza",4:"La caja del IGV",5:"Reparto en la feria"}[mision]
	texto(Vector2(65,57),titulo,31,ORO)
	draw_rect(TABLA,Color("#365e59"))
	match mision:
		1:
			texto(Vector2(65,112),"Estampa cada ficha cuando el sello pase por la franja dorada.",21)
			draw_rect(Rect2(148,180,664,174),CREMA)
			texto(Vector2(177,219),["Ficha de impuestos","Ficha de servicios públicos","Ficha del contribuyente"][mini(sellos,2)],24,NOCHE)
			draw_line(Vector2(190,300),Vector2(770,300),Color("#a99b7a"),5)
			draw_rect(Rect2(marca()-margen_sello(),273,2*margen_sello(),54), Color("#d5a34f"))
			var x := puntero()
			draw_rect(Rect2(x-8,239,16,24),NOCHE)
			draw_rect(Rect2(x-22,260,44,11),NOCHE)
			texto(Vector2(169,339),"Archivo de la plaza    ·    %d / 3 sellos" % sellos,16,NOCHE)
		4:
			var base := 100 if ronda == 0 else 50
			texto(Vector2(65,112),"Forma el impuesto con un máximo de %d monedas." % (4 if ronda == 0 else 3) + " Puedes retirar la última.",21)
			texto(Vector2(122,197),"Valor de venta   S/ %d        IGV del ejemplo   18 %%" % base,24)
			texto(Vector2(122,243),"Bandeja del impuesto    S/ %d" % importe,25,ORO)
			texto(Vector2(122,281),"Total con impuesto    S/ %d" % (base+importe),20)
			texto(Vector2(81,485),"Teclas 1–4: añadir    ·    Retroceso: quitar    ·    Enter: cerrar caja",17)
		5:
			texto(Vector2(65,112),"Lleva la carpeta a los tres puestos en orden. Usa las flechas o toca una casilla vecina.",18)
			for y in 4:
				for x in 6:
					var cel := Vector2i(x,y)
					var p := ORIGEN+Vector2(cel)*PASO
					var muro := cel in CALLEJONES
					draw_rect(Rect2(p+Vector2.ONE,Vector2(54,54)),Color("#a76450") if muro else Color("#e7cd9c"))
					if muro:
						for j in 4: draw_line(p+Vector2(4,7+j*12),p+Vector2(50,7+j*12),Color("#cf9472"),2)
					if cel in PUESTOS:
						var n := PUESTOS.find(cel)
						draw_circle(p+Vector2(28,28),16,AGUA if n < entregas else ORO)
						texto(p+Vector2(22,35),str(n+1),18,NOCHE)
			draw_texture_rect_region(avatar,Rect2(ORIGEN+Vector2(casilla)*PASO+Vector2(3,-3),Vector2(50,55)),Rect2(96,0,96,96))
			texto(Vector2(83,482),"Próxima entrega: "+str(NOMBRES[mini(entregas,2)])+"    ·    %d / 3    ·    Pasos restantes: %d" % [entregas,LIMITE_PASOS-pasos],20)
	if not aviso.is_empty(): texto(Vector2(83,517),aviso,17,ORO)
