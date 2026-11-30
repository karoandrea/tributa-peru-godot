extends Node2D
## Región 2 de Tributa Perú. Mapa de ciudad y selección inicial de emprendimiento.

const SW := 960.0
const SH := 540.0
const MAP_W := 2304.0
const MAP_H := 1728.0
const SPEED := 220.0
const GRID := 64.0
const SAVE_PATH := "user://tributa_peru_tres_amigos_partida.json"
const CAPITAL_INICIAL := 5000 # Valor provisional, editable según la economía del juego.

const BUSINESS_OPTIONS := [
	{"id": "bodega", "name": "Bodega", "description": "Un pequeño comercio de productos básicos.", "texture": "bodega.png"},
	{"id": "tienda", "name": "Tienda de barrio", "description": "Un local para vender artículos variados.", "texture": "tienda.png"},
	{"id": "tienda_shop", "name": "Tienda comercial", "description": "Un negocio con un local más amplio.", "texture": "tienda_shop.png"}
]

var textures: Dictionary = {}
var font: Font
var player := Vector2(118.0, 800.0)
var camera := Vector2.ZERO
var facing := Vector2(0, 1)
var hero := "juan"
var hero_moving := false
var elapsed := 0.0
var mode := "welcome" # welcome, business_select, city, pause
var selected_business := ""
var capital := CAPITAL_INICIAL
var main_scene_path := "res://scenes/main.tscn"
var returning_to_region1 := false
var coins := 0
var stars := 0
var toast_text := ""
var toast_time := 0.0

# Minijuego del emprendimiento: atención de pedidos y cálculo de vuelto.
var business_game_triggered := false
var business_game_rewarded := false
var business_game_index := 0
var business_game_score := 0
var business_game_feedback := ""
var business_game_result := ""
var business_game_questions: Array = [
	{"item": "Pan y leche", "total": 18, "pago": 20, "answers": [1, 2, 5]},
	{"item": "Arroz y aceite", "total": 27, "pago": 50, "answers": [23, 20, 25]},
	{"item": "Cuaderno y lápiz", "total": 36, "pago": 50, "answers": [16, 12, 14]}
]

# Edificios fijos de la ciudad: posición y tamaño visual basados en los PNG reales.
var city_buildings: Array = [
	{"texture": "iglesia_frontal.png", "pos": Vector2(230, 470), "size": Vector2(150, 194), "label": "IGLESIA"},
	{"texture": "municipio.png", "pos": Vector2(760, 455), "size": Vector2(205, 174), "label": "MUNICIPIO"},
	{"texture": "municipio_fachadas.png", "pos": Vector2(1430, 465), "size": Vector2(160, 182), "label": "CENTRO COMERCIAL"},
	{"texture": "municipio_ladrillo.png", "pos": Vector2(1840, 470), "size": Vector2(160, 178), "label": "GALERÍA"},
	{"texture": "bodega_2.png", "pos": Vector2(430, 955), "size": Vector2(150, 130), "label": "BODEGA"},
	{"texture": "tienda.png", "pos": Vector2(850, 955), "size": Vector2(150, 128), "label": "TIENDA"},
	{"texture": "sunat.png", "pos": Vector2(1320, 960), "size": Vector2(160, 125), "label": "SUNAT"},
	{"texture": "contaduria.png", "pos": Vector2(1740, 960), "size": Vector2(155, 122), "label": "CONTABILIDAD"}
]

var collision_rects: Array = [
	Rect2(248, 505, 115, 130), Rect2(780, 495, 175, 125),
	Rect2(1445, 505, 125, 125), Rect2(1855, 510, 125, 120),
	Rect2(450, 985, 125, 95), Rect2(870, 985, 125, 90),
	Rect2(1340, 985, 125, 85), Rect2(1760, 985, 125, 80)
]

