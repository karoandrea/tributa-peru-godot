extends "res://scripts/taller_sierra.gd"

const DOCUMENTOS := ["Actividad", "Titular", "Domicilio", "Contacto", "Revisión"]
const PESOS := [2,3,5]
const PEDIDOS := [10,12,13]
const VOCES := ["Maíz","Café","Papa","Cacao"]
var tablero := [1,2,3,4,5,0]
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
			# Mezclar mediante movimientos legales garantiza una solución.
			while tablero == [1,2,3,4,5,0]:
				var anterior := -1
				for paso in 17:
					var hueco := tablero.find(0)
					var candidatos := []
					for i in 6:
						if vecino(i,hueco) and i != anterior: candidatos.append(i)
					var elegido: int = candidatos.pick_random()
					tablero[hueco] = tablero[elegido]
					tablero[elegido] = 0
					anterior = hueco
			for i in 6:
				casilla_boton(i, Rect2(144+(i%3)*227,193+floori(i/3.0)*86,213,72))
		3:
			for i in 3: casilla_boton(i,Rect2(196+i*190,289,174,57))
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

func vecino(a: int, b: int) -> bool:
	return absi(a%3-b%3)+absi(floori(a/3.0)-floori(b/3.0)) == 1

func refrescar() -> void:
	for i in controles.size():
		var b := controles[i]
		match mision:
			2:
				var n: int = tablero[i]
				b.text = "%d · %s" % [n,DOCUMENTOS[n-1]] if n else "Hueco"
				b.disabled = not vecino(i,tablero.find(0))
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
			var hueco := tablero.find(0)
			if not vecino(i,hueco): return
			tablero[hueco]=tablero[i]
			tablero[i]=0
			if tablero==[1,2,3,4,5,0]: ganar(); return
		3:
			if fichas.size()>=3: return
			fichas.append(PESOS[i])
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
	if not fichas.is_empty(): bultos-=fichas.pop_back()
	queue_redraw()

func verificar_peso() -> void:
	if cerrado or pausa>0: return
	if fichas.size()==3 and bultos==PEDIDOS[ronda]: ganar()
	else: error_reto("Ajusta los tres sacos hasta equilibrar la balanza.")

func _input(event: InputEvent) -> void:
	if cerrado or not event is InputEventKey or not event.pressed or event.echo: return
	get_viewport().set_input_as_handled()
	if event.keycode==KEY_ESCAPE: cancelar(); return
	var teclas := [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6]
	if event.keycode in teclas: elegir(teclas.find(event.keycode))
	elif mision==3 and event.keycode==KEY_BACKSPACE: quitar_saco()
	elif mision==3 and event.keycode in [KEY_ENTER,KEY_KP_ENTER]: verificar_peso()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),NOCHE)
	var titulo: String = {2:"El archivo deslizante",3:"Balanza del mercado",6:"Pregones de la feria",7:"Inspección del almacén"}[mision]
	texto(Vector2(65,57),titulo,31,ORO)
	draw_rect(TABLA,Color("#365e59"))
	match mision:
		2:
			texto(Vector2(65,113),"Ordena las fichas del 1 al 5 y deja el hueco al final. Desliza una ficha vecina.",20)
			texto(Vector2(112,406),"Teclas 1–6: posición de la ficha, de izquierda a derecha.",18)
		3:
			texto(Vector2(65,113),"Completa el pedido de Rosa con exactamente tres sacos.",21)
			texto(Vector2(109,192),"Pedido: %d kg     ·     Carga: %d kg     ·     Sacos: %d / 3" % [PEDIDOS[ronda],bultos,fichas.size()],24,ORO)
			var desnivel := clampf((bultos-PEDIDOS[ronda])*2,-20,20)
			draw_colored_polygon(PackedVector2Array([Vector2(461,273),Vector2(499,273),Vector2(480,236)]),CREMA)
			draw_line(Vector2(324,236+desnivel),Vector2(636,236-desnivel),ORO,7)
			texto(Vector2(110,480),"1–3: añadir saco    ·    Retroceso: retirar    ·    Enter: despachar",18)
		6:
			texto(Vector2(65,113),"Observa los puestos iluminados. Después repite el pregón en el mismo orden.",20)
			texto(Vector2(123,216),"Ronda %d / 3     ·     %s" % [vueltas+1,"Observa…" if mostrando else "Tu turno"],24,ORO)
			texto(Vector2(123,397),"Secuencia de %d puestos   ·   %d recordados" % [patron.size(),respuesta],18)
		7:
			texto(Vector2(65,113),"Compara la guía con las cajas contadas. Marca el lote que requiere revisión.",20)
			texto(Vector2(159,410),"Control %d de 3     ·     Pulsa el lote o su tecla (1–4)." % (vueltas+1),18)
	if not aviso.is_empty(): texto(Vector2(83,518),aviso,17,ORO)
