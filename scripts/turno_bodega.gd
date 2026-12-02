extends CanvasLayer
## Una unidad de stock representa la canasta completa de un cliente.
signal terminado(vendido: bool, detalle: String)
const PAPEL := Color("#fff0ce")
const TINTA := Color("#16384a")
const MAR := Color("#365e59")
const ORO := Color("#ffd16a")
const CORAL := Color("#ff9d82")
var nombres: Array[String] = []
var clientes_hoy: Array[int] = []
var precios := [4,2,5]
const MONEDAS := [1,2,5,10]
const EFECTIVO := [preload("res://assets/mision/efectivo/soles_1.svg"), preload("res://assets/mision/efectivo/soles_2.svg"), preload("res://assets/mision/efectivo/soles_5.svg"), preload("res://assets/mision/efectivo/soles_10.svg")]
const DENOMINACIONES := ["1 sol","2 soles","5 soles","10 soles"]
var selectores: Array[Button] = []
const CLIENTES := ["Rosa", "Diego", "Valeria", "Elena", "Bruno", "Inés"]
const RETRATOS := [preload("res://assets/mision/vecinos/rosa.png"), preload("res://assets/mision/vecinos/diego.png"), preload("res://assets/mision/vecinos/valeria.png"), preload("res://assets/mision/vecinos/elena.png"), preload("res://assets/mision/vecinos/bruno.png"), preload("res://assets/mision/vecinos/ines.png")]
enum Paso { PEDIDO, VUELTO, BOLETA, ARQUEO }
var paso := Paso.PEDIDO
enum Preparacion { EMPACAR, RETIRAR, ETIQUETAR }
var preparacion := Preparacion.EMPACAR
var etiquetas: Array[int] = []
var opciones_precio: Array = []
var pedido := [1,1,1]
var empacado := [0,0,0]
var historial: Array[int] = []
var saldo_caja := [4,3,2,2]
var total := 0
var pago := 0
var vuelto := 0
var cliente := 0
var declarado := ""
var errores := 0
var reloj := 0.0
var cerrado := false
var aviso := ""
var lienzo := Control.new()
var acciones := Control.new()

func _ready() -> void:
	layer = 15
	process_mode = Node.PROCESS_MODE_ALWAYS
	cliente = GameState.ventas_hoy
	var dia_total: int = (GameState.mes-1)*GameState.DIAS_POR_MES + GameState.dia-1
	var rng := GameState.azar_costa(1,dia_total*3+cliente)
	nombres = preload("res://scripts/producto_costero.gd").surtir(rng)
	var visitas := GameState.azar_costa(6,dia_total)
	var vecinos := [0,1,2,3,4,5]
	for i in 3:
		clientes_hoy.append(vecinos.pop_at(visitas.randi_range(0,vecinos.size()-1)))
	var variante := rng.randi_range(0,2)
	for i in 3:
		pedido[i] = rng.randi_range(1,GameState.mes+1)
		precios[i] += rng.randi_range(-1,2)
		total += pedido[i] * precios[i]
	# Cada jornada usa los tres retos en un orden que depende de la partida.
	var orden := GameState.azar_costa(2,dia_total)
	preparacion = (orden.randi_range(0,2) + cliente*(1+orden.randi_range(0,1))) % 3
	if preparacion == Preparacion.RETIRAR:
		empacado = pedido.duplicate()
		empacado[variante] += 1
		empacado[(variante+1)%3] += 1
	if preparacion == Preparacion.ETIQUETAR: preparar_precios()
	pago = total + rng.randi_range(1, 10 + 6*GameState.mes)
	add_child(lienzo)
	lienzo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lienzo.draw.connect(dibujar)
	lienzo.add_child(acciones)
	get_tree().paused = true
	configurar()