var decorations: Array = [
	{"texture": "tree_map_conservado.png", "pos": Vector2(520, 420), "size": Vector2(92, 118)},
	{"texture": "tree_map_conservado_2.png", "pos": Vector2(1080, 420), "size": Vector2(82, 114)},
	{"texture": "tree_map_conservado.png", "pos": Vector2(1650, 420), "size": Vector2(92, 118)},
	{"texture": "tree_map_conservado_2.png", "pos": Vector2(650, 1110), "size": Vector2(82, 114)},
	{"texture": "tree_map_conservado.png", "pos": Vector2(1120, 1110), "size": Vector2(92, 118)},
	{"texture": "tree_map_conservado_2.png", "pos": Vector2(1580, 1110), "size": Vector2(82, 114)},
	{"texture": "park_bench.png", "pos": Vector2(600, 670), "size": Vector2(72, 45)},
	{"texture": "park_bench_2.png", "pos": Vector2(820, 680), "size": Vector2(78, 56)},
	{"texture": "park_bench.png", "pos": Vector2(1450, 670), "size": Vector2(72, 45)},
	{"texture": "lamp_post_2.png", "pos": Vector2(400, 700), "size": Vector2(45, 95)},
	{"texture": "lamp_post_2.png", "pos": Vector2(1050, 700), "size": Vector2(45, 95)},
	{"texture": "lamp_post_3.png", "pos": Vector2(1700, 700), "size": Vector2(42, 92)},
	{"texture": "lamp_post_4.png", "pos": Vector2(400, 880), "size": Vector2(38, 96)},
	{"texture": "street_sign_post.png", "pos": Vector2(1900, 690), "size": Vector2(48, 94)},
	{"texture": "traffic_light_conservado.png", "pos": Vector2(1250, 750), "size": Vector2(32, 46)}
]

func _ready() -> void:
	font = ThemeDB.fallback_font
	_load_saved_state()
	_load_textures()
	if capital <= 0:
		capital = CAPITAL_INICIAL
		_save_state()
	if selected_business != "":
		mode = "city"
	camera = _camera_for(player)
	queue_redraw()

func _load_textures() -> void:
	for file_name in [
		"bodega.png", "bodega_2.png", "bodega_3.png", "contaduria.png",
		"iglesia.png", "iglesia_frontal.png", "lamp_post.png", "lamp_post_2.png",
		"lamp_post_3.png", "lamp_post_4.png", "lamp_post_5.png", "municipio.png",
		"municipio_fachadas.png", "municipio_ladrillo.png", "park_bench.png",
		"park_bench_2.png", "paving_sidewalk_tile.png", "paving_sidewalk_tile_2.png",
		"paving_sidewalk_tile_3.png", "paving_sidewalk_tile_4.png", "paving_sidewalk_tile_5.png",
		"paving_sidewalk_tile_6.png", "paving_sidewalk_tile_7.png", "paving_sidewalk_tile_8.png",
		"paving_sidewalk_tile_9.png", "paving_sidewalk_tile_10.png", "paving_sidewalk_tile_11.png",
		"paving_sidewalk_tile_12.png", "paving_sidewalk_tile_13.png", "paving_sidewalk_tile_14.png",
		"road_asphalt_tile.png", "road_asphalt_tile_2.png", "road_asphalt_tile_3.png",
		"road_asphalt_tile_4.png", "road_asphalt_tile_5.png", "road_asphalt_tile_6.png",
		"road_asphalt_tile_7.png", "road_corner_tile.png", "road_cross_tile.png",
		"road_cross_tile_2.png", "road_curve_tile.png", "road_curve_tile_2.png",
		"road_edge_tile.png", "road_semi_tile.png", "road_zebra_crossing_tile.png",
		"road_zebra_crossing_tile_2.png", "road_zebra_crossing_tile_3.png", "road_zebra_tile.png",
		"street_signs.png", "street_signs_2.png", "street_sign_post.png", "sunat.png",
		"tienda.png", "tienda_shop.png", "traffic_light_conservado.png",
		"tree_map_conservado.png", "tree_map_conservado_2.png"
	]:
		var path: String = "res://assets/ciudad/" + file_name
		if ResourceLoader.exists(path):
			textures[file_name] = load(path)
	var hero_path := "res://assets/heroes/%s.png" % hero
	if ResourceLoader.exists(hero_path):
		textures["hero"] = load(hero_path)

