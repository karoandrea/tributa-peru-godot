extends CharacterBody2D

const VELOCIDAD = 150.0
@onready var animacion = $AnimatedSprite2D

func _ready() -> void:
	var textura: Texture2D = load("res://assets/mision/%s.svg" % RutaT2.personaje)
	var cuadros := SpriteFrames.new()
	var nombres := ["abajo", "izquierda", "derecha", "arriba"]
	for fila in range(4):
		cuadros.add_animation(nombres[fila])
		cuadros.set_animation_speed(nombres[fila], 8)
		for columna in [1, 0, 1, 2]:
			var atlas := AtlasTexture.new()
			atlas.atlas = textura
			atlas.region = Rect2(columna * 96, fila * 96, 96, 96)
			cuadros.add_frame(nombres[fila], atlas)
	animacion.sprite_frames = cuadros
	animacion.animation = "abajo"
	animacion.scale = Vector2(1.8, 1.8)

func _physics_process(_delta):
	var dir = Input.get_vector("IZQUIERDA", "DERECHA", "ARRIBA", "ABAJO")
	velocity = dir * VELOCIDAD
	move_and_slide()

	if dir == Vector2.ZERO:
		animacion.stop()
	elif abs(dir.x) > abs(dir.y):
		animacion.play("derecha" if dir.x > 0 else "izquierda")
	else:
		animacion.play("abajo" if dir.y > 0 else "arriba")
