# 地牢地图生成方案

## 当前状态

项目已有基础地图生成（`level_generator.gd`）：
- 随机房间生成
- 走廊连接
- 返回 tiles 数组和 rooms 数组

## 改进方案

### 1. 扩展地图数据

```gdscript
# 返回更丰富的地图数据
return {
    "tiles": tiles,           # 0=地板, 1=墙壁
    "rooms": rooms,           # 房间列表
    "player_spawn": Vector2i, # 玩家出生点
    "exit_pos": Vector2i,     # 出口位置
    "enemy_spawns": [],       # 敌人刷新点
    "item_spawns": [],        # 物品刷新点
}
```

### 2. 地图生成流程

```
┌─────────────────────────────────────────────────────┐
│                   地图生成流程                        │
├─────────────────────────────────────────────────────┤
│ 1. 初始化地图 (全墙壁)                                │
│ 2. 生成房间 (随机位置和大小)                          │
│ 3. 连接走廊 (L型通道)                                │
│ 4. 放置出口 (最后一个房间)                           │
│ 5. 确定玩家出生点 (第一个房间)                        │
│ 6. 标记敌人/物品生成点                               │
│ 7. 添加装饰物 (箱子、火炬等)                         │
└─────────────────────────────────────────────────────┘
```

### 3. 推荐算法

#### 房间生成算法

| 算法 | 优点 | 缺点 |
|------|------|------|
| **随机放置** | 简单 | 房间可能重叠 |
| **BSP分割** | 均匀分布 | 较复杂 |
| **细胞自动机** | 自然形状 | 控制较难 |

**推荐：随机放置 + 碰撞检测**（当前实现）

#### 走廊连接算法

- **L型走廊**：先水平后垂直（或反之）
- **A*路径**：绕过障碍（复杂地形）
- **直线打通**：简单但可能穿墙

### 4. TileMap 实现

替换 `ColorRect` 为 `TileMap`：

```gdscript
# 在 game.gd 中
@onready var tile_map: TileMap = $Level/TileMap

func create_tile_visuals() -> void:
    # 设置瓦片集
    var tile_set = TileSet.new()
    # 添加地板瓦片 (id=0)
    # 添加墙壁瓦片 (id=1)
    tile_map.tile_set = tile_set

    for x in range(MAP_WIDTH):
        for y in range(MAP_HEIGHT):
            var tile_type = level_data.tiles[x][y]
            tile_map.set_cell(0, Vector2i(x, y), tile_type, Vector2i(0, 0))
```

### 5. 瓦片定义

| ID | 类型 | 用途 |
|----|------|------|
| 0 | 地板 | 可行走区域 |
| 1 | 墙壁 | 障碍物 |
| 2 | 出口 | 进入下一关 |
| 3 | 陷阱 | 伤害区域 |
| 4 | 水/障碍 | 减速或阻挡 |

### 6. 敌人分布策略

```gdscript
# 根据房间距离分配敌人
func distribute_enemies(rooms: Array, player_room_index: int) -> Array:
    var enemy_spawns = []

    for i in range(1, rooms.size()):
        var room = rooms[i]
        var distance_from_start = i  # 房间越远

        # 远处房间放更多/更强的敌人
        var enemy_count = distance_from_start / 3 + 1
        enemy_count = min(enemy_count, 3)

        for j in range(enemy_count):
            var spawn_pos = Vector2i(
                room.position.x + randi() % room.size.x,
                room.position.y + randi() % room.size.y
            )
            enemy_spawns.append(spawn_pos)

    return enemy_spawns
```

### 7. 地图种子

```gdscript
var map_seed: int = 0

func generate_with_seed(seed: int) -> void:
    map_seed = seed
    seed = seed  # Godot 4.x: randomize() 会使用时间种子
    # 生成地图
```

---

## 实施步骤

### 步骤 1: 增强 LevelGenerator

修改 `scripts/systems/level_generator.gd`：

1. 添加出口位置
2. 添加玩家出生点
3. 添加敌人/物品生成点

### 步骤 2: 创建 TileMap 场景

1. 创建 TileSet 资源（使用已有素材）
2. 替换 `ColorRect` 为 `TileMap`

### 步骤 3: 添加楼梯/出口

在最后一个房间中心放置出口瓦片

### 步骤 4: 添加装饰物

- 随机在房间内放置箱子
- 在走廊放置火炬

---

## 完整代码示例

### 增强版 LevelGenerator

```gdscript
extends RefCounted
class_name LevelGenerator

const ROOM_MIN_SIZE = 4
const ROOM_MAX_SIZE = 10
const MAX_ROOMS = 20

# 瓦片类型
enum TileType {
    FLOOR = 0,
    WALL = 1,
    EXIT = 2,
    TRAP = 3,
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

    if rooms.is_empty():
        return generate_level(width, height)  # 重试

    # 确定特殊位置
    var player_spawn = _get_room_center(rooms[0])
    var exit_pos = _get_room_center(rooms[-1])
    tiles[exit_pos.x][exit_pos.y] = TileType.EXIT

    # 敌人生成点（除第一个房间外的其他房间）
    var enemy_spawns = _distribute_enemies(rooms)

    return {
        "tiles": tiles,
        "rooms": rooms,
        "player_spawn": player_spawn,
        "exit_pos": exit_pos,
        "enemy_spawns": enemy_spawns,
    }

func _init_tiles(width: int, height: int) -> Array:
    var tiles: Array = []
    for x in range(width):
        tiles.append([])
        for y in range(height):
            tiles[x].append(TileType.WALL)
    return tiles

func _get_room_center(room: Rect2i) -> Vector2i:
    return Vector2i(
        room.position.x + room.size.x / 2,
        room.position.y + room.size.y / 2
    )

func _distribute_enemies(rooms: Array) -> Array:
    var spawns = []
    for i in range(1, rooms.size()):
        var room = rooms[i]
        var spawn_count = randi() % 3 + 1
        for j in range(spawn_count):
            spawns.append(_get_room_center(room))
    return spawns
```

### 使用 TileMap

```gdscript
# game.gd
@onready var tile_map: TileMap = $Level/TileMap

func create_tile_visuals() -> void:
    for x in range(MAP_WIDTH):
        for y in range(MAP_HEIGHT):
            var tile_type = level_data.tiles[x][y]
            tile_map.set_cell(0, Vector2i(x, y), tile_type, Vector2i(0, 0))
```

---

## 下一步

1. 增强 `level_generator.gd` 返回更多数据
2. 使用素材创建 TileSet
3. 替换 ColorRect 为 TileMap
4. 添加出口逻辑

需要我帮你实现具体的代码吗？