func _load_saved_state() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var data = JSON.parse_string(file.get_as_text())
	file.close()
	if not data is Dictionary:
		return
	hero = str(data.get("hero", "juan"))
	if not ["maria", "juan", "luis"].has(hero):
		hero = "juan"
	coins = int(data.get("coins", 0))
	stars = int(data.get("stars", 0))
	selected_business = str(data.get("region2_business", ""))
	business_game_rewarded = bool(data.get("region2_game_rewarded", false))
	capital = int(data.get("region2_capital", CAPITAL_INICIAL))
	main_scene_path = str(data.get("main_scene_path", "res://scenes/main.tscn"))
	player = Vector2(float(data.get("region2_x", 118.0)), float(data.get("region2_y", 800.0)))
	if selected_business != "" and not _business_exists(selected_business):
		selected_business = ""
	if selected_business == "":
		player = Vector2(118.0, 800.0)

func _save_state() -> void:
	var data: Dictionary = {}
	if FileAccess.file_exists(SAVE_PATH):
		var input := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if input != null:
			var parsed = JSON.parse_string(input.get_as_text())
			input.close()
			if parsed is Dictionary:
				data = parsed
	data["region2_business"] = selected_business
	data["region2_game_rewarded"] = business_game_rewarded
	data["region2_capital"] = capital
	data["region2_x"] = player.x
	data["region2_y"] = player.y
	data["main_scene_path"] = main_scene_path
	var output := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if output != null:
		output.store_string(JSON.stringify(data))
		output.close()

func _business_exists(business_id: String) -> bool:
	for item in BUSINESS_OPTIONS:
		if str(item["id"]) == business_id:
			return true
	return false

func _process(delta: float) -> void:
	elapsed += delta
	if toast_time > 0.0:
		toast_time -= delta
	if mode == "city":
		var motion := Vector2.ZERO
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): motion.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): motion.x += 1.0
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): motion.y -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): motion.y += 1.0
		motion = motion.normalized()
		hero_moving = motion.length() > 0.0
		if hero_moving:
			facing = motion
			_try_move(Vector2(motion.x * SPEED * delta, 0.0))
			_try_move(Vector2(0.0, motion.y * SPEED * delta))
		camera = _camera_for(player)
		var shop_position := Vector2(1145, 1020)
		var shop_distance := player.distance_to(shop_position)
		if shop_distance > 190.0:
			business_game_triggered = false
		elif shop_distance < 145.0 and not business_game_triggered:
			_start_business_game()
	queue_redraw()

func _camera_for(point: Vector2) -> Vector2:
	return Vector2(
		clampf(point.x - SW * 0.5, 0.0, MAP_W - SW),
		clampf(point.y - SH * 0.5, 0.0, MAP_H - SH)
	)

func _try_move(step: Vector2) -> void:
	var candidate := player + step
	candidate.x = clampf(candidate.x, 24.0, MAP_W - 24.0)
	candidate.y = clampf(candidate.y, 24.0, MAP_H - 24.0)
	var body := Rect2(candidate - Vector2(11, 5), Vector2(22, 22))
	for block in collision_rects:
		if body.intersects(block):
			return
	if body.intersects(Rect2(1050, 955, 190, 145)):
		return
	player = candidate
	if player.x <= 76.0 and player.y >= 735.0 and player.y <= 870.0 and not returning_to_region1:
		if RutaT2.bodega_completada:
			returning_to_region1 = true
			_return_to_region1()
		else:
			_show_toast("Debes completar la Bodega Costera antes de regresar a Villa Emprende.")

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if mode == "business_game":
			for i in range(3):
				if _business_answer_rect(i).has_point(event.position):
					_answer_business_question(i)
					get_viewport().set_input_as_handled()
					return
		if mode == "city" and Rect2(802, 500, 146, 30).has_point(event.position):
			_restart_to_level_one()
			get_viewport().set_input_as_handled()
			return
		if mode == "business_select":
			for i in range(BUSINESS_OPTIONS.size()):
				if _business_card_rect(i).has_point(event.position):
					_choose_business(i)
					return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var key: Key = event.keycode
	match mode:
		"welcome":
			if key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				mode = "business_select"
		"business_select":
			if key in [KEY_1, KEY_KP_1]: _choose_business(0)
			elif key in [KEY_2, KEY_KP_2]: _choose_business(1)
			elif key in [KEY_3, KEY_KP_3]: _choose_business(2)
		"business_game":
			if key == KEY_ESCAPE:
				mode = "city"
				_show_toast("Puedes volver a tu negocio cuando quieras")
			elif key in [KEY_1, KEY_KP_1]: _answer_business_question(0)
			elif key in [KEY_2, KEY_KP_2]: _answer_business_question(1)
			elif key in [KEY_3, KEY_KP_3]: _answer_business_question(2)
		"business_feedback":
			if key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				if business_game_index + 1 < business_game_questions.size():
					business_game_index += 1
					mode = "business_game"
				else:
					_finish_business_game()
		"business_result":
			if key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_ESCAPE]:
				mode = "city"
				_show_toast("¡Gracias por atender a tus clientes!")
		"city":
			if key == KEY_ESCAPE:
				mode = "pause"
			elif key in [KEY_E, KEY_ENTER]:
				_interact()
			elif key == KEY_K:
				_save_state()
				_show_toast("Partida guardada")
		"pause":
			if key in [KEY_ESCAPE, KEY_ENTER, KEY_SPACE]:
				mode = "city"
			elif key == KEY_K:
				_save_state()
				_show_toast("Partida guardada")
	queue_redraw()

