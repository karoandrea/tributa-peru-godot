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
var digital := false
var operacion := 0
var movimientos := []
var abono_revisado := false
var etiquetas: Array[int] = []
var descuentos := [0,0,0]
var lotes: Array = []
var borrador := [0,0,0]
var revisadas: Array[int] = []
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
	for i in 3:
		pedido[i] = rng.randi_range(2,4)
		precios[i] += rng.randi_range(1,4)
		descuentos[i] = rng.randi_range(1,precios[i]-1)
		total += subtotal(i)
		borrador[i] = subtotal(i)
	match GameState.mes:
		1:
			preparar_precios()
		2:
			preparar_lotes(rng)
		3:
			var mala := rng.randi_range(0,2)
			borrador[mala] += rng.randi_range(2,7)
	pago = total + rng.randi_range(1, 10 + 6*GameState.mes)
	digital = GameState.mes >= 2 and (cliente+GameState.dia)%2 == 0
	if digital:
		pago = total
		operacion = rng.randi_range(1100,9899)
		movimientos = [[operacion,total],[operacion+1,total],[operacion,total-2]]
		movimientos.shuffle()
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

func subtotal(i: int) -> int:
	return int(pedido[i])*int(precios[i])-int(descuentos[i])

func preparar_lotes(rng: RandomNumberGenerator) -> void:
	lotes.clear()
	var i := revisadas.size()
	var dias := rng.randi_range(2,6)
	lotes = [[pedido[i],dias], [pedido[i]+1,dias+rng.randi_range(1,4)], [pedido[i]-1,1]]
	lotes.shuffle()

func preparar_precios() -> void:
	if etiquetas.size() >= 3: return
	var i := etiquetas.size()
	var precio := subtotal(i)
	opciones_precio = [precio, precio+descuentos[i], precio-descuentos[i]]
	opciones_precio.shuffle()

