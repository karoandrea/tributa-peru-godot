extends CharacterBody2D

const VELOCIDAD = 195.0
@onready var animacion = $AnimatedSprite2D

var area_ciudad := Rect2()
var camara_ciudad: Camera2D
var pie_anterior := Vector2.ZERO
const DESFASE_VISUAL := Vector2(0,-23)
const PIES_CIUDAD := Vector2(0,-33)

func ajustar_colision_pies() -> void:
	var pies := CircleShape2D.new()
	pies.radius = 5.0
	var colision: CollisionShape2D = $CollisionShape2D
	colision.transform = Transform2D.IDENTITY
	colision.shape = pies

func preparar_ciudad(limites: Rect2) -> void:
	area_ciudad = limites.grow_individual(-9,-62,-9,-10)
	ajustar_colision_pies()
	pie_anterior = global_position
	camara_ciudad = $Camera2D
	# Mismo encuadre 1:1 de la Sierra, conservando el tamaño visible del héroe.
	camara_ciudad.zoom = Vector2.ONE
	animacion.global_scale = Vector2.ONE * 0.76
	animacion.global_position = global_position + PIES_CIUDAD
	camara_ciudad.top_level = true
	camara_ciudad.global_position = global_position
	camara_ciudad.process_callback = Camera2D.CAMERA2D_PROCESS_IDLE
	camara_ciudad.limit_left = roundi(limites.position.x)
	camara_ciudad.limit_top = roundi(limites.position.y)
	camara_ciudad.limit_right = roundi(limites.end.x)
	camara_ciudad.limit_bottom = roundi(limites.end.y)
	camara_ciudad.force_update_scroll()

func _process(_delta: float) -> void:
	if not camara_ciudad: return
	# Interpolar el dibujo y la cámara juntos entre los pasos físicos.
	var pie := pie_anterior.lerp(global_position, Engine.get_physics_interpolation_fraction()).round()
	animacion.global_position = pie + PIES_CIUDAD
	if camara_ciudad.global_position != pie:
		camara_ciudad.global_position = pie

func _ready() -> void:
	var textura: Texture2D = load("res://assets/mision/%s_caminar.png" % RutaT2.personaje)
	var cuadros := SpriteFrames.new()
	var nombres := ["abajo", "izquierda", "derecha", "arriba"]
	for fila in range(4):
		cuadros.add_animation(nombres[fila])
		cuadros.set_animation_speed(nombres[fila], 14)
		for columna in range(1, 9):
			var atlas := AtlasTexture.new()
			atlas.atlas = textura
			atlas.region = Rect2(columna * 96, fila * 96, 96, 96)
			cuadros.add_frame(nombres[fila], atlas)
		var reposo := "reposo_" + str(nombres[fila])
		cuadros.add_animation(reposo)
		var quieto := AtlasTexture.new()
		quieto.atlas = textura
		quieto.region = Rect2(0, fila * 96, 96, 96)
		cuadros.add_frame(reposo, quieto)
	animacion.sprite_frames = cuadros
	animacion.animation = "abajo"
	# Los tres escenarios escalan el nodo contenedor de forma diferente.
	# Sitúa los pies sobre el cuerpo físico y conserva la proporción del atlas.
	animacion.global_rotation = 0
	animacion.global_scale = Vector2.ONE * 0.54
	animacion.global_position = global_position + DESFASE_VISUAL
	$Camera2D.zoom = Vector2.ONE * 1.42

func _physics_process(_delta):
	var dir = (Input.get_vector("IZQUIERDA", "DERECHA", "ARRIBA", "ABAJO") + Input.get_vector("ui_left","ui_right","ui_up","ui_down")).limit_length()
	velocity = dir * VELOCIDAD
	pie_anterior = global_position
	move_and_slide()
	if area_ciudad.has_area(): global_position = global_position.clamp(area_ciudad.position,area_ciudad.end)

	if get_position_delta().length_squared() < 0.0001:
		animacion.animation = "reposo_" + str(animacion.animation).trim_prefix("reposo_")
	elif abs(dir.x) > abs(dir.y):
		animacion.play("derecha" if dir.x > 0 else "izquierda")
	else:
		animacion.play("abajo" if dir.y > 0 else "arriba")