func boton(t: String, caja: Rect2, accion: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.position = caja.position
	b.size = caja.size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size",17)
	b.pressed.connect(accion)
	acciones.add_child(b)
	return b

func preparar_precios() -> void:
	if etiquetas.size() >= 3: return
	var i := etiquetas.size()
	var precio: int = pedido[i]*precios[i]
	opciones_precio = [precio, precio+precios[i], maxi(1, precio-1)]
	opciones_precio.shuffle()

func configurar() -> void:
	selectores.clear()
	for b in acciones.get_children():
		acciones.remove_child(b)
		b.queue_free()
	boton("Salir · Esc",Rect2(785,22,131,43),cerrar.bind(false,"Pedido pendiente. Puedes volver a atenderlo."))
	if paso == Paso.PEDIDO:
		for i in 3:
			var rotulo: String = nombres[i] + ("  −" if preparacion == Preparacion.RETIRAR else "  +")
			if preparacion == Preparacion.ETIQUETAR:
				if etiquetas.size() == 3: break
				rotulo = "S/ %d" % opciones_precio[i]
			boton(rotulo,Rect2(324+i*191,294,168,46),elegir.bind(i))
	elif paso == Paso.VUELTO:
		for i in 4:
			var b := boton(DENOMINACIONES[i],Rect2(325+i*140,218,128,98),elegir.bind(i))
			b.icon = EFECTIVO[i]
			b.expand_icon = true
			b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			b.disabled = saldo_caja[i] == 0
			selectores.append(b)
	if paso == Paso.ARQUEO:
		for i in 10:
			boton(str(i),Rect2(325+(i%5)*58,282+floori(i/5.0)*42,52,38),digito.bind(i))
	if paso != Paso.BOLETA:
		boton("Deshacer", Rect2(326,391,158,50),deshacer)
	boton(["Entregar canasta","Entregar vuelto","Sellar boleta","Cerrar el turno"][paso], Rect2(530,391,268,50),confirmar)
	lienzo.queue_redraw()

func animar_efectivo(i: int) -> void:
	var pieza := TextureRect.new()
	pieza.texture = EFECTIVO[i]
	pieza.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pieza.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pieza.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pieza.size = Vector2(80,50)
	pieza.pivot_offset = pieza.size/2
	pieza.position = selectores[i].position + Vector2(24,4)
	lienzo.add_child(pieza)
	var vuelo := pieza.create_tween().set_parallel(true)
	vuelo.tween_property(pieza,"position",Vector2(655,165),0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	vuelo.tween_property(pieza,"rotation",0.14 if i==3 else -0.3,0.28)
	vuelo.tween_property(pieza,"scale",Vector2(0.64 if i==3 else 0.25,0.66),0.31)
	vuelo.tween_property(pieza,"modulate:a",0.0,0.15).set_delay(0.22)
	vuelo.chain().tween_callback(pieza.queue_free)

func elegir(i: int) -> void:
	if cerrado: return
	if paso == Paso.PEDIDO and i < 3:
		match preparacion:
			Preparacion.RETIRAR:
				if empacado[i] == 0: return
				empacado[i] -= 1
			Preparacion.ETIQUETAR:
				var fila := etiquetas.size()
				if fila >= 3: return
				if opciones_precio[i] != pedido[fila]*precios[fila]:
					invalidar("Multiplica las unidades de la línea por su precio.")
					return
				etiquetas.append(opciones_precio[i])
				empacado[fila] = pedido[fila]
				preparar_precios()
				configurar()
			Preparacion.EMPACAR:
				if empacado[i] >= 5: return
				empacado[i] += 1
	elif paso == Paso.VUELTO and i < 4:
		if saldo_caja[i] == 0: return
		saldo_caja[i] -= 1
		vuelto += MONEDAS[i]
		animar_efectivo(i)
		selectores[i].disabled = saldo_caja[i] == 0
	else: return
	historial.append(i)
	aviso = ""
	lienzo.queue_redraw()

func digito(n: int) -> void:
	if declarado.length()<3:
		declarado += str(n)
		lienzo.queue_redraw()
		aviso = ""

func deshacer() -> void:
	if paso == Paso.ARQUEO:
		declarado = declarado.left(-1)
		lienzo.queue_redraw()
		return
	if cerrado or historial.is_empty(): return
	var i: int = historial.pop_back()
	if paso == Paso.PEDIDO:
		match preparacion:
			Preparacion.RETIRAR: empacado[i] += 1
			Preparacion.ETIQUETAR:
				etiquetas.pop_back()
				empacado[etiquetas.size()] = 0
				preparar_precios()
				configurar()
			Preparacion.EMPACAR: empacado[i] -= 1
	elif paso == Paso.VUELTO:
		saldo_caja[i] += 1
		vuelto -= MONEDAS[i]
		selectores[i].disabled = false
	lienzo.queue_redraw()

func invalidar(texto: String) -> void:
	lienzo.queue_redraw()
	errores += 1
	aviso = texto
	if errores >= 3: cerrar(false,"El cliente pidió rehacer el pedido. Reintenta desde el mostrador.")

func turno_boleta() -> int:
	return floori(reloj / intervalo()) % 3

func intervalo() -> float:
	return 2.15 - 0.22 * (GameState.mes-1)

func confirmar() -> void:
	if cerrado: return
	match paso:
		Paso.PEDIDO:
			if empacado != pedido:
				invalidar("Revisa las cantidades de la lista.")
				return
			paso = Paso.VUELTO
		Paso.VUELTO:
			if vuelto != pago-total:
				invalidar("El vuelto debe ser el pago menos el total.")
				return
			paso = Paso.BOLETA
			reloj = 0
		Paso.BOLETA:
			if turno_boleta() != (cliente+GameState.dia)%3:
				invalidar("Comprueba el cliente y el total antes de sellar.")
				return
			if cliente+1 < GameState.CLIENTES_POR_DIA:
				registrar_venta()
				return
			paso = Paso.ARQUEO
		Paso.ARQUEO:
			var ventas := total
			for recibo in GameState.recibos_hoy: ventas += recibo.x-recibo.y
			if declarado.is_empty() or declarado.to_int()!=ventas:
				declarado = ""
				invalidar("Suma los pagos y resta los vueltos de los tres clientes.")
			else: registrar_venta()
			return
	historial.clear()
	aviso = ""
	configurar()

func registrar_venta() -> void:
	var propina := maxi(0,3-errores)
	if "vitrina" in RutaT2.mejoras: propina += 2
	if GameState.vender(total,pago):
		GameState.dinero += propina
		cerrar(true,"Boleta emitida · venta S/ %d + propina S/ %d." % [total,propina])
	else: cerrar(false,"La caja no pudo registrar la venta.")

func cerrar(ok: bool, detalle: String) -> void:
	if cerrado: return
	cerrado = true
	hide()
	get_tree().paused = false
	terminado.emit(ok,detalle)
	queue_free()

func _process(delta: float) -> void:
	if paso == Paso.BOLETA:
		reloj += delta
		lienzo.queue_redraw()

func _input(event: InputEvent) -> void:
	if cerrado or not event is InputEventKey or not event.pressed or event.echo: return
	get_viewport().set_input_as_handled()
	if preload("res://scripts/direccion.gd").navegar(acciones,event.keycode): return
	var teclas := [KEY_1,KEY_2,KEY_3,KEY_4]
	if paso == Paso.ARQUEO and event.keycode >= KEY_0 and event.keycode <= KEY_9: digito(event.keycode-KEY_0)
	elif paso == Paso.ARQUEO and event.keycode >= KEY_KP_0 and event.keycode <= KEY_KP_9: digito(event.keycode-KEY_KP_0)
	elif event.keycode in teclas: elegir(teclas.find(event.keycode))
	elif event.keycode == KEY_BACKSPACE: deshacer()
	elif event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]: confirmar()
	elif event.keycode == KEY_ESCAPE: cerrar(false,"Pedido pendiente. Puedes volver a atenderlo.")

func texto(x: float,y: float,t: String,tam: int,color: Color=PAPEL) -> void:
	lienzo.draw_string(ThemeDB.fallback_font,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_LEFT,-1,tam,color)

func dibujar() -> void:
	if cerrado: return
	lienzo.draw_rect(Rect2(Vector2.ZERO,lienzo.size),TINTA)
	texto(45,54,"Bodega del malecón",32,ORO)
	texto(46,96,"Cliente %d de 3   ·   Mes %d   ·   %s" % [cliente+1,GameState.mes,["Preparar el pedido","Cuadrar la caja","Emitir el comprobante","Arqueo del turno"][paso]],19)
	lienzo.draw_rect(Rect2(46,121,245,332),PAPEL)
	lienzo.draw_texture_rect_region(RETRATOS[clientes_hoy[cliente]],Rect2(105,132,112,112),Rect2(0,0,256,256))
	texto(72,265,CLIENTES[clientes_hoy[cliente]]+" · Pedido",21,TINTA)
	for i in 3: texto(72,301+i*31,"%d × %s   ·   S/ %d c/u" % [pedido[i],nombres[i],precios[i]],16,TINTA)
	texto(72,422,"Total    S/ %d" % total,23,TINTA)
	lienzo.draw_rect(Rect2(307,121,607,332),MAR)
	match paso:
		Paso.PEDIDO:
			if preparacion == Preparacion.ETIQUETAR:
				texto(327,162,"Etiqueta cada línea para preparar la boleta.",21)
				if etiquetas.size() < 3:
					var fila := etiquetas.size()
					preload("res://scripts/producto_costero.gd").dibujar(lienzo,fila,Vector2(371,228),nombres[fila])
					texto(420,232,"%s: %d × S/ %d = ¿cuánto?" % [nombres[fila],pedido[fila],precios[fila]],22,ORO)
				else: texto(350,238,"Tres importes listos. Entrega la canasta.",22,ORO)
				texto(327,373,"Líneas etiquetadas: %d / 3" % etiquetas.size(),17)
			else:
				texto(327,165,"Retira lo que sobra hasta igualar la lista." if preparacion == Preparacion.RETIRAR else "Arma una canasta según la lista.",22)
				for i in 3:
					var x := 406+i*191
					preload("res://scripts/producto_costero.gd").dibujar(lienzo,i,Vector2(x,222),nombres[i])
					texto(x-40,274,"Listos: %d" % empacado[i],18)
		Paso.VUELTO:
			texto(327,166,"Pago recibido: S/ %d" % pago,24,ORO)
			texto(327,210,"Vuelto en la bandeja: S/ %d" % vuelto,22)
			for i in 4:
				var x := 325+i*140
				texto(x+4,338,"Queda 1" if saldo_caja[i] == 1 else "Quedan %d" % saldo_caja[i],15)
				lienzo.draw_rect(Rect2(x+3,349,81,22),TINTA)
				texto(x+11,365,"Tecla %d" % (i+1),14,PAPEL)
		Paso.BOLETA:
			texto(327,158,"Venta al consumidor final: emite una boleta.",19)
			texto(416,367,"Sella cuando coincidan el cliente y el total.",16)
			var turno := turno_boleta()
			var correcto: int = (cliente+GameState.dia)%3
			var variante := posmod(turno-correcto,3)
			lienzo.draw_rect(Rect2(410,180,402,147),PAPEL)
			texto(435,215,"BOLETA DE VENTA",20,TINTA)
			texto(435,254,"Cliente: "+CLIENTES[clientes_hoy[(cliente+int(variante==1))%3]],21,TINTA)
			texto(435,300,"Total: S/ %d" % (total+2*int(variante==2)),25,TINTA)
			lienzo.draw_rect(Rect2(410,331,402*(1-fmod(reloj,intervalo())/intervalo()),5),ORO)
		Paso.ARQUEO:
			texto(327,155,"Cierre del turno · declara las ventas sin propinas.",19,ORO)
			var recibos := GameState.recibos_hoy.duplicate()
			recibos.append(Vector2i(pago,vuelto))
			for i in recibos.size():
				texto(332,188+i*31,"%s    ·    Pagó S/ %d    ·    Vuelto S/ %d" % [CLIENTES[clientes_hoy[i]],recibos[i].x,recibos[i].y],17)
			texto(637,331,"Ventas: S/ "+("___" if declarado.is_empty() else declarado),22,ORO)
	texto(48,488,"Errores: %d / 3" % errores,17,ORO)
	texto(49,520,aviso if not aviso.is_empty() else ("0–9: escribir    ·    Retroceso: borrar    ·    Enter: cerrar" if paso==Paso.ARQUEO else ("Teclas 1–3: elegir" if paso == Paso.PEDIDO else "Haz clic o usa la tecla indicada" if paso == Paso.VUELTO else "Observa el nombre y el total")+"    ·    Enter: confirmar"),17,CORAL if not aviso.is_empty() else PAPEL)
