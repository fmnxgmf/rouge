extends Control

var is_victory = false

func _ready() -> void:
	if is_victory:
		$VBoxContainer/MessageLabel.text = "胜利！"
	else:
		$VBoxContainer/MessageLabel.text = "失败..."

	$VBoxContainer/RestartButton.pressed.connect(_on_restart_pressed)
	$VBoxContainer/MenuButton.pressed.connect(_on_menu_pressed)

func _on_restart_pressed() -> void:
	get_tree().reload_current_scene()

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main/main_menu.tscn")