func _choose_business(index: int) -> void:
	if index < 0 or index >= BUSINESS_OPTIONS.size():
		return
	selected_business = str(BUSINESS_OPTIONS[index]["id"])
	business_game_triggered = false
	capital = CAPITAL_INICIAL if capital <= 0 else capital
	player = Vector2(118.0, 800.0)
	mode = "city"
	_save_state()
	_show_toast("Emprendimiento seleccionado: " + str(BUSINESS_OPTIONS[index]["name"]))

func _resolve_main_scene() -> String:
	if main_scene_path != "" and ResourceLoader.exists(main_scene_path):
		return main_scene_path
	for candidate in ["res://scenes/main.tscn", "res://main.tscn"]:
		if ResourceLoader.exists(candidate):
			return candidate
	return ""

func _return_to_region1() -> void:
	_save_state()
	var data: Dictionary = {}
	var input := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if input != null:
		var parsed = JSON.parse_string(input.get_as_text())
		input.close()
		if parsed is Dictionary:
			data = parsed
	data["return_to_region1"] = true
	data.erase("restart_to_level1")
	var output := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if output != null:
		output.store_string(JSON.stringify(data))
		output.close()
	var target := _resolve_main_scene()
	if target != "":
		get_tree().change_scene_to_file(target)
	else:
		returning_to_region1 = false
		_show_toast("No se encontró la escena principal. Revisa la ruta de main.tscn.")

func _restart_to_level_one() -> void:
	var data: Dictionary = {
		"restart_to_level1": true,
		"level": 1, "coins": 100, "stars": 0,
		"x": 480.0, "y": 655.0, "hero": hero,
		"obtained": {}, "chests": {},
		"cashier_index": 0, "igv_index": 0, "final_index": 0,
		"side_tasks": {}, "delivery_active": false, "delivery_seconds": 0.0,
		"region2_business": "", "region2_capital": 0, "region2_game_rewarded": false,
		"main_scene_path": main_scene_path
	}
	var output := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if output != null:
		output.store_string(JSON.stringify(data))
		output.close()
	var target := _resolve_main_scene()
	if target != "":
		get_tree().change_scene_to_file(target)
	else:
		returning_to_region1 = false
		_show_toast("No se encontró la escena principal. Revisa la ruta de main.tscn.")

func _interact() -> void:
	var shop_position := Vector2(1145, 1020)
	if player.distance_to(shop_position) < 160.0:
		if mode == "city" and not business_game_triggered:
			_start_business_game()
	else:
		_show_toast("Explora la ciudad y acércate a tu emprendimiento.")

func _start_business_game() -> void:
	if selected_business == "":
		return
	business_game_triggered = true
	business_game_index = 0
	business_game_score = 0
	business_game_feedback = ""
	business_game_result = ""
	mode = "business_game"

func _answer_business_question(option_index: int) -> void:
	if mode != "business_game" or business_game_index >= business_game_questions.size():
		return
	var question: Dictionary = business_game_questions[business_game_index]
	var answers: Array = question["answers"]
	if option_index < 0 or option_index >= answers.size():
		return
	var change_given := int(answers[option_index])
	var correct_change := int(question["pago"]) - int(question["total"])
	if change_given == correct_change:
		business_game_score += 1
		business_game_feedback = "¡Correcto! El vuelto es S/ %d." % correct_change
	else:
		business_game_feedback = "Casi. El vuelto correcto era S/ %d." % correct_change
	mode = "business_feedback"

