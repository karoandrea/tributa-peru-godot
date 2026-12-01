extends CharacterBody2D

const VELOCIDAD = 195.0
@onready var animacion = $AnimatedSprite2D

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
	animacion.global_position = global_position + Vector2(0,-23)
	$Camera2D.zoom = Vector2.ONE * 1.42

func _physics_process(_delta):
	var dir = Input.get_vector("IZQUIERDA", "DERECHA", "ARRIBA", "ABAJO")
	velocity = dir * VELOCIDAD
	move_and_slide()

	if get_position_delta().length_squared() < 0.0001:
		animacion.animation = "reposo_" + str(animacion.animation).trim_prefix("reposo_")
	elif abs(dir.x) > abs(dir.y):
		animacion.play("derecha" if dir.x > 0 else "izquierda")
	else:
		animacion.play("abajo" if dir.y > 0 else "arriba")
