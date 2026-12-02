extends Control
## Juegos de la feria. Las coordenadas corresponden al lienzo lógico del proyecto (960 × 540).
signal pista(texto: String)
signal terminado(resultado: String)
const TITULOS := {"cuadernos": "Lluvia de cuadernos", "agua": "Agua para el huerto", "carga": "Memoria del muelle"}
const AYUDA := {
	"cuadernos": "Mueve la cesta con A/D, las flechas o el dedo. Atrapa 3 pares de cuadernos y esquiva los mangos.",
	"agua": "Gira los seis tubos hasta llevar el agua del manantial al huerto. Toca una pieza o usa las flechas/WASD y Enter.",
	"carga": "Destapa dos fichas por turno. Une cada caja con la guía de su mismo producto. Usa el dedo o las flechas/WASD y Enter."}
const TINTA := Color("#12394a")
const PAPEL := Color("#fff1cd")
const ORO := Color("#ffd16a")
const AGUA := Color("#38cbd0")
const TABLERO := Rect2(84, 137, 792, 312)
const DIRECCIONES := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const TUBOS := [[3,2], [2,1], [3,2], [0,1], [3,0], [0,1]]
const PRODUCTOS := ["Cacao", "Café", "Plátanos"]
var tipo: String
var cerrado := false
var seleccion := 0
var cesta := 480.0
var objetos: Array[Dictionary] = []
var espera := 0.2
var lanzados := 0
var atrapados := 0
var ayuda_dada := false
var errores := 0
var giros: Array[int] = []
var cartas := [0, 1, 2, 3, 4, 5]
var abiertas: Array[int] = []
var parejas: Array[int] = []
var pausa := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for i in 6: giros.append(randi_range(1, 3))
	cartas.shuffle()
	var salir := Button.new()
	salir.text = "Volver al mapa"
	salir.position = Vector2(731, 26)
	salir.size = Vector2(165, 43)
	salir.focus_mode = Control.FOCUS_NONE
	salir.pressed.connect(finalizar.bind("salir"))
	add_child(salir)

func finalizar(resultado: String) -> void:
	if cerrado: return
	cerrado = true
	terminado.emit(resultado)

func _process(delta: float) -> void:
	if cerrado: return
	if tipo == "cuadernos":
		var eje := Input.get_axis("ui_left", "ui_right")
		if Input.is_physical_key_pressed(KEY_A): eje = -1
		if Input.is_physical_key_pressed(KEY_D): eje = 1
		cesta = clampf(cesta + eje * 490 * delta, 140, 820)
		espera -= delta
		if espera <= 0:
			espera = 0.96
			lanzados += 1
			objetos.append({"pos": Vector2(randf_range(145, 815), 155), "libro": lanzados % 3 != 0})
		for i in range(objetos.size() - 1, -1, -1):
			var objeto := objetos[i]
			var pos: Vector2 = objeto.pos
			pos.y += (154 + atrapados * 5) * delta
			objeto.pos = pos
			if pos.y < 390: continue
			if absf(pos.x - cesta) < 54:
				if objeto.libro: atrapados += 1
				else: errores += 1
			elif objeto.libro: errores += 1
			objetos.remove_at(i)
			if errores == 1 and not ayuda_dada:
				ayuda_dada = true
				pista.emit("Mira primero dónde caerá el cuaderno. Espera debajo y deja pasar el mango.")
			if atrapados >= 6 or errores >= 3:
				finalizar("ganar" if atrapados >= 6 else "fallar")
				return
	elif tipo == "carga" and pausa > 0:
		pausa -= delta
		if pausa <= 0: abiertas.clear()
	queue_redraw()

func _input(event: InputEvent) -> void:
	if cerrado or not event is InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_ESCAPE: get_viewport().set_input_as_handled(); finalizar("salir")
		KEY_A, KEY_D, KEY_W, KEY_S, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
			get_viewport().set_input_as_handled()
			if tipo == "cuadernos": return
			match event.keycode:
				KEY_LEFT, KEY_A: seleccion = posmod(seleccion - 1, 6)
				KEY_RIGHT, KEY_D: seleccion = (seleccion + 1) % 6
				KEY_UP, KEY_DOWN, KEY_W, KEY_S: seleccion = (seleccion + 3) % 6
				_: activar(seleccion)
			queue_redraw()

func celda(i: int) -> Rect2:
	if tipo == "agua":
		return Rect2(324 + (i % 3) * 104, 178 + floori(i / 3.0) * 104, 104, 104)
	return Rect2(185 + (i % 3) * 201, 158 + floori(i / 3.0) * 138, 187, 124)

func _gui_input(event: InputEvent) -> void:
	if cerrado: return
	var mover := event is InputEventMouseMotion
	var pulsar: bool = (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed)
	if not mover and not pulsar: return
	var pos: Vector2 = event.position
	if tipo == "cuadernos" and TABLERO.has_point(pos):
		cesta = clampf(pos.x, 140, 820)
	elif pulsar:
		for i in 6:
			if celda(i).has_point(pos):
				seleccion = i
				activar(i)
				break
	accept_event()

