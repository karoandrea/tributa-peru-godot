extends Node2D

func _ready():
	if GameState.tiene_spawn:
		$Player.global_position = GameState.spawn_pos
		GameState.tiene_spawn = false

	var actor := $Player/Player
	actor.ajustar_colision_pies()
	var camara: Camera2D = actor.get_node("Camera2D")
	camara.top_level = true
	camara.global_position = to_global(Vector2(1060,235))
	camara.zoom = Vector2.ONE * 1.2
	camara.force_update_scroll()
	var sprite: AnimatedSprite2D = actor.get_node("AnimatedSprite2D")
	sprite.global_scale = Vector2.ONE * 0.64
	sprite.global_position = actor.global_position + Vector2(0,-28)
