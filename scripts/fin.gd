extends Control

func _ready():
	$Motivo.text = GameState.motivo_fin
	$Boton.pressed.connect(_on_boton_pressed)

func _on_boton_pressed():
	if scene_file_path == "res://esenas/victoria.tscn":
		RutaT2.avanzar(4)
		return
	GameState.reiniciar()
	HUD.cambiar_escena("res://esenas/mundo.tscn")
