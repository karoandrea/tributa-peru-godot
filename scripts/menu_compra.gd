extends CanvasLayer

var productos: Array[String] = []
const ESTANTES := ["Despensa", "Frutero", "Refrigerador"]
var cajas := [1, 2]
var costos := [6, 10]
enum Fase { PEDIR, FACTURA, CONTAR, ARCHIVAR, ESTANTES, LISTO }

var fase := Fase.PEDIR
var lote := 0
var turno := 0
var cola: Array = []
var colocados := [0, 0, 0]
var opciones: Array = []
var correcto := 0
var aviso := ""
var cerrado := false
var lienzo := Control.new()
var botones := Control.new()
var viaje := 1.0
var ultima_caja := -1
var pilas: Array = []
var averiadas := 0

func _ready() -> void:
	var rng := GameState.azar_costa(3, GameState.compras + GameState.dia*100 + GameState.mes*1000)
	productos = preload("res://scripts/producto_costero.gd").surtir(rng)
	cajas = [1,2]
	costos = [cajas[0]*5+rng.randi_range(-2,2),cajas[1]*4+rng.randi_range(0,3)]
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	add_child(lienzo)
	lienzo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lienzo.draw.connect(dibujar)
	lienzo.add_child(botones)
	actualizar()

func boton(titulo: String, zona: Rect2, accion: Callable) -> void:
	var b := Button.new()
	b.text = titulo
	b.position = zona.position
	b.size = zona.size
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(accion)
	botones.add_child(b)

func actualizar() -> void:
	for b in botones.get_children():
		botones.remove_child(b)
		b.queue_free()
	boton("Salir · Esc", Rect2(790,24,126,44), cerrar)
	if fase == Fase.PEDIR:
		for i in cajas.size():
			boton("%d canastas   ·   S/ %d" % [cajas[i], costos[i]], Rect2(155+335*i,290,305,82), elegir.bind(i))
	elif fase == Fase.LISTO:
		boton("Volver al barrio", Rect2(305,313,350,60), cerrar)
	else:
		for i in opciones.size():
			boton(str(opciones[i]), Rect2(75+i*276,323,258,67), elegir.bind(i))
	lienzo.queue_redraw()

func iniciar(i: int) -> void:
	if GameState.stock + cajas[i] > 3:
		aviso = "Entran 3 canastas en el almacén. Elige menos o vende primero."
		return
	if GameState.dinero < costos[i]:
		aviso = "Saldo insuficiente para este lote."
		return
	lote = i
	turno = 0
	var orden := GameState.azar_costa(4, floori(GameState.compras/3.0))
	var variante: int = (orden.randi_range(0,2) + GameState.compras*(1+orden.randi_range(0,1))) % 3
	fase = [Fase.FACTURA, Fase.CONTAR, Fase.ARCHIVAR][variante]
	match fase:
		Fase.FACTURA:
			opciones = ["Factura\n%d canastas · S/ %d" % [cajas[i], costos[i]], "Factura\n%d canastas · S/ %d" % [cajas[i], costos[i]+5], "Cotización\n%d canastas · S/ %d" % [cajas[i], costos[i]]]
			var buena: String = opciones[0]
			opciones.shuffle()
			correcto = opciones.find(buena)
		Fase.CONTAR:
			averiadas = randi_range(1,3)
			pilas = [1,cajas[i]-1,averiadas]
			pilas.shuffle()
			opciones = [cajas[i]+averiadas, cajas[i], cajas[i]+averiadas+1]
			opciones.shuffle()
			correcto = opciones.find(cajas[i])
		Fase.ARCHIVAR:
			cola = [0,1,2]
			cola.shuffle()
			opciones = ["Compras", "Ventas", "Por cotizar"]

func abrir_estantes() -> void:
	fase = Fase.ESTANTES
	cola = [0,1,2]
	if lote == 1: cola.append(randi_range(0,2))
	cola.shuffle()
	turno = 0
	opciones = ESTANTES.duplicate()

func elegir(i: int) -> void:
	if cerrado: return
	aviso = ""
	match fase:
		Fase.PEDIR:
			if i >= cajas.size(): return
			iniciar(i)
		Fase.FACTURA, Fase.CONTAR:
			if i != correcto:
				aviso = "Busca la factura con el importe acordado." if fase == Fase.FACTURA else "Cuenta todas las canastas y descuenta las dañadas."
			else: abrir_estantes()
		Fase.ARCHIVAR:
			if i != cola[turno]: aviso = "Fíjate en quién compró, quién vendió y si la operación ya ocurrió."
			else:
				turno += 1
				if turno == cola.size(): abrir_estantes()
		Fase.ESTANTES:
			if viaje < 1.0: return
			if i != cola[turno]: aviso = "%s va en %s." % [productos[cola[turno]], ESTANTES[cola[turno]]]
			else:
				ultima_caja = i
				viaje = 0.0
		Fase.LISTO: return
	actualizar()

