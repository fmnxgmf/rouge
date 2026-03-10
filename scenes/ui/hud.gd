extends CanvasLayer

@onready var level_label = $MarginContainer/VBoxContainer/LevelLabel
@onready var kill_label = $MarginContainer/VBoxContainer/KillLabel
@onready var health_label = $MarginContainer/VBoxContainer/HealthLabel
@onready var turn_label = $MarginContainer/VBoxContainer/TurnLabel

func _ready() -> void:
	EventBus.player_health_changed.connect(_on_health_changed)
	EventBus.turn_started.connect(_on_turn_started)
	EventBus.enemy_died.connect(_on_enemy_died)
	level_label.text = "关卡: %d" % GameManager.current_level
	kill_label.text = "击杀: %d" % GameManager.kill_count

func _on_health_changed(health: int, max_health: int) -> void:
	health_label.text = "生命值: %d/%d" % [health, max_health]

func _on_turn_started(entity: Node) -> void:
	if entity.is_in_group("player"):
		turn_label.text = "你的回合"
	else:
		turn_label.text = "敌人回合"

func _on_enemy_died(_enemy: Node) -> void:
	kill_label.text = "击杀: %d" % GameManager.kill_count
