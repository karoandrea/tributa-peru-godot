extends RefCounted

static func aplicar(sprite: AnimatedSprite2D, textura: Texture2D, alto: float, fase: int) -> void:
	var cuadros := SpriteFrames.new()
	cuadros.set_animation_speed("default", 2.0)
	for indice in [0, 0, 1, 2, 2, 1]:
		var atlas := AtlasTexture.new()
		atlas.atlas = textura
		atlas.region = Rect2(indice * 256, 0, 256, 256)
		cuadros.add_frame("default", atlas)
	sprite.sprite_frames = cuadros
	sprite.scale = Vector2.ONE * alto / 256.0
	sprite.play("default")
	sprite.frame = fase % 6