func _finish_business_game() -> void:
	if business_game_score >= 2:
		if not business_game_rewarded:
			capital += 300
			business_game_rewarded = true
			business_game_result = "¡Buen trabajo! Ganaste S/ 300 de capital."
		else:
			business_game_result = "¡Buen trabajo! Ya recibiste la recompensa de esta actividad."
	else:
		business_game_result = "Necesitas 2 respuestas correctas para completar el reto. ¡Puedes intentarlo otra vez!"
	mode = "business_result"
	_save_state()

func _business_answer_rect(index: int) -> Rect2:
	return Rect2(142.0 + index * 228.0, 330.0, 206.0, 76.0)

func _show_toast(message: String) -> void:
	toast_text = message
	toast_time = 2.8

func _business_card_rect(index: int) -> Rect2:
	return Rect2(56.0 + index * 286.0, 190.0, 268.0, 245.0)

func _draw() -> void:
	if mode in ["welcome", "business_select"]:
		_draw_city_backdrop()
	else:
		_draw_city()
	_draw_hud()
	if toast_time > 0.0:
		_draw_panel(Rect2(240, 474, 480, 42), Color("#143d52"), Color("#ffd16a"))
		_draw_text(Vector2(257, 501), toast_text, 15, Color("#fff4dc"))
	match mode:
		"welcome": _draw_welcome()
		"business_select": _draw_business_select()
		"pause": _draw_pause()
		"business_game": _draw_business_game()
		"business_feedback": _draw_business_feedback()
		"business_result": _draw_business_result()

func _draw_city_backdrop() -> void:
	draw_rect(Rect2(0, 0, SW, SH), Color("#83b978"))
	for y in range(0, 9):
		for x in range(0, 16):
			if (x * 13 + y * 7) % 9 == 0:
				draw_circle(Vector2(x * 64 + 23, y * 64 + 22), 8.0, Color(0.32, 0.55, 0.30, 0.25))
	draw_rect(Rect2(0, 390, SW, 95), Color("#59636b"))
	draw_rect(Rect2(0, 390, SW, 5), Color("#d5c4a0"))
	draw_rect(Rect2(0, 480, SW, 5), Color("#d5c4a0"))

