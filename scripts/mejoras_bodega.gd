extends CanvasLayer
signal instalada

var hogar := false
const CASA := ["tapiz","maceta","alfombra"]
const ROTULOS := {
	"tapiz": "Tapiz del océano", "maceta": "Jardinera", "alfombra": "Alfombra tejida",
	"letrero": "Letrero del malecón",
	"toldos": "Toldos de lona a rayas",
	"vitrina": "Vitrina de fruta fresca"
}
const DETALLES := {
	"tapiz":"Un paisaje marino sobre un caballete para la sala.", "maceta":"Cultiva flores junto a la sala.", "alfombra":"Dale color al suelo de tu habitación.",
	"letrero": "Un rótulo de madera pintado sobre los puestos.",
	"toldos": "Viste los tres estantes con los colores del mercado.",
	"vitrina": "Exhibe la fruta junto a la caja. Cada venta da S/ 2 extra de propina."
}
var abrir := Button.new()
var fondo := ColorRect.new()
var lista := VBoxContainer.new()
var saldo := Label.new()
var aviso := Label.new()
var compras := {}

func _ready() -> void:
	layer = 8
	add_child(abrir)
	abrir.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	abrir.offset_left = 12
	abrir.offset_top = -48
	abrir.offset_bottom = -8
	abrir.text = " Decorar casa · B " if hogar else " Mejorar bodega · B "
	abrir.pressed.connect(abrir_menu)
	add_child(fondo)
	fondo.process_mode = Node.PROCESS_MODE_ALWAYS
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.color = Color("#112e42")
	var centro := CenterContainer.new()
	fondo.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centro.add_child(lista)
	lista.add_theme_constant_override("separation",9)
	var titulo := Label.new()
	titulo.text = "Mi casa en la Costa" if hogar else "Mi bodega del malecón"
	titulo.add_theme_color_override("font_color",Color("#ffcf68"))
	titulo.add_theme_font_size_override("font_size",30)
	lista.add_child(titulo)
	lista.add_child(saldo)
	for id in ROTULOS:
		if (id in CASA) != hogar: continue
		var b := Button.new()
		lista.add_child(b)
		compras[id] = b
		b.pressed.connect(comprar.bind(id))
		var detalle := Label.new()
		detalle.text = DETALLES[id]
		lista.add_child(detalle)
	lista.add_child(aviso)
	var salir := Button.new()
	salir.text = "Volver a casa · Esc" if hogar else "Volver a la tienda · Esc"
	lista.add_child(salir)
	salir.pressed.connect(cerrar)
	fondo.hide()

func _input(event: InputEvent) -> void:
	if is_instance_valid(RutaT2.libro) and RutaT2.libro.velo.visible: return
	if fondo.visible:
		tecla_menu(event)
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_B and not get_tree().paused:
		get_viewport().set_input_as_handled()
		abrir_menu()

func tecla_menu(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_ESCAPE,KEY_B]:
			get_viewport().set_input_as_handled()
			cerrar()
		elif preload("res://scripts/direccion.gd").navegar(lista,event.keycode):
			get_viewport().set_input_as_handled()

func abrir_menu() -> void:
	if get_tree().paused: return
	get_tree().paused = true
	process_mode = Node.PROCESS_MODE_ALWAYS
	abrir.hide()
	fondo.show()
	aviso.text = "Las mejoras se guardan con tu partida."
	actualizar()
	(lista.get_child(-1) as Button).grab_focus()

func cerrar() -> void:
	get_tree().paused = false
	process_mode = Node.PROCESS_MODE_INHERIT
	fondo.hide()
	abrir.show()

func comprar(id: String) -> void:
	if RutaT2.comprar_mejora(id):
		instalada.emit()
		aviso.text = "Mejora instalada: %s." % ROTULOS[id]
	actualizar()

func actualizar() -> void:
	saldo.text = "Monedas de la aventura: %d" % RutaT2.monedas
	for id in compras:
		var b: Button = compras[id]
		var precio := int(RutaT2.PRECIOS[id])
		var instalada_antes: bool = id in RutaT2.mejoras
		b.text = "%s   ·   %s" % [ROTULOS[id],"En uso" if instalada_antes else "%d monedas" % precio]
		b.disabled = instalada_antes or RutaT2.monedas < precio
