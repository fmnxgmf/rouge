extends Node2D

const TILE_SIZE = 16
const MAP_WIDTH = 40
const MAP_HEIGHT = 30

var level_generator = LevelGenerator.new()
var level_data: Dictionary
var player_scene = preload("res://scenes/player/player.tscn")
var enemy_scene = preload("res://scenes/enemies/enemy.tscn")

# 瓦片纹理
var tileset_image: Image

@onready var tile_map: TileMap = $Level/TileMap

func _ready() -> void:
	add_to_group("game")
	setup_tileset()
	generate_level()
	spawn_player()
	spawn_enemies()
	TurnSystem.start_turn()

func setup_tileset() -> void:
	# 加载 Kenney 瓦片图片
	var texture = load("res://assets/sprites/tiles/dungeon_tiles.png")
	if not texture:
		return

	# 创建图片
	tileset_image = texture.get_image()
	if not tileset_image:
		return

	# 创建简单的 TileSet
	var tile_set = TileSet.new()
	tile_set.tile_size = Vector2i(16, 16)

	# 创建简单的 source（只用一张大图）
	var source = TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = Vector2i(16, 16)

	# 创建多个瓦片位置供随机使用
	for i in range(34):  # 34x34 瓦片
		for j in range(34):
			source.create_tile(Vector2i(i, j))

	tile_set.add_source(source)
	tile_map.tile_set = tile_set

func generate_level() -> void:
	level_data = level_generator.generate_level(MAP_WIDTH, MAP_HEIGHT)
	create_tile_visuals()

func create_tile_visuals() -> void:
	tile_map.clear()

	for x in range(MAP_WIDTH):
		for y in range(MAP_HEIGHT):
			var tile_type = level_data.tiles[x][y]
			_set_tile(tile_type, x, y)

func _set_tile(tile_type: int, x: int, y: int) -> void:
	var pos = Vector2i(x, y)

	match tile_type:
		LevelGenerator.TileType.FLOOR:
			# 随机选择地板 (0-4列，第0行)
			var variant = randi() % 5
			tile_map.set_cell(0, pos, 0, Vector2i(variant, 0))

		LevelGenerator.TileType.WALL:
			# 墙壁 (第0列，第1行)
			tile_map.set_cell(0, pos, 0, Vector2i(0, 1))

		LevelGenerator.TileType.EXIT:
			# 楼梯 (第10列，第1行)
			tile_map.set_cell(0, pos, 0, Vector2i(10, 1))

		LevelGenerator.TileType.TRAP:
			tile_map.set_cell(0, pos, 0, Vector2i(0, 1))

func spawn_player() -> void:
	var spawn_pos: Vector2i = level_data.player_spawn
	var world_pos = Vector2(spawn_pos.x * TILE_SIZE, spawn_pos.y * TILE_SIZE)

	var player = player_scene.instantiate()
	player.position = world_pos
	$Player.add_child(player)
	TurnSystem.add_entity(player)

func spawn_enemies() -> void:
	var enemy_spawns: Array = level_data.get("enemy_spawns", [])

	for spawn_pos in enemy_spawns:
		var enemy = enemy_scene.instantiate()
		var world_pos = Vector2(spawn_pos.x * TILE_SIZE, spawn_pos.y * TILE_SIZE)
		enemy.position = world_pos
		$Enemies.add_child(enemy)
		TurnSystem.add_entity(enemy)

func show_victory() -> void:
	if GameManager.current_level >= GameManager.MAX_LEVEL:
		var game_over_scene = load("res://scenes/ui/game_over.tscn").instantiate()
		game_over_scene.is_victory = true
		add_child(game_over_scene)
	else:
		next_level()

func next_level() -> void:
	GameManager.current_level += 1
	get_tree().reload_current_scene()