func _draw_city() -> void:
	draw_set_transform(-camera)
	draw_rect(Rect2(0, 0, MAP_W, MAP_H), Color("#85b978"))
	# Vegetación sutil en los espacios libres.
	var sx := int(camera.x / GRID) - 1
	var sy := int(camera.y / GRID) - 1
	var ex := int((camera.x + SW) / GRID) + 2
	var ey := int((camera.y + SH) / GRID) + 2
	for gy in range(maxi(0, sy), mini(int(MAP_H / GRID), ey)):
		for gx in range(maxi(0, sx), mini(int(MAP_W / GRID), ex)):
			if (gx * 17 + gy * 31) % 13 == 4:
				draw_circle(Vector2(gx * GRID + 19, gy * GRID + 24), 5.0, Color(0.38, 0.59, 0.31, 0.32))
	# Red vial principal y calles secundarias.
	for x in range(0, int(MAP_W), 64):
		_draw_tile("road_asphalt_tile_3.png", Rect2(x, 800, 64, 64))
		_draw_tile("road_asphalt_tile_3.png", Rect2(x, 320, 64, 64))
	for y in range(480, 1120, 64):
		_draw_tile("road_asphalt_tile_2.png", Rect2(512, y, 64, 64))
		_draw_tile("road_asphalt_tile_2.png", Rect2(1088, y, 64, 64))
		_draw_tile("road_asphalt_tile_2.png", Rect2(1728, y, 64, 64))
	# Cruces y esquinas destacadas.
	_draw_tile("road_zebra_crossing_tile.png", Rect2(1080, 792, 80, 76))
	_draw_tile("road_cross_tile_2.png", Rect2(472, 280, 80, 80))
	_draw_tile("road_cross_tile_2.png", Rect2(1688, 760, 80, 80))
	# Aceras paralelas a la avenida central.
	for x in range(0, int(MAP_W), 64):
		_draw_tile("paving_sidewalk_tile.png", Rect2(x, 736, 64, 64))
		_draw_tile("paving_sidewalk_tile_2.png", Rect2(x, 864, 64, 64))
	for y in range(480, 1120, 64):
		_draw_tile("paving_sidewalk_tile_3.png", Rect2(1024, y, 64, 64))
		_draw_tile("paving_sidewalk_tile_4.png", Rect2(1152, y, 64, 64))
	# Plaza verde con bancas.
	draw_rect(Rect2(390, 430, 470, 230), Color("#70a968"))
	draw_rect(Rect2(390, 430, 470, 230), Color("#d0b78c"), false, 5.0)
	for building in city_buildings:
		var pos: Vector2 = building["pos"]
		var size: Vector2 = building["size"]
		if Rect2(pos, size).intersects(Rect2(camera, Vector2(SW, SH))):
			_draw_texture(str(building["texture"]), Rect2(pos, size))
			_draw_world_label(pos + Vector2(5, size.y + 19), str(building["label"]))
	for deco in decorations:
		var pos: Vector2 = deco["pos"]
		var size: Vector2 = deco["size"]
		if Rect2(pos, size).intersects(Rect2(camera, Vector2(SW, SH))):
			_draw_texture(str(deco["texture"]), Rect2(pos, size))
	# El local del jugador cambia según el emprendimiento elegido.
	var business_texture := _business_texture(selected_business)
	_draw_texture(business_texture, Rect2(1050, 955, 190, 145))
	_draw_world_label(Vector2(1070, 1120), "TU EMPRENDIMIENTO")
	# Señales de orientación.
	_draw_texture("street_signs.png", Rect2(1290, 670, 42, 56))
	# Acceso occidental: conecta con la salida de la Región 1.
	draw_rect(Rect2(24, 748, 150, 104), Color("#d4bd8c"))
	draw_rect(Rect2(24, 780, 150, 40), Color("#59636b"))
	draw_rect(Rect2(24, 780, 150, 3), Color("#e7d6b5"))
	draw_rect(Rect2(24, 817, 150, 3), Color("#e7d6b5"))
	_draw_world_label(Vector2(28, 730), "← REGIÓN 1")
	_draw_world_label(Vector2(28, 875), "VOLVER A VILLA EMPRENDE")
	# Personaje.
	draw_circle(player + Vector2(0, -4), 15.0, Color(0.12, 0.22, 0.22, 0.22))
	var frame: int = [0, 1, 2, 1][int(elapsed * 8.0) % 4] if hero_moving else 1
	var direction: int = 0
	if absf(facing.x) > absf(facing.y):
		direction = 1 if facing.x < 0 else 2
	elif facing.y < 0:
		direction = 3
	if textures.has("hero"):
		var hero_texture: Texture2D = textures["hero"]
		draw_texture_rect_region(hero_texture, Rect2(player.x - 38, player.y - 84, 76, 84), Rect2(frame * 96, direction * 96, 96, 96))
	else:
		draw_circle(player, 17.0, Color("#e7b36d"))
	draw_set_transform(Vector2.ZERO)

func _draw_hud() -> void:
	_draw_panel(Rect2(12, 12, 480, 88), Color("#123b52"), Color("#ffd16a"))
	_draw_text(Vector2(28, 39), "TRIBUTA PERÚ  /  REGIÓN 2", 21, Color("#ffd16a"))
	_draw_text(Vector2(28, 66), "Negocio: " + _business_name(selected_business), 16, Color("#fff4dc"))
	_draw_panel(Rect2(690, 12, 258, 88), Color("#123b52"), Color("#ffd16a"))
	_draw_text(Vector2(708, 40), "CAPITAL: S/ %s" % _format_number(capital), 19, Color("#ffd16a"))
	_draw_text(Vector2(708, 69), "Monedas: %d   ★ %d" % [coins, stars], 15, Color("#fff4dc"))
	_draw_panel(Rect2(14, 505, 550, 25), Color("#123b52"), Color("#7895a4"))
	_draw_text(Vector2(25, 523), "WASD / FLECHAS: moverse    E: interactuar    K: guardar    ESC: pausa", 13, Color("#fff4dc"))
	if mode == "city":
		_draw_panel(Rect2(802, 500, 146, 30), Color("#7b3038"), Color("#ffd16a"))
		_draw_text(Vector2(814, 520), "VOLVER AL NIVEL 1", 12, Color("#fff4dc"))

