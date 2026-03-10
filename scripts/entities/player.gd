extends EntityBase
class_name Player

const TILE_SIZE = 16
var is_my_turn = false
var game_node = null
var last_direction = Vector2.RIGHT
var bullet_scene = preload("res://scenes/player/bullet.tscn")
var move_delay = 0.0
var move_delay_time = 0.18

func _ready() -> void:
	super._ready()
	max_health = 100
	current_health = max_health
	add_to_group("player")
	EventBus.turn_started.connect(_on_turn_started)
	EventBus.player_health_changed.emit(current_health, max_health)

func _on_turn_started(entity: Node) -> void:
	is_my_turn = (entity == self)

func _process(delta: float) -> void:
	if not is_my_turn:
		return

	move_delay -= delta
	if move_delay > 0:
		return

	var direction = Vector2.ZERO
	if Input.is_action_pressed("move_up"):
		direction = Vector2.UP
	elif Input.is_action_pressed("move_down"):
		direction = Vector2.DOWN
	elif Input.is_action_pressed("move_left"):
		direction = Vector2.LEFT
	elif Input.is_action_pressed("move_right"):
		direction = Vector2.RIGHT

	if direction != Vector2.ZERO:
		last_direction = direction
		try_move(direction)
		TurnSystem.end_turn()
		move_delay = move_delay_time

func _input(event: InputEvent) -> void:
	if not is_my_turn:
		return

	if event.is_action_pressed("shoot"):
		shoot()
		TurnSystem.end_turn()
		return

	var direction = Vector2.ZERO
	if event.is_action_pressed("move_up"):
		direction = Vector2.UP
	elif event.is_action_pressed("move_down"):
		direction = Vector2.DOWN
	elif event.is_action_pressed("move_left"):
		direction = Vector2.LEFT
	elif event.is_action_pressed("move_right"):
		direction = Vector2.RIGHT

	if direction != Vector2.ZERO:
		last_direction = direction
		try_move(direction)
		TurnSystem.end_turn()

func try_move(direction: Vector2) -> void:
	var target_pos = position + direction * TILE_SIZE

	if is_wall_at(target_pos):
		return

	var enemy = get_enemy_at(target_pos)
	if enemy:
		attack(enemy)
		return

	position = target_pos
	EventBus.player_moved.emit(position)

	# 检查是否到达出口
	_check_exit()

func _check_exit() -> void:
	if not game_node:
		game_node = get_parent().get_parent()
	var player_tile = Vector2i(int(position.x / TILE_SIZE), int(position.y / TILE_SIZE))
	var exit_pos: Vector2i = game_node.level_data.get("exit_pos", Vector2i(-1, -1))

	if player_tile == exit_pos:
		game_node.show_victory()

func attack(enemy: Node) -> void:
	enemy.take_damage(20)

func shoot() -> void:
	var bullet = bullet_scene.instantiate()
	bullet.position = position + Vector2(16, 16)
	bullet.direction = last_direction
	get_parent().get_parent().add_child(bullet)

func take_damage(amount: int) -> void:
	super.take_damage(amount)
	EventBus.player_health_changed.emit(current_health, max_health)

func die() -> void:
	EventBus.player_died.emit()
	GameManager.game_over()
	var game = get_tree().get_first_node_in_group("game")
	if game:
		var game_over_scene = load("res://scenes/ui/game_over.tscn").instantiate()
		game_over_scene.is_victory = false
		game.add_child(game_over_scene)
	super.die()

func is_wall_at(pos: Vector2) -> bool:
	if not game_node:
		game_node = get_parent().get_parent()
	var grid_x = int(pos.x / TILE_SIZE)
	var grid_y = int(pos.y / TILE_SIZE)
	if grid_x < 0 or grid_y < 0 or grid_x >= game_node.level_data.tiles.size() or grid_y >= game_node.level_data.tiles[0].size():
		return true
	var tile_type = game_node.level_data.tiles[grid_x][grid_y]
	# 墙壁(1)和陷阱(3)是障碍物，出口(2)可以走
	return tile_type == 1 or tile_type == 3

func get_enemy_at(pos: Vector2) -> Node:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.position.distance_to(pos) < 20:
			return enemy
	return null
