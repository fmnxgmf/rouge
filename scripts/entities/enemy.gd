extends EntityBase
class_name Enemy

const TILE_SIZE = 16
const CHASE_RANGE = 8
var player: Node = null
var game_node = null

# 敌人类型
enum EnemyType {
	SLIME,
	SKELETON,
	BAT,
}

# 敌人纹理
var textures: Dictionary = {
	EnemyType.SLIME: [
		preload("res://assets/sprites/enemies/slime_1.png"),
		preload("res://assets/sprites/enemies/slime_2.png"),
		preload("res://assets/sprites/enemies/slime_3.png"),
		preload("res://assets/sprites/enemies/slime_4.png"),
	],
	EnemyType.SKELETON: [
		preload("res://assets/sprites/enemies/skeleton_1.png"),
		preload("res://assets/sprites/enemies/skeleton_2.png"),
	],
	EnemyType.BAT: [
		preload("res://assets/sprites/enemies/bat_1.png"),
		preload("res://assets/sprites/enemies/bat_2.png"),
		preload("res://assets/sprites/enemies/bat_3.png"),
		preload("res://assets/sprites/enemies/bat_4.png"),
	],
}

var enemy_type: EnemyType = EnemyType.SLIME
var anim_frame: int = 0
var anim_timer: float = 0.0
const ANIM_SPEED: float = 0.3

func _ready() -> void:
	super._ready()

	# 随机选择敌人类型
	var types = EnemyType.keys()
	enemy_type = EnemyType[types[randi() % types.size()]]

	# 根据敌人类型设置属性
	match enemy_type:
		EnemyType.SLIME:
			max_health = 30
			current_health = 30
		EnemyType.SKELETON:
			max_health = 50
			current_health = 50
		EnemyType.BAT:
			max_health = 20
			current_health = 20

	add_to_group("enemies")
	EventBus.turn_started.connect(_on_turn_started)
	_update_sprite()

func _process(delta: float) -> void:
	# 播放动画
	anim_timer += delta
	if anim_timer >= ANIM_SPEED:
		anim_timer = 0
		anim_frame = (anim_frame + 1) % textures[enemy_type].size()
		_update_sprite()

func _update_sprite() -> void:
	var sprite = get_node_or_null("Sprite2D")
	if sprite and textures.has(enemy_type):
		sprite.texture = textures[enemy_type][anim_frame]

func _on_turn_started(entity: Node) -> void:
	if entity != self:
		return

	if not player:
		player = get_tree().get_first_node_in_group("player")

	if player:
		ai_turn()

	TurnSystem.end_turn()

func ai_turn() -> void:
	var distance = position.distance_to(player.position)
	if distance > CHASE_RANGE * TILE_SIZE:
		return

	var direction = (player.position - position).normalized()
	var move_dir = Vector2.ZERO

	if abs(direction.x) > abs(direction.y):
		move_dir = Vector2(sign(direction.x), 0)
	else:
		move_dir = Vector2(0, sign(direction.y))

	try_move(move_dir)

func try_move(direction: Vector2) -> void:
	var target_pos = position + direction * TILE_SIZE

	if is_wall_at(target_pos):
		return

	if player and target_pos.distance_to(player.position) < 5:
		attack(player)
		return

	position = target_pos

func attack(target: Node) -> void:
	target.take_damage(10)
	EventBus.enemy_damaged.emit(self, 10)

func die() -> void:
	GameManager.kill_count += 1
	EventBus.enemy_died.emit(self)
	TurnSystem.remove_entity(self)
	check_win_condition()
	super.die()

func check_win_condition() -> void:
	await get_tree().create_timer(0.1).timeout
	var remaining = get_tree().get_nodes_in_group("enemies").size()
	if remaining == 0:
		var game = get_tree().get_first_node_in_group("game")
		if game:
			game.show_victory()

func is_wall_at(pos: Vector2) -> bool:
	if not game_node:
		game_node = get_parent().get_parent()
	var grid_x = int(pos.x / TILE_SIZE)
	var grid_y = int(pos.y / TILE_SIZE)
	if grid_x < 0 or grid_y < 0 or grid_x >= game_node.level_data.tiles.size() or grid_y >= game_node.level_data.tiles[0].size():
		return true
	return game_node.level_data.tiles[grid_x][grid_y] == 1
