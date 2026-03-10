extends RefCounted
class_name LevelGenerator
# 关卡生成器 - 程序化生成地牢

const ROOM_MIN_SIZE = 4
const ROOM_MAX_SIZE = 10
const MAX_ROOMS = 20

## 瓦片类型
enum TileType {
	FLOOR = 0,  # 地板
	WALL = 1,   # 墙壁
	EXIT = 2,   # 出口/楼梯
	TRAP = 3,   # 陷阱
}

func generate_level(width: int, height: int) -> Dictionary:
	var rooms: Array = []
	var tiles: Array = _init_tiles(width, height)

	# 生成房间
	for i in range(MAX_ROOMS):
		var room = _create_random_room(width, height)
		if _can_place_room(room, rooms):
			_carve_room(room, tiles)
			if rooms.size() > 0:
				_create_corridor(rooms[-1], room, tiles)
			rooms.append(room)

	# 确保至少有1个房间
	if rooms.is_empty():
		return generate_level(width, height)

	# 获取特殊位置
	var player_spawn = _get_room_center(rooms[0])
	var exit_pos = _get_room_center(rooms[-1])

	# 设置出口
	tiles[exit_pos.x][exit_pos.y] = TileType.EXIT

	# 敌人生成点（除第一个房间外的其他房间）
	var enemy_spawns = _distribute_enemies(rooms)

	# 物品生成点
	var item_spawns = _distribute_items(rooms)

	return {
		"tiles": tiles,
		"rooms": rooms,
		"player_spawn": player_spawn,
		"exit_pos": exit_pos,
		"enemy_spawns": enemy_spawns,
		"item_spawns": item_spawns,
	}

func _init_tiles(width: int, height: int) -> Array:
	var tiles: Array = []
	for x in range(width):
		tiles.append([])
		for y in range(height):
			tiles[x].append(TileType.WALL)
	return tiles

func _create_random_room(map_width: int, map_height: int) -> Rect2i:
	var w = randi_range(ROOM_MIN_SIZE, ROOM_MAX_SIZE)
	var h = randi_range(ROOM_MIN_SIZE, ROOM_MAX_SIZE)
	var x = randi_range(1, map_width - w - 1)
	var y = randi_range(1, map_height - h - 1)
	return Rect2i(x, y, w, h)

func _can_place_room(new_room: Rect2i, existing_rooms: Array) -> bool:
	for room in existing_rooms:
		var expanded = new_room.grow(1)
		if expanded.intersects(room):
			return false
	return true

func _carve_room(room: Rect2i, tiles: Array) -> void:
	for x in range(room.position.x, room.position.x + room.size.x):
		for y in range(room.position.y, room.position.y + room.size.y):
			tiles[x][y] = TileType.FLOOR

func _create_corridor(room1: Rect2i, room2: Rect2i, tiles: Array) -> void:
	var start = _get_room_center(room1)
	var end = _get_room_center(room2)

	# 随机选择先水平还是先垂直
	if randf() > 0.5:
		# 水平 -> 垂直
		_carve_horizontal_corridor(start.x, end.x, start.y, tiles)
		_carve_vertical_corridor(start.y, end.y, end.x, tiles)
	else:
		# 垂直 -> 水平
		_carve_vertical_corridor(start.y, end.y, start.x, tiles)
		_carve_horizontal_corridor(start.x, end.x, end.y, tiles)

func _carve_horizontal_corridor(x1: int, x2: int, y: int, tiles: Array) -> void:
	for x in range(min(x1, x2), max(x1, x2) + 1):
		if x >= 0 and x < tiles.size() and y >= 0 and y < tiles[0].size():
			tiles[x][y] = TileType.FLOOR
			# 走廊宽度为2
			if y + 1 < tiles[0].size():
				tiles[x][y + 1] = TileType.FLOOR

func _carve_vertical_corridor(y1: int, y2: int, x: int, tiles: Array) -> void:
	for y in range(min(y1, y2), max(y1, y2) + 1):
		if x >= 0 and x < tiles.size() and y >= 0 and y < tiles[0].size():
			tiles[x][y] = TileType.FLOOR
			# 走廊宽度为2
			if x + 1 < tiles.size():
				tiles[x + 1][y] = TileType.FLOOR

func _get_room_center(room: Rect2i) -> Vector2i:
	return Vector2i(
		room.position.x + room.size.x / 2,
		room.position.y + room.size.y / 2
	)

func _distribute_enemies(rooms: Array) -> Array:
	var spawns: Array = []

	# 从第2个房间开始生成敌人
	for i in range(1, rooms.size()):
		var room = rooms[i]
		# 根据距离调整敌人生成数量
		var distance_factor = i  # 越远越多
		var spawn_count = randi() % 2 + (distance_factor / 3) + 1
		spawn_count = min(spawn_count, 3)  # 最多3个

		for j in range(spawn_count):
			var spawn_pos = Vector2i(
				room.position.x + randi() % room.size.x,
				room.position.y + randi() % room.size.y
			)
			spawns.append(spawn_pos)

	return spawns

func _distribute_items(rooms: Array) -> Array:
	var spawns: Array = []

	# 随机在房间内生成物品点
	for i in range(2, rooms.size()):
		if randf() > 0.7:  # 30%概率生成
			var room = rooms[i]
			var spawn_pos = Vector2i(
				room.position.x + randi() % room.size.x,
				room.position.y + randi() % room.size.y
			)
			spawns.append(spawn_pos)

	return spawns

# 获取瓦片类型名称
static func get_tile_name(tile_type: TileType) -> String:
	match tile_type:
		TileType.FLOOR: return "floor"
		TileType.WALL: return "wall"
		TileType.EXIT: return "exit"
		TileType.TRAP: return "trap"
		_: return "unknown"
