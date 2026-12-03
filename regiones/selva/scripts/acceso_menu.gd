extends Node2D

var eligiendo := false

var seleccionando := false
var botones: Array[Button] = []

func limpiar() -> void:
	for boton in botones:
		remove_child(boton)
		boton.queue_free()
	botones.clear()

func opcion(titulo: String, y: float, accion: Callable) -> Button:
	var boton := Button.new()
	boton.position = Vector2(310, y)
	boton.size = Vector2(340, 60)
	boton.text = titulo
	boton.add_theme_font_size_override("font_size", 23)
	add_child(boton)
	botones.append(boton)
	boton.pressed.connect(accion)
	return boton

func _ready() -> void:
	mostrar_inicio()

func mostrar_inicio() -> void:
	limpiar()
	seleccionando = false
	var seguir := opcion("Continuar partida", 195, continuar_partida)
	seguir.disabled = not RutaT2.hay_partida
	var nueva := opcion("Nueva partida", 275, mostrar_personajes)
	opcion("Puntos de guardado",350,mostrar_puntos)
	(seguir if RutaT2.hay_partida else nueva).grab_focus()
	queue_redraw()

func mostrar_puntos() -> void:
	limpiar()
	for i in 3:
		var punto := RutaT2.leer_json(RutaT2.RANURA % i)
		var b := opcion("%d · %s" % [i+1,punto.get("titulo","Vacío")],158+i*73,recuperar.bind(i))
		b.disabled = punto.is_empty()
		if not b.disabled:
			var fecha := Time.get_datetime_string_from_unix_time(int(punto.tiempo)+int(Time.get_time_zone_from_system().bias)*60,true)
			b.text = "%s  ·  %s" % [b.text,fecha.substr(11,5)]
			b.tooltip_text = fecha
			b.add_theme_font_size_override("font_size",18)
	opcion("Volver",465,mostrar_inicio).grab_focus()

func recuperar(i: int) -> void:
	if RutaT2.recuperar_punto(i): entrar()

func continuar_partida() -> void:
	if eligiendo or not RutaT2.hay_partida: return
	entrar()

func mostrar_personajes() -> void:
	limpiar()
	seleccionando = true
	queue_redraw()
	for i in RutaT2.AVATARES.size():
		var id: String = RutaT2.AVATARES[i]
		var boton := Button.new()
		boton.position = Vector2(280 + i * 212, 166)
		boton.size = Vector2(188, 239)
		boton.tooltip_text = "Jugar con " + id.capitalize()
		boton.text = id.capitalize()
		boton.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		boton.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		boton.expand_icon = true
		var vista := AtlasTexture.new()
		vista.atlas = load("res://assets/mision/%s.png" % id)
		vista.region = Rect2(96, 0, 96, 96)
		boton.icon = vista
		boton.add_theme_font_size_override("font_size", 24)
		add_child(boton)
		botones.append(boton)
		boton.pressed.connect(elegir.bind(id))
		if i == 0: boton.grab_focus()

	opcion("Volver", 466, mostrar_inicio)

func _unhandled_key_input(event: InputEvent) -> void:
	if not seleccionando: return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_1, KEY_KP_1]: elegir("mateo")
		elif event.keycode in [KEY_2, KEY_KP_2]: elegir("clarita")

func elegir(id: String) -> void:
	if eligiendo: return
	if not seleccionando or not RutaT2.AVATARES.has(id): return
	RutaT2.nueva_partida(id)
	entrar()

func entrar() -> void:
	eligiendo = true
	RutaT2.seleccion_inicial = RutaT2.etapa == 0
	get_tree().call_deferred("change_scene_to_file", RutaT2.ETAPAS[RutaT2.etapa])

func _draw() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color("#102e4b"))
	draw_string(ThemeDB.fallback_font, Vector2(0, 83), "Misión Perú", HORIZONTAL_ALIGNMENT_CENTER, 960, 27, Color("#ffd16a"))
	draw_string(ThemeDB.fallback_font, Vector2(0, 135), "Elige tu personaje" if seleccionando else "¿Cómo quieres jugar?", HORIZONTAL_ALIGNMENT_CENTER, 960, 41, Color("#fdf4df"))
	draw_string(ThemeDB.fallback_font, Vector2(0, 451), ("Elige para comenzar desde la Selva · Clic o teclas 1 y 2" if seleccionando else ("Partida guardada · " + RutaT2.personaje.capitalize() if RutaT2.hay_partida else "Elige Nueva partida para comenzar")), HORIZONTAL_ALIGNMENT_CENTER, 960, 17, Color("#fdf4df"))
