extends Node2D
const MATEO := preload("res://assets/mision/vecinos/mateo.png")
const CLARITA := preload("res://assets/mision/vecinos/clarita.png")
const JUSTUS := preload("res://assets/mision/vecinos/justus.png")
const EVASIF := preload("res://assets/mision/vecinos/evasif.png")
var paso := 0
var mensaje := ""
var opciones := HBoxContainer.new()

func _ready() -> void:
	add_child(opciones)
	opciones.position = Vector2(55, 420)
	opciones.add_theme_constant_override("separation", 12)
	paso = 0 if RutaT2.obra.is_empty() else 2
	actualizar()

func actualizar() -> void:
	for boton in opciones.get_children():
		opciones.remove_child(boton)
		boton.queue_free()
	var textos: Array = [["Aceptar la carga", "Verificar la guía"], ["Mejorar la escuela", "Reparar el puente"], ["Volver a la portada"]][paso]
	for i in range(textos.size()):
		var boton := Button.new()
		boton.text = textos[i]
		boton.custom_minimum_size = Vector2(240, 50)
		boton.pressed.connect(elegir.bind(i))
		opciones.add_child(boton)
	opciones.get_child(0).grab_focus()
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var viewport := get_viewport()
		if preload("res://scripts/direccion.gd").navegar(opciones,event.keycode):
			viewport.set_input_as_handled()

func elegir(i: int) -> void:
	if paso == 2:
		get_tree().change_scene_to_file("res://main.tscn")
		return
	if paso == 0 and i == 0:
		var cargo := mini(8, maxi(0, RutaT2.monedas))
		RutaT2.monedas -= cargo
		RutaT2.guardar()
		mensaje = "Carga retenida. −%d monedas. Revisa las doce cajas y corrige la guía." % cargo
		queue_redraw()
		return
	if paso == 1:
		RutaT2.obra = "escuela" if i == 0 else "puente"
		RutaT2.guardar()
	paso += 1
	mensaje = ""
	actualizar()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color("#102e4b"))
	var titulos := ["Última escala · Control de carga", "El tesoro de todos", "Misión cumplida"]
	var lineas := [["Evasif: «Son doce cajas. La guía dice diez, pero nadie se va a enterar».", "Clarita mira la lista. Tú decides qué hacer antes de recibir el pedido."], ["La diferencia se aclaró antes de recibir la carga.", "El barrio decide cómo usar el fondo comunitario. Elige una obra."], ["La escuela recibió un aula nueva." if RutaT2.obra == "escuela" else "El puente vuelve a conectar las dos orillas.", "Mateo y Clarita ya pueden cruzar el barrio para llegar a clase."]]
	draw_string(ThemeDB.fallback_font, Vector2(54, 73), titulos[paso], HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Color("#ffd16a"))
	if paso == 0:
		draw_texture_rect_region(EVASIF if mensaje.is_empty() else JUSTUS, Rect2(48, 99, 174, 174), Rect2(512, 0, 256, 256))
	else:
		draw_texture_rect_region(MATEO, Rect2(30, 118, 140, 140), Rect2(256, 0, 256, 256))
		draw_texture_rect_region(CLARITA, Rect2(100, 118, 140, 140), Rect2(512, 0, 256, 256))
	if paso == 2:
		var piedra := Color("#f0c893")
		if RutaT2.obra == "puente":
			draw_rect(Rect2(232, 209, 396, 48), Color("#448caa"))
			draw_rect(Rect2(220, 185, 421, 13), piedra)
			for x in [248, 400, 591]: draw_rect(Rect2(x, 196, 16, 59), piedra)
		else:
			draw_rect(Rect2(252, 160, 270, 92), piedra)
			draw_colored_polygon(PackedVector2Array([Vector2(231, 161), Vector2(386, 116), Vector2(544, 161)]), Color("#c4624a"))
			for x in [276, 324, 420, 468]: draw_rect(Rect2(x, 179, 24, 26), Color("#467a87"))
	for i in range(2):
		draw_string(ThemeDB.fallback_font, Vector2(54, 305 + 35 * i), lineas[paso][i], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#fdf4df"))
	draw_string(ThemeDB.fallback_font, Vector2(54, 384), mensaje, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#ffd16a"))