func _process(delta: float) -> void:
	if viaje >= 1 or cerrado: return
	viaje = minf(1, viaje + delta*3.5)
	if viaje >= 1:
		colocados[ultima_caja] += 1
		turno += 1
		if turno == cola.size():
			if GameState.comprar(cajas[lote], costos[lote]):
				fase = Fase.LISTO
				RutaT2.guardar()
			else:
				fase = Fase.PEDIR
				aviso = "Saldo insuficiente. Elige otro lote."
			colocados = [0,0,0]
		actualizar()
	lienzo.queue_redraw()

func cerrar() -> void:
	if cerrado: return
	cerrado = true
	get_tree().paused = false
	queue_free()

func _input(event: InputEvent) -> void:
	if cerrado or not event is InputEventKey or not event.pressed or event.echo: return
	get_viewport().set_input_as_handled()
	if preload("res://scripts/direccion.gd").navegar(botones,event.keycode): return
	if event.keycode == KEY_ESCAPE: cerrar()
	elif fase == Fase.LISTO and event.keycode == KEY_ENTER: cerrar()
	elif event.keycode >= KEY_1 and event.keycode <= KEY_3: elegir(event.keycode-KEY_1)

func texto(x: float,y: float,s: String,tam: int,color: Color = Color("#fff0ce")) -> void:
	lienzo.draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,tam,color)

func dibujar() -> void:
	var oro := Color("#ffd16a")
	lienzo.draw_rect(Rect2(Vector2.ZERO,lienzo.size), Color("#16384a"))
	lienzo.draw_texture_rect_region(preload("res://assets/mision/vecinos/diego.png"),Rect2(48,20,76,86),Rect2(0,0,256,256))
	texto(145,60,["Muelle de abastos","Revisa la factura","Cuenta la descarga","Archivo de la bodega","Ordena los estantes","Mercadería recibida"][fase],30,oro)
	texto(145,98,"Dinero: S/ %d     ·     Canastas en tienda: %d" % [GameState.dinero, GameState.stock],19)
	lienzo.draw_rect(Rect2(48,139,864,288),Color("#365e59"))
	match fase:
		Fase.PEDIR:
			texto(76,201,"Llegó el proveedor · Almacén: %d / 3 canastas" % GameState.stock,25,oro)
			texto(76,249,"Elige un lote. Lo pagarás al terminar de revisar y guardar la entrega.",19)
		Fase.FACTURA:
			texto(76,203,"Pedido acordado: %d canastas por S/ %d." % [cajas[lote], costos[lote]],24,oro)
			texto(76,257,"Guarda la factura de esta compra. Revisa la cantidad y el importe.",19)
		Fase.CONTAR:
			texto(76,187,"Control de calidad: %d dañadas. ¿Cuántas ingresan al almacén?" % averiadas,20)
			for j in pilas.size():
				for n in pilas[j]:
					var p := Vector2(135+j*275+n%3*31,281-floori(n/3.0)*27)
					lienzo.draw_rect(Rect2(p,Vector2(29,25)),Color("#d79b57"))
					lienzo.draw_line(p+Vector2(3,3),p+Vector2(25,22),Color("#8f582e"),2)
		Fase.ARCHIVAR:
			texto(76,192,"Coloca cada documento en su carpeta.   %d / 3" % turno,21)
			texto(76,256,["Factura del proveedor por el lote que compraste.","Boleta que emitiste al vender a una familia.","Oferta de precios para un pedido futuro."][cola[turno]],23,oro)
		Fase.ESTANTES:
			var prod: int = cola[turno]
			texto(76,179,"Elige el estante de la caja que llega.   %d / %d" % [turno,cola.size()],20)
			texto(76,228,"En descarga: "+productos[prod],22,oro)
			for j in 3:
				var p := Vector2(205+j*276,302)
				lienzo.draw_line(p-Vector2(68,0),p+Vector2(68,0),Color("#e4b378"),7)
				for n in colocados[j]: preload("res://scripts/producto_costero.gd").dibujar(lienzo,j,p+Vector2(-35+n*43,-22),productos[j])
			var pos := Vector2(472,215)
			if viaje < 1:
				pos = pos.lerp(Vector2(170+ultima_caja*276+colocados[ultima_caja]*43,280),viaje)-Vector2(0,sin(PI*viaje)*34)
			preload("res://scripts/producto_costero.gd").dibujar(lienzo,prod,pos,productos[prod])
		Fase.LISTO:
			texto(76,211,"%d canastas listas para vender." % cajas[lote],26,oro)
			texto(76,250,"Compra registrada por S/ %d. Conserva la factura del proveedor." % costos[lote],19)
			texto(76,282,"Puedes consultar la validez del comprobante electrónico en el portal de SUNAT.",17)
	texto(50,476,aviso if aviso else ("Selecciona una opción con el ratón o con su número, de izquierda a derecha." if fase != Fase.LISTO else "Enter: volver al barrio"),17,oro)