func _draw_welcome() -> void:
	_draw_dim()
	_draw_panel(Rect2(112, 92, 736, 354), Color("#fff4df"), Color("#ffd16a"), 3.0)
	draw_rect(Rect2(119, 99, 722, 57), Color("#123b52"))
	_draw_text(Vector2(151, 137), "¡BIENVENIDO A LA REGIÓN 2!", 27, Color("#ffd16a"))
	_draw_text(Vector2(164, 205), "Has completado las cinco misiones de Villa Emprende.", 20, Color("#183148"))
	_draw_text(Vector2(164, 246), "Ahora llegas a una nueva ciudad para iniciar tu propio negocio.", 18, Color("#183148"))
	_draw_panel(Rect2(285, 280, 390, 75), Color("#e4f0dc"), Color("#4e8c65"))
	_draw_text(Vector2(337, 311), "CAPITAL INICIAL", 17, Color("#315b47"))
	_draw_text(Vector2(376, 341), "S/ %s" % _format_number(capital), 27, Color("#245c45"))
	_draw_text(Vector2(302, 405), "ENTER: elegir qué emprendimiento iniciar", 18, Color("#36586a"))

func _draw_business_select() -> void:
	_draw_dim()
	_draw_panel(Rect2(36, 58, 888, 430), Color("#fff4df"), Color("#ffd16a"), 3.0)
	_draw_text(Vector2(210, 104), "ELIGE TU PRIMER EMPRENDIMIENTO", 25, Color("#183148"))
	_draw_text(Vector2(285, 136), "Tu capital disponible es S/ %s" % _format_number(capital), 17, Color("#416273"))
	for i in range(BUSINESS_OPTIONS.size()):
		var item: Dictionary = BUSINESS_OPTIONS[i]
		var card := _business_card_rect(i)
		_draw_panel(card, Color("#e7eee4"), Color("#638b7c"), 2.0)
		_draw_text(card.position + Vector2(18, 30), "%d. %s" % [i + 1, str(item["name"])], 18, Color("#183148"))
		_draw_texture(str(item["texture"]), Rect2(card.position.x + 77, card.position.y + 48, 112, 100))
		_draw_text(card.position + Vector2(18, 177), str(item["description"]), 13, Color("#36586a"))
		_draw_text(card.position + Vector2(70, 222), "SELECCIONAR", 15, Color("#245c45"))
	_draw_text(Vector2(319, 465), "Pulsa 1, 2 o 3, o haz clic en una tarjeta", 16, Color("#36586a"))

func _draw_pause() -> void:
	_draw_dim()
	_draw_panel(Rect2(245, 150, 470, 230), Color("#123b52"), Color("#ffd16a"), 3.0)
	_draw_text(Vector2(415, 210), "PAUSA", 31, Color("#ffd16a"))
	_draw_text(Vector2(300, 265), "ESC / ENTER: volver a la ciudad", 18, Color("#fff4dc"))
	_draw_text(Vector2(300, 302), "K: guardar partida", 18, Color("#fff4dc"))

