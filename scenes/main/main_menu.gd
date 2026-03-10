extends Control

func _ready() -> void:
	$VBoxContainer/StartButton.pressed.connect(_on_start_pressed)

func _on_start_pressed() -> void:
	GameManager.start_game()
	get_tree().change_scene_to_file("res://scenes/main/game.tscn")
