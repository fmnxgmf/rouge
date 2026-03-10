extends CharacterBody2D
class_name EntityBase
# 实体基类 - 玩家和敌人的共同父类

@export var max_health: int = 100
@export var move_speed: float = 200.0

var current_health: int

func _ready() -> void:
	current_health = max_health

func take_damage(amount: int) -> void:
	current_health -= amount
	if current_health <= 0:
		die()

func heal(amount: int) -> void:
	current_health = min(current_health + amount, max_health)

func die() -> void:
	queue_free()