func recorrido() -> Array[int]:
	var camino: Array[int] = []
	var i := 0
	var entrada := 3
	while not camino.has(i):
		var a: int = (TUBOS[i][0] + giros[i]) % 4
		var b: int = (TUBOS[i][1] + giros[i]) % 4
		if entrada != a and entrada != b: break
		camino.append(i)
		var salida := b if entrada == a else a
		var destino: Vector2i = Vector2i(i % 3, floori(i / 3.0)) + DIRECCIONES[salida]
		if not Rect2i(0, 0, 3, 2).has_point(destino):
			if i == 5 and salida == 1: camino.append(6)
			break
		i = destino.x + destino.y * 3
		entrada = (salida + 2) % 4
	return camino

func activar(i: int) -> void:
	if cerrado: return
	if tipo == "agua":
		giros[i] = (giros[i] + 1) % 4
		if recorrido().size() == 7: finalizar("ganar")
	elif tipo == "carga":
		if pausa > 0 or i in abiertas or i in parejas: return
		abiertas.append(i)
		if abiertas.size() == 2:
			if cartas[abiertas[0]] % 3 == cartas[i] % 3:
				parejas.append_array(abiertas)
				abiertas.clear()
				if parejas.size() == 6: finalizar("ganar")
			else: pausa = 1.05
	queue_redraw()

func texto(pos: Vector2, t: String, tam: int, color: Color = PAPEL) -> void:
	draw_string(ThemeDB.fallback_font, pos, t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, color)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), TINTA)
	texto(Vector2(65, 59), TITULOS[tipo], 32, ORO)
	var pista := "Atrapa los libros azules. Evita los mangos." if tipo == "cuadernos" else ("Conecta los seis tubos. El agua entra por la izquierda." if tipo == "agua" else "Encuentra la guía que corresponde a cada caja.")
	texto(Vector2(66, 103), pista, 20)
	draw_rect(TABLERO, Color("#236655"))
	if tipo == "cuadernos":
		for i in 13:
			var x := 88 + i * 62
			draw_colored_polygon(PackedVector2Array([Vector2(x,138),Vector2(x+50,138),Vector2(x+21,159+i%3*8)]),Color("#3c8966"))
		for o in objetos:
			var p: Vector2 = o.pos
			if o.libro:
				draw_rect(Rect2(p - Vector2(17,20), Vector2(34,40)), Color("#289bcb"))
				draw_rect(Rect2(p - Vector2(17,20), Vector2(5,40)), Color("#174a75"))
				draw_rect(Rect2(p - Vector2(6,9), Vector2(19,8)), PAPEL)
				draw_line(p+Vector2(-11,16),p+Vector2(15,16),PAPEL,3)
			else:
				draw_circle(p, 15, Color("#ffab38"))
				draw_line(p+Vector2(0,-13),p+Vector2(11,-21),Color("#a4d974"),6)
		draw_colored_polygon(PackedVector2Array([Vector2(cesta-52,391),Vector2(cesta+52,391),Vector2(cesta+38,429),Vector2(cesta-38,429)]), Color("#bf7746"))
		for j in 3: draw_line(Vector2(cesta-39,398+j*10),Vector2(cesta+39,398+j*10),ORO,3)
		texto(Vector2(84,493),"Cuadernos  %d / 6       Fallos  %d / 3" % [atrapados, errores],22)
	elif tipo == "agua":
		var camino := recorrido()
		texto(Vector2(122,219),"Manantial",19)
		texto(Vector2(691,320),"Huerto",19)
		draw_line(Vector2(204,230),Vector2(324,230),AGUA,13)
		draw_line(Vector2(636,334),Vector2(745,334),Color("#d2b781"),13)
		for i in 6:
			var caja := celda(i)
			var centro := caja.get_center()
			draw_rect(caja.grow(-1), Color("#184e4a"))
			for extremo in TUBOS[i]:
				var dir := Vector2(DIRECCIONES[(extremo + giros[i]) % 4])
				draw_line(centro,centro + dir*52, AGUA if i in camino else Color("#d2b781"),13)
			draw_circle(centro,10, AGUA if i in camino else Color("#d2b781"))
			if i == seleccion: draw_rect(caja.grow(-4), ORO, false, 3)
		texto(Vector2(84,493),"Toca para girar   ·   Teclado: flechas/WASD y Enter",20)
	else:
		for i in 6:
			var caja := celda(i)
			var vista := i in abiertas or i in parejas
			draw_rect(caja, PAPEL if vista else Color("#184e4a"))
			var p := caja.position
			if vista:
				texto(p+Vector2(19,40),"CAJA" if cartas[i] < 3 else "GUÍA",16,TINTA)
				texto(p+Vector2(19,82),PRODUCTOS[cartas[i]%3],25,TINTA)
			else:
				draw_rect(Rect2(caja.get_center()-Vector2(20,16),Vector2(40,32)), Color("#b8804b"))
				draw_line(caja.get_center()-Vector2(0,16),caja.get_center()+Vector2(0,16),ORO,5)
			if i == seleccion: draw_rect(caja.grow(-3), ORO, false, 3)
		texto(Vector2(84,493),"Cajas verificadas  %d / 3" % (parejas.size() / 2),22)