func _draw_business_game() -> void:
	_draw_dim()
	_draw_panel(Rect2(92, 48, 776, 440), Color("#fff4df"), Color("#ffd16a"), 3.0)
	draw_rect(Rect2(100, 56, 760, 62), Color("#123b52"))
	_draw_text(Vector2(128, 94), "LA CAJA DEL EMPRENDEDOR", 27, Color("#ffd16a"))
	_draw_text(Vector2(128, 146), "%s  ·  CLIENTE %d DE 3" % [_business_name(selected_business).to_upper(), business_game_index + 1], 16, Color("#416273"))
	var question: Dictionary = business_game_questions[business_game_index]
	_draw_panel(Rect2(148, 174, 664, 132), Color("#e5efdf"), Color("#6b9a78"), 2.0)
	# Mostrador y monedas dibujados con primitivas, sin imágenes externas.
	draw_circle(Vector2(190, 216), 19, Color("#f4bd4c"))
	draw_circle(Vector2(190, 216), 11, Color("#ffe7a1"))
	_draw_text(Vector2(224, 210), "PEDIDO: " + str(question["item"]), 22, Color("#183148"))
	_draw_text(Vector2(224, 247), "TOTAL: S/ %d     PAGA CON: S/ %d" % [int(question["total"]), int(question["pago"])], 20, Color("#245c45"))
	_draw_text(Vector2(224, 280), "¿Cuánto vuelto debes entregar?", 18, Color("#36586a"))
	var answers: Array = question["answers"]
	for i in range(3):
		var r := _business_answer_rect(i)
		_draw_panel(r, Color("#e8edf4"), Color("#638b9a"), 2.0)
		_draw_text(r.position + Vector2(16, 27), "%d. " % (i + 1), 19, Color("#bd7738"))
		_draw_text(r.position + Vector2(54, 48), "S/ %d" % int(answers[i]), 25, Color("#183148"))
	_draw_text(Vector2(232, 438), "ELIGE 1, 2 o 3  ·  También puedes hacer clic en una respuesta", 16, Color("#36586a"))
	_draw_text(Vector2(387, 468), "ESC: salir del reto", 14, Color("#7a5960"))

func _draw_business_feedback() -> void:
	_draw_business_game()
	_draw_dim()
	_draw_panel(Rect2(190, 170, 580, 205), Color("#fff4df"), Color("#ffd16a"), 3.0)
	var correcto := business_game_feedback.begins_with("¡Correcto!")
	_draw_text(Vector2(315, 228), "¡MUY BIEN!" if correcto else "REVISA EL VUELTO", 27, Color("#245c45") if correcto else Color("#a44043"))
	_draw_text(Vector2(250, 278), business_game_feedback, 19, Color("#183148"))
	_draw_text(Vector2(302, 333), "ENTER: continuar", 18, Color("#36586a"))

func _draw_business_result() -> void:
	_draw_dim()
	_draw_panel(Rect2(150, 115, 660, 310), Color("#fff4df"), Color("#ffd16a"), 3.0)
	draw_rect(Rect2(158, 123, 644, 62), Color("#123b52"))
	_draw_text(Vector2(310, 163), "JORNADA COMPLETADA", 27, Color("#ffd16a"))
	_draw_text(Vector2(325, 235), "RESULTADO: %d / 3" % business_game_score, 29, Color("#183148"))
	_draw_text(Vector2(220, 292), business_game_result, 17, Color("#245c45") if business_game_score >= 2 else Color("#a44043"))
	_draw_text(Vector2(330, 365), "ENTER: volver a la ciudad", 18, Color("#36586a"))

func _draw_dim() -> void:
	draw_rect(Rect2(0, 0, SW, SH), Color(0.03, 0.08, 0.14, 0.78))

func _draw_panel(rect: Rect2, fill: Color, border: Color, thickness: float = 2.0) -> void:
	draw_rect(rect, Color("#10283b"))
	draw_rect(rect.grow(-3), fill)
	draw_rect(rect.grow(-2), border, false, thickness)

func _draw_text(pos: Vector2, value: String, size: int, color: Color) -> void:
	draw_string(font, pos, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func _draw_world_label(pos: Vector2, value: String) -> void:
	draw_string(font, pos + Vector2(1, 1), value, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#182c42"))
	draw_string(font, pos, value, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#fff4df"))

func _draw_tile(file_name: String, rect: Rect2) -> void:
	_draw_texture(file_name, rect)

func _draw_texture(file_name: String, rect: Rect2) -> void:
	if textures.has(file_name):
		draw_texture_rect(textures[file_name], rect, false)

func _business_texture(business_id: String) -> String:
	for item in BUSINESS_OPTIONS:
		if str(item["id"]) == business_id:
			return str(item["texture"])
	return "bodega.png"

func _business_name(business_id: String) -> String:
	for item in BUSINESS_OPTIONS:
		if str(item["id"]) == business_id:
			return str(item["name"])
	return "Por elegir"

func _format_number(value: int) -> String:
	var raw := str(value)
	var result := ""
	var count := 0
	for i in range(raw.length() - 1, -1, -1):
		result = raw.substr(i, 1) + result
		count += 1
		if count % 3 == 0 and i > 0:
			result = "," + result
	return result
