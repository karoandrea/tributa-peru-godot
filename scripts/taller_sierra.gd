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
const VALORES := [1, 2, 5, 10]
var mision: int
var ronda := 0
var sellos := 0
var tiempo := 0.0
var importe := 0
var fichas: Array[int] = []
var cerrado := false
var aviso := ""
var pausa := 0.0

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

const EXTREMOS := [[Vector2i(0,0),Vector2i(3,0)],[Vector2i(0,1),Vector2i(0,3)],[Vector2i(3,1),Vector2i(2,2)]]
const COLORES := [Color("#fecf64"),Color("#76ddd2"),Color("#faa4bb")]
var rutas := [[],[],[]]
var activa := -1
var cursor := Vector2i.ZERO

func extremo(i: int, lado: int) -> Vector2i:
	var cel: Vector2i = EXTREMOS[i][lado]
	return Vector2i(3-cel.x,cel.y) if ronda%2 else cel

func trazar(cel: Vector2i, iniciar: bool) -> void:
	if cerrado or not Rect2i(0,0,4,4).has_point(cel): return
	if iniciar:
		for i in 3:
			if cel in [extremo(i,0),extremo(i,1)]:
				activa = i
				rutas[i] = [cel]
				aviso = ""
				return
	if activa < 0: return
	var ruta: Array = rutas[activa]
	if Vector2i(ruta.back()).distance_squared_to(cel) != 1: return
	for i in 3:
		if i != activa and (cel in rutas[i] or cel in [extremo(i,0),extremo(i,1)]):
			aviso = "Ese cruce pertenece a otro puesto."
			return
	if cel in ruta: ruta.resize(ruta.find(cel)+1)
	else: ruta.append(cel)
	aviso = ""
	if cel in [extremo(activa,0),extremo(activa,1)] and cel != ruta.front():
		activa = -1
		for i in 3:
			if rutas[i].size()<2 or rutas[i].back() not in [extremo(i,0),extremo(i,1)]: return
		if rutas[0].size()+rutas[1].size()+rutas[2].size() < 16:
			aviso = "Hay casillas vacías. Redibuja una ruta para cubrir toda la feria."
			return
		ganar()

func _gui_input(event: InputEvent) -> void:
	if mision != 5: return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed: trazar(Vector2i(((event.position-ORIGEN)/PASO).floor()),true)
		else: activa = -1
		accept_event()
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		var desde: Vector2 = event.position-event.relative
		var muestras := maxi(1,ceili(event.relative.length()/(PASO*0.4)))
		for i in muestras:
			var punto := desde.lerp(event.position,float(i+1)/muestras)
			trazar(Vector2i(((punto-ORIGEN)/PASO).floor()),false)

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
			if event.keycode in [KEY_SPACE,KEY_ENTER]: trazar(cursor,true)
			else:
				cursor = (cursor+preload("res://scripts/direccion.gd").paso(event.keycode)).clamp(Vector2i.ZERO,Vector2i(3,3))
				trazar(cursor,false)

func texto(p: Vector2, t: String, tam: int, color: Color = CREMA) -> void:
	draw_string(ThemeDB.fallback_font,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,tam,color)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),NOCHE)
	var titulo: String = {1:"Imprenta de la plaza",4:"La caja del IGV",5:"Rutas del festival"}[mision]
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
			texto(Vector2(122,281),"Meta: S/ %d    ·    %s" % [18 if ronda == 0 else 9,"Impuesto completo" if importe == roundi(base*0.18) else ("Faltan S/ %d" % (roundi(base*0.18)-importe) if importe < base*0.18 else "Retira el exceso")],20)
			texto(Vector2(81,485),"Teclas 1–4: añadir    ·    Retroceso: quitar    ·    Enter: cerrar caja",17)
		5:
			texto(Vector2(65,112),"Une cada pareja sin cruces y cubre las 16 casillas de la feria.",21)
			for y in 4:
				for x in 4:
					draw_rect(Rect2(ORIGEN+Vector2(x,y)*PASO,Vector2(54,54)),Color("#214550"))
			for i in 3:
				var ruta: Array = rutas[i]
				for j in range(1,ruta.size()):
					draw_line(ORIGEN+Vector2(ruta[j-1])*PASO+Vector2(27,27),ORIGEN+Vector2(ruta[j])*PASO+Vector2(27,27),COLORES[i],10)
				for lado in 2:
					var centro := ORIGEN+Vector2(extremo(i,lado))*PASO+Vector2(27,27)
					draw_circle(centro,18,COLORES[i])
					texto(centro+Vector2(-6,7),str(i+1),20,NOCHE)
			draw_rect(Rect2(ORIGEN+Vector2(cursor)*PASO,Vector2(54,54)),CREMA,false,1)
			texto(Vector2(83,481),"Para rehacer una ruta, empieza en su número. Teclado: flechas o WASD y Espacio.",17)
	if not aviso.is_empty(): texto(Vector2(83,517),aviso,17,ORO)
