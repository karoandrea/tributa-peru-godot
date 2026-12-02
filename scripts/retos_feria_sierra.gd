extends "res://scripts/taller_sierra.gd"

const CARPETAS := ["Persona", "Actividad", "Dirección"]
const FICHAS := [
	["Rosa Flores", "¿Quién atiende la bodega?"],
	["Venta de alimentos", "¿Qué hace la bodega?"],
	["Calle del Sol 12", "¿Dónde está la bodega?"]
]
const PESOS := [2,3,5]
const PEDIDOS := [10,12,13]
const VOCES := ["Maíz","Café","Papa","Cacao"]
const PRODUCTOS := [
	preload("res://assets/mision/mercado/maiz.svg"),
	preload("res://assets/mision/mercado/cafe.svg"),
	preload("res://assets/mision/mercado/papa.svg")
]
var pendientes := [0,1,2]
var llegadas: Array[float] = []
var inclinacion := -15.0
var controles: Array[Button] = []
var patron: Array[int] = []
var respuesta := 0
var reloj := 0.0
var mostrando := false
var vueltas := 0
var registro: Array[int] = []
var despachos: Array[int] = []
var diferencia := 0
var bultos := 0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	boton("Volver al mapa",Rect2(745,19,153,43),cancelar)
	match mision:
		2:
			pendientes.shuffle()
			for i in CARPETAS.size():
				casilla_boton(i, Rect2(122+i*245,327,220,64))
		3:
			for i in 3:
				casilla_boton(i,Rect2(166+i*215,277,198,70))
				controles[i].icon = PRODUCTOS[i]
				controles[i].add_theme_constant_override("icon_max_width", 55)
			boton("Retirar último",Rect2(229,370,221,45),quitar_saco)
			boton("Despachar",Rect2(510,370,221,45),verificar_peso)
		6:
			for i in 4: casilla_boton(i,Rect2(124+i*181,285,164,71))
			nuevo_pregon()
		7:
			for i in 4: casilla_boton(i,Rect2(159+(i%2)*335,192+floori(i/2.0)*99,309,80))
			nueva_revision()
	refrescar()

func casilla_boton(i: int, caja: Rect2) -> void:
	boton("",caja,elegir.bind(i))
	controles.append(get_child(-1) as Button)

func refrescar() -> void:
	for i in controles.size():
		var b := controles[i]
		match mision:
			2:
				b.text = "%d · %s" % [i+1,CARPETAS[i]]
			3: b.text = "%s · %d kg" % [["Maíz","Café","Papa"][i],PESOS[i]]
			6:
				b.text = VOCES[i]
				b.modulate = ORO if mostrando and pista_actual()==i else Color.WHITE
			7:
				var real := registro[i]-despachos[i]+(1+vueltas if i==diferencia else 0)
				b.text = "%s · entraron %d, salieron %d\nExistencias: %d" % [VOCES[i],registro[i],despachos[i],real]
	queue_redraw()

func nuevo_pregon() -> void:
	patron.clear()
	while patron.size()<4+vueltas:
		var n := randi_range(0,3)
		if patron.is_empty() or patron.back()!=n: patron.append(n)
	repetir_pregon()

func repetir_pregon() -> void:
	respuesta = 0
	reloj = -0.5
	mostrando = true

func pista_actual() -> int:
	var i := floori(reloj/0.76)
	return patron[i] if i>=0 and i<patron.size() and fmod(reloj,0.76)<0.59 else -1

func nueva_revision() -> void:
	registro.clear()
	despachos.clear()
	for i in 4:
		registro.append(randi_range(8,18)+vueltas*3)
		despachos.append(randi_range(1,7))
	diferencia = randi_range(0,3)

func _process(delta: float) -> void:
	pausa=maxf(0,pausa-delta)
	if mision == 3:
		inclinacion = move_toward(inclinacion, clampf((bultos-PEDIDOS[ronda])*1.5,-15,15), delta*70)
		for i in llegadas.size():
			llegadas[i] = minf(1.0, llegadas[i]+delta*3.2)
	if mostrando:
		reloj+=delta
		if reloj>=patron.size()*0.76: mostrando=false
		refrescar()
	queue_redraw()

func error_reto(mensaje: String) -> void:
	aviso = mensaje
	pausa = 0.65
	fallo.emit()

func elegir(i: int) -> void:
	if cerrado or pausa>0 or i<0 or i>=controles.size(): return
	match mision:
		2:
			var ficha: int = pendientes.back()
			if i != ficha:
				error_reto(["El nombre de Rosa va en Persona.", "Lo que vende la bodega va en Actividad.", "La calle y el número van en Dirección."][ficha])
				return
			pendientes.pop_back()
			if pendientes.is_empty(): ganar(); return
			aviso = "¡Ficha guardada!"
		3:
			if fichas.size()>=3: return
			fichas.append(PESOS[i])
			llegadas.append(0.0)
			bultos+=PESOS[i]
			aviso=""
		6:
			if mostrando: return
			if i!=patron[respuesta]:
				error_reto("Observa el orden otra vez.")
				repetir_pregon()
			else:
				respuesta+=1
				if respuesta==patron.size():
					vueltas+=1
					if vueltas==3: ganar(); return
					nuevo_pregon()
		7:
			if i==diferencia:
				vueltas+=1
				if vueltas==3: ganar(); return
				nueva_revision()
				aviso="Diferencia localizada."
			else: error_reto("Ese inventario coincide con la guía.")
	refrescar()