func configurar() -> void:
	selectores.clear()
	for b in acciones.get_children():
		acciones.remove_child(b)
		b.queue_free()
	boton("Salir · Esc",Rect2(785,22,131,43),cerrar.bind(false,"Pedido pendiente. Puedes volver a atenderlo."))
	if paso == Paso.PEDIDO:
		for i in 3:
			if empacado == pedido: break
			var rotulo := ""
			match GameState.mes:
				1: rotulo = "S/ %d" % opciones_precio[i]
				2: rotulo = "%d uds · %d días" % lotes[i]
				3: rotulo = "%s · S/ %d" % [nombres[i],borrador[i]]
			boton(rotulo,Rect2(324+i*191,294,168,46),elegir.bind(i))
	elif paso == Paso.VUELTO and digital:
		for i in 3:
			boton("Op. %d  ·  S/ %d" % movimientos[i],Rect2(332,225+50*i,530,43),elegir.bind(i))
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
	if paso == Paso.ARQUEO or (paso == Paso.VUELTO and not digital):
		boton("Deshacer", Rect2(326,391,158,50),deshacer)
	boton(["Entregar canasta","Confirmar abono" if digital else "Entregar vuelto","Sellar boleta","Cerrar el turno"][paso], Rect2(530,391,268,50),confirmar)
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
		if empacado == pedido: return
		match GameState.mes:
			1:
				var fila := etiquetas.size()
				if opciones_precio[i] != subtotal(fila):
					invalidar("Multiplica cantidad por precio y resta la rebaja de esa línea.")
					return
				etiquetas.append(opciones_precio[i])
				empacado[fila] = pedido[fila]
				preparar_precios()
			2:
				var fila := revisadas.size()
				for lote in lotes:
					if lotes[i][0] < pedido[fila] or (lote[0] >= pedido[fila] and lote[1] < lotes[i][1]):
						invalidar("Elige un lote suficiente que venza antes que los demás.")
						return
				revisadas.append(i)
				empacado[fila] = pedido[fila]
				if revisadas.size() < 3: preparar_lotes(GameState.azar_costa(12,total+fila))
			3:
				if borrador[i] == subtotal(i):
					invalidar("Esa línea coincide. Compara cantidades, precios y rebajas.")
					return
				borrador[i] = subtotal(i)
				empacado = pedido.duplicate()
		configurar()
	elif paso == Paso.VUELTO and digital:
		if i >= movimientos.size(): return
		if movimientos[i] != [operacion,total]:
			invalidar("Busca la operación del cliente y verifica el importe recibido.")
			return
		abono_revisado = true
		aviso = "Abono identificado. Confírmalo para emitir la boleta."
		lienzo.queue_redraw()
		return
	elif paso == Paso.VUELTO and i < 4:
		if saldo_caja[i] == 0: return
		saldo_caja[i] -= 1
		vuelto += MONEDAS[i]
		animar_efectivo(i)
		selectores[i].disabled = saldo_caja[i] == 0
	else: return
	if paso == Paso.VUELTO: historial.append(i)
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
	if cerrado or paso != Paso.VUELTO or digital or historial.is_empty(): return
	var i: int = historial.pop_back()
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
			if digital and not abono_revisado:
				invalidar("Revisa el ingreso en los movimientos de la bodega.")
				return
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
		RutaT2.guardar()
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
	texto(72,285,"Cant. · Precio · Rebaja por línea",13,TINTA)
	for i in 3: texto(72,310+i*31,"%d × %s · S/ %d · −%d" % [pedido[i],nombres[i],precios[i],descuentos[i]],15,TINTA)
	texto(72,422,"Total    S/ %d" % total,23,TINTA)
	lienzo.draw_rect(Rect2(307,121,607,332),MAR)
	match paso:
		Paso.PEDIDO:
			match GameState.mes:
				1:
					texto(327,163,"Promoción del día · prepara la boleta",22,ORO)
					if etiquetas.size()<3:
						var i := etiquetas.size()
						texto(327,217,"%s: %d unidades a S/ %d" % [nombres[i],pedido[i],precios[i]],22)
						texto(327,257,"Aplica S/ %d de rebaja a esta línea. Elige el importe." % descuentos[i],18)
				2:
					texto(327,163,"Rotación de mercadería",22,ORO)
					if revisadas.size()<3:
						var i := revisadas.size()
						texto(327,215,"Despacha %d unidades de %s de un solo lote." % [pedido[i],nombres[i]],19)
						texto(327,254,"Elige el que vence primero entre los que alcanzan.",18)
				3:
					texto(327,163,"Auditoría de la boleta",22,ORO)
					texto(327,214,"Una línea del borrador tiene un cobro de más.",20)
					texto(327,252,"Calcula los tres importes con sus rebajas y corrige la línea.",17)
			if empacado == pedido: texto(327,370,"Pedido verificado. Entrega la canasta.",19,ORO)
		Paso.VUELTO:
			if digital:
				texto(327,164,"Conciliación de billetera digital",22,ORO)
				texto(327,198,"Cliente: operación %d. Busca el abono en la cuenta." % operacion,18)
			else:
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
			texto(327,155,"Cierre diario · registra las ventas sin propinas.",19,ORO)
			var recibos := GameState.recibos_hoy.duplicate()
			recibos.append(Vector2i(pago,vuelto))
			for i in recibos.size():
				texto(332,188+i*31,"%s    ·    Pagó S/ %d    ·    Vuelto S/ %d" % [CLIENTES[clientes_hoy[i]],recibos[i].x,recibos[i].y],17)
			texto(637,331,"Ventas: S/ "+("___" if declarado.is_empty() else declarado),22,ORO)
	texto(48,488,"Errores: %d / 3" % errores,17,ORO)
	texto(49,520,aviso if not aviso.is_empty() else ("0–9: escribir    ·    Retroceso: borrar    ·    Enter: cerrar" if paso==Paso.ARQUEO else ("Teclas 1–3: elegir" if paso == Paso.PEDIDO else "Haz clic o usa la tecla indicada" if paso == Paso.VUELTO else "Observa el nombre y el total")+"    ·    Enter: confirmar"),17,CORAL if not aviso.is_empty() else PAPEL)
