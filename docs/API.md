# API 文档

## 核心类

### EntityBase

实体基类，所有角色（玩家、敌人）的父类。

```gdscript
class_name EntityBase
extends CharacterBody2D
```

#### 属性

- `max_health: int` - 最大生命值
- `current_health: int` - 当前生命值
- `move_speed: float` - 移动速度

#### 方法

- `take_damage(amount: int) -> void` - 受到伤害
- `heal(amount: int) -> void` - 恢复生命
- `die() -> void` - 死亡处理

---

## 自动加载单例

### GameManager

游戏状态管理器。

#### 枚举

```gdscript
enum GameState {
    MENU,      # 菜单状态
    PLAYING,   # 游戏中
    PAUSED,    # 暂停
    GAME_OVER  # 游戏结束
}
```

#### 属性

- `current_state: GameState` - 当前游戏状态

#### 方法

- `start_game() -> void` - 开始游戏
- `pause_game() -> void` - 暂停游戏
- `resume_game() -> void` - 恢复游戏
- `game_over() -> void` - 游戏结束
- `reset_game() -> void` - 重置游戏

---

### EventBus

全局事件总线。

#### 信号列表

**游戏事件**
- `game_started()` - 游戏开始
- `game_over()` - 游戏结束
- `level_changed(level: int)` - 关卡改变

**玩家事件**
- `player_moved(position: Vector2)` - 玩家移动
- `player_health_changed(health: int, max_health: int)` - 生命值改变
- `player_died()` - 玩家死亡

**战斗事件**
- `enemy_damaged(enemy: Node, damage: int)` - 敌人受伤
- `enemy_died(enemy: Node)` - 敌人死亡

**物品事件**
- `item_collected(item: Node)` - 物品收集
- `inventory_changed()` - 背包改变

**回合事件**
- `turn_started(entity: Node)` - 回合开始
- `turn_ended(entity: Node)` - 回合结束

---

### SaveManager

存档管理器。

#### 常量

- `SAVE_PATH: String` - 存档文件路径 (`"user://savegame.save"`)

#### 方法

- `save_game(data: Dictionary) -> void` - 保存游戏
- `load_game() -> Dictionary` - 加载游戏
- `delete_save() -> void` - 删除存档

---

## 系统类

### TurnSystem

回合制系统。

#### 属性

- `action_queue: Array` - 行动队列
- `current_entity: Node` - 当前行动实体

#### 方法

- `add_entity(entity: Node) -> void` - 添加实体到队列
- `remove_entity(entity: Node) -> void` - 从队列移除实体
- `start_turn() -> void` - 开始新回合
- `end_turn() -> void` - 结束当前回合

---

### LevelGenerator

关卡生成器。

#### 常量

- `ROOM_MIN_SIZE: int` - 房间最小尺寸
- `ROOM_MAX_SIZE: int` - 房间最大尺寸
- `MAX_ROOMS: int` - 最大房间数量

#### 方法

- `generate_level(width: int, height: int) -> Dictionary` - 生成关卡

**返回值**：
```gdscript
{
    "tiles": Array,  # 二维数组，0=地板，1=墙壁
    "rooms": Array   # 房间列表 (Rect2i)
}
```

---

## 使用示例

### 监听事件

```gdscript
func _ready():
    EventBus.player_health_changed.connect(_on_health_changed)

func _on_health_changed(health: int, max_health: int):
    print("Health: %d/%d" % [health, max_health])
```

### 生成关卡

```gdscript
var level_data = LevelGenerator.generate_level(50, 50)
var tiles = level_data["tiles"]
var rooms = level_data["rooms"]
```

### 保存游戏

```gdscript
var save_data = {
    "player_pos": player.position,
    "health": player.health
}
SaveManager.save_game(save_data)
```

### 加载游戏

```gdscript
var data = SaveManager.load_game()
if data.has("player_pos"):
    player.position = data["player_pos"]
```