func quitar_saco() -> void:
	if not fichas.is_empty():
		bultos-=fichas.pop_back()
		llegadas.pop_back()
		aviso = ""
	queue_redraw()

func verificar_peso() -> void:
	if cerrado or pausa>0: return
	if fichas.size()==3 and bultos==PEDIDOS[ronda]: ganar()
	else: error_reto("Ajusta los tres sacos hasta equilibrar la balanza.")

func _input(event: InputEvent) -> void:
	if cerrado or not event is InputEventKey or not event.pressed or event.echo: return
	get_viewport().set_input_as_handled()
	if preload("res://scripts/direccion.gd").navegar(self,event.keycode): return
	if event.keycode==KEY_ESCAPE: cancelar(); return
	var teclas := [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6]
	if event.keycode in teclas:
		var indice := teclas.find(event.keycode)
		elegir(indice)
	elif mision==3 and event.keycode==KEY_BACKSPACE: quitar_saco()
	elif mision==3 and event.keycode in [KEY_ENTER,KEY_KP_ENTER]: verificar_peso()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),NOCHE)
	var titulo: String = {2:"Las carpetas de Luis",3:"Balanza del mercado",6:"Pregones de la feria",7:"Inspección del almacén"}[mision]
	texto(Vector2(65,57),titulo,31,ORO)
	draw_rect(TABLA,Color("#365e59"))
	match mision:
		2:
			if pendientes.is_empty(): return
			var ficha: int = pendientes.back()
			texto(Vector2(65,106),"Lee la ficha y toca la carpeta donde la guardarías.",21)
			texto(Vector2(114,188),"Ficha %d de 3" % (4-pendientes.size()),19,ORO)
			draw_rect(Rect2(167,204,626,104),CREMA)
			texto(Vector2(198,244),FICHAS[ficha][1],19,NOCHE)
			texto(Vector2(198,286),FICHAS[ficha][0],29,NOCHE)
			texto(Vector2(115,478),"También puedes elegir con las teclas 1, 2 o 3.",17)
		3:
			texto(Vector2(65,100),"Elige tres sacos que sumen el peso del pedido de Rosa.",21)
			texto(Vector2(65,129),"Puedes repetir productos. Cuando la balanza esté nivelada, pulsa Despachar.",17)
			texto(Vector2(109,186),"Pedido: %d kg     ·     Carga: %d kg     ·     Sacos: %d / 3" % [PEDIDOS[ronda],bultos,fichas.size()],23,ORO)
			dibujar_balanza()
			texto(Vector2(110,480),"Teclas 1, 2 y 3: maíz, café y papa    ·    Retroceso: retirar    ·    Enter: despachar",17)
		6:
			texto(Vector2(65,113),"Observa los puestos iluminados. Después repite el pregón en el mismo orden.",20)
			texto(Vector2(123,216),"Ronda %d / 3     ·     %s" % [vueltas+1,"Observa…" if mostrando else "Tu turno"],24,ORO)
			texto(Vector2(123,397),"Secuencia de %d puestos   ·   %d recordados" % [patron.size(),respuesta],18)
		7:
			texto(Vector2(65,113),"Compara la guía con las cajas contadas. Marca el lote que requiere revisión.",20)
			texto(Vector2(159,410),"Control %d de 3     ·     Pulsa el lote o su tecla (1–4)." % (vueltas+1),18)
	if not aviso.is_empty(): texto(Vector2(83,518),aviso,17,ORO)

func dibujar_balanza() -> void:
	var carga := Vector2(340,246+inclinacion)
	var pedido := Vector2(620,246-inclinacion)
	draw_colored_polygon(PackedVector2Array([Vector2(459,269),Vector2(501,269),Vector2(480,243)]),CREMA)
	draw_line(carga,pedido,ORO,5,true)
	for centro in [carga,pedido]:
		draw_line(centro-Vector2(55,0),centro+Vector2(55,0),CREMA,5,true)
	draw_rect(Rect2(pedido-Vector2(32,28),Vector2(64,26)),NOCHE)
	texto(pedido+Vector2(-23,-8),"%d kg" % PEDIDOS[ronda],16)
	for i in fichas.size():
		var producto := PESOS.find(fichas[i])
		var destino := carga + Vector2(-52+i*35,-32)
		var origen := Vector2(187+producto*215,281)
		var t := llegadas[i]
		var pos := origen.lerp(destino,t) - Vector2(0,sin(PI*t)*38)
		draw_texture_rect(PRODUCTOS[producto],Rect2(pos,Vector2(36,32)),false)
