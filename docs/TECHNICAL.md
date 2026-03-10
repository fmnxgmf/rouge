# 技术文档

## 技术栈

### 核心技术
- **游戏引擎**: Godot 4.6
- **编程语言**: GDScript
- **渲染模式**: 2D Forward+
- **版本控制**: Git

### 开发工具
- Godot Editor 4.6+
- 代码编辑器: VS Code / Godot 内置编辑器
- AI 辅助开发: godot_mcp 插件

## 系统架构

### 架构模式
采用 **事件驱动架构** + **模块化设计**

```
┌─────────────────────────────────────────┐
│         自动加载单例层                    │
│  GameManager | EventBus | SaveManager   │
└─────────────────────────────────────────┘
                  ↓ 事件通信
┌─────────────────────────────────────────┐
│            游戏系统层                     │
│  TurnSystem | CombatSystem | LevelGen   │
└─────────────────────────────────────────┘
                  ↓ 控制
┌─────────────────────────────────────────┐
│            实体层                        │
│    Player | Enemy | Item | Room         │
└─────────────────────────────────────────┘
                  ↓ 渲染
┌─────────────────────────────────────────┐
│            场景层                        │
│      Scenes | UI | TileMap              │
└─────────────────────────────────────────┘
```

### 核心设计模式

#### 1. 单例模式 (Autoload)
用于全局访问的管理器:
- `GameManager`: 游戏状态管理
- `EventBus`: 事件总线
- `SaveManager`: 存档管理
- `TurnSystem`: 回合系统

#### 2. 观察者模式 (Signal)
通过信号实现系统解耦:
```gdscript
# 发送事件
EventBus.player_moved.emit(new_position)

# 监听事件
EventBus.player_moved.connect(_on_player_moved)
```

#### 3. 对象池模式
用于敌人和物品的高效管理:
```gdscript
var enemy_pool: Array[Enemy] = []

func get_enemy() -> Enemy:
    if enemy_pool.is_empty():
        return ENEMY_SCENE.instantiate()
    return enemy_pool.pop_back()
```

#### 4. 状态模式
用于敌人 AI 和游戏状态:
```gdscript
enum AIState { IDLE, PATROL, CHASE, ATTACK }
var current_state: AIState = AIState.IDLE
```

## 核心系统实现

### 1. 回合制系统

**文件位置**: `scripts/systems/turn_system.gd`

**核心数据结构**:
```gdscript
var turn_queue: Array[Entity] = []
var current_entity: Entity = null
var turn_number: int = 0
```

**工作流程**:
1. 所有实体注册到回合队列
2. 按速度值排序队列
3. 依次激活每个实体
4. 实体完成行动后触发 `turn_ended`
5. 切换到下一个实体

**关键信号**:
- `turn_started(entity: Entity)`
- `turn_ended(entity: Entity)`
- `round_completed(round_number: int)`

### 2. 战斗系统

**文件位置**: `scripts/systems/combat_system.gd`

**伤害计算公式**:
```gdscript
func calculate_damage(attacker: Entity, defender: Entity) -> int:
    var base_damage = attacker.attack - defender.defense
    var critical = randf() < attacker.crit_chance
    var damage = max(1, base_damage)

    if critical:
        damage *= 2

    return damage
```

**状态效果系统**:
```gdscript
class_name StatusEffect
extends Resource

@export var effect_type: EffectType
@export var duration: int
@export var value: int

enum EffectType { POISON, STUN, BURN, FREEZE }
```

### 3. 地牢生成系统

**文件位置**: `scripts/systems/level_generator.gd`

**生成算法**: BSP (Binary Space Partitioning)

**生成步骤**:
1. 创建初始空间
2. 递归分割空间为子区域
3. 在每个叶子区域生成房间
4. 连接相邻房间生成走廊
5. 放置玩家、敌人、物品

**关键参数**:
```gdscript
@export var min_room_size: Vector2i = Vector2i(5, 5)
@export var max_room_size: Vector2i = Vector2i(12, 12)
@export var max_depth: int = 4
@export var enemy_count_range: Vector2i = Vector2i(3, 8)
```

### 4. 物品系统

**数据结构**: 基于 Resource

**物品基类**:
```gdscript
class_name ItemData
extends Resource

@export var item_id: String
@export var item_name: String
@export var description: String
@export var icon: Texture2D
@export var item_type: ItemType
@export var rarity: Rarity

enum ItemType { CONSUMABLE, WEAPON, ARMOR, ACCESSORY }
enum Rarity { COMMON, UNCOMMON, RARE, EPIC, LEGENDARY }
```

**背包系统**:
```gdscript
class_name Inventory
extends Node

const MAX_SLOTS = 20
var items: Array[ItemData] = []

func add_item(item: ItemData) -> bool:
    if items.size() >= MAX_SLOTS:
        return false
    items.append(item)
    EventBus.inventory_changed.emit()
    return true
```

## 数据管理

### 实体数据

**基础实体类**:
```gdscript
class_name EntityBase
extends CharacterBody2D

@export var entity_name: String
@export var max_health: int = 100
@export var attack: int = 10
@export var defense: int = 5
@export var speed: int = 10

var current_health: int
var status_effects: Array[StatusEffect] = []
```

### 存档系统

**存档格式**: JSON

**存档内容**:
```gdscript
{
    "player": {
        "health": 80,
        "position": [10, 15],
        "inventory": [...],
        "equipment": {...}
    },
    "level": {
        "floor": 3,
        "seed": 12345
    },
    "statistics": {
        "kills": 25,
        "items_collected": 15,
        "time_played": 3600
    }
}
```

**保存/加载**:
```gdscript
func save_game() -> void:
    var save_data = {
        "player": _serialize_player(),
        "level": _serialize_level(),
        "statistics": _serialize_stats()
    }

    var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    file.store_string(JSON.stringify(save_data))
    file.close()
```

## 性能优化

### 1. 对象池
- 敌人实例复用
- 粒子效果复用
- UI 元素复用

### 2. 视锥剔除
```gdscript
func _process(delta):
    for enemy in enemies:
        if not is_in_viewport(enemy):
            enemy.process_mode = Node.PROCESS_MODE_DISABLED
```

### 3. 批量处理
- 地图使用 TileMap 批量渲染
- 粒子使用 GPUParticles2D

### 4. 延迟加载
```gdscript
@onready var heavy_resource = preload("res://...")
```

## 输入系统

### 输入映射
定义在 `project.godot`:
- `move_up`: W / ↑
- `move_down`: S / ↓
- `move_left`: A / ←
- `move_right`: D / →
- `shoot`: J
- `ui_confirm`: Space / Enter

### 输入处理
```gdscript
func _input(event: InputEvent) -> void:
    if event.is_action_pressed("move_up"):
        try_move(Vector2i.UP)
    elif event.is_action_pressed("move_down"):
        try_move(Vector2i.DOWN)
```

## 碰撞系统

### 物理层定义
1. Player (玩家)
2. Enemy (敌人)
3. Wall (墙壁)
4. Item (物品)

### 碰撞检测
```gdscript
func try_move(direction: Vector2i) -> bool:
    var target_pos = grid_position + direction

    # 检查墙壁
    if is_wall(target_pos):
        return false

    # 检查敌人
    var enemy = get_enemy_at(target_pos)
    if enemy:
        attack_enemy(enemy)
        return false

    # 移动
    grid_position = target_pos
    return true
```

## AI 系统

### 敌人 AI 状态机

**状态定义**:
```gdscript
enum AIState {
    IDLE,      # 待机
    PATROL,    # 巡逻
    CHASE,     # 追击
    ATTACK,    # 攻击
    FLEE       # 逃跑
}
```

**状态转换逻辑**:
```gdscript
func update_ai_state() -> void:
    var distance = position.distance_to(player.position)

    match current_state:
        AIState.IDLE:
            if distance < detection_range:
                current_state = AIState.CHASE

        AIState.CHASE:
            if distance <= attack_range:
                current_state = AIState.ATTACK
            elif distance > detection_range:
                current_state = AIState.IDLE

        AIState.ATTACK:
            if distance > attack_range:
                current_state = AIState.CHASE
```

### 寻路算法
使用 A* 算法:
```gdscript
func find_path(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
    var astar = AStar2D.new()
    # 添加可行走点
    # 计算路径
    return astar.get_point_path(from_id, to_id)
```

## UI 系统

### UI 架构
```
UI (CanvasLayer)
├── HUD
│   ├── HealthBar
│   ├── FloorLabel
│   └── TurnIndicator
├── InventoryPanel
│   ├── ItemGrid
│   └── EquipmentSlots
└── PauseMenu
    ├── ResumeButton
    ├── SettingsButton
    └── QuitButton
```

### UI 更新机制
```gdscript
func _ready():
    EventBus.player_health_changed.connect(_update_health_bar)
    EventBus.floor_changed.connect(_update_floor_label)

func _update_health_bar(current: int, maximum: int):
    health_bar.value = float(current) / maximum * 100
```

## 调试工具

### 调试绘制
```gdscript
func _draw():
    if OS.is_debug_build():
        # 绘制碰撞区域
        draw_rect(collision_rect, Color.RED, false)
        # 绘制视野范围
        draw_circle(Vector2.ZERO, detection_range, Color.YELLOW, false)
```

### 调试命令
```gdscript
func _input(event):
    if OS.is_debug_build() and event is InputEventKey:
        if event.keycode == KEY_F1:
            god_mode = !god_mode
        elif event.keycode == KEY_F2:
            spawn_enemy()
```

## 测试策略

### 单元测试
- 伤害计算测试
- 地牢生成测试
- 背包系统测试

### 集成测试
- 回合制流程测试
- 战斗系统测试
- 存档加载测试

### 性能测试
- 大量敌人性能测试
- 地图生成时间测试
- 内存占用测试

## 部署流程

### 导出设置
1. 配置导出预设
2. 设置图标和启动画面
3. 配置权限和签名
4. 优化资源压缩

### 平台特定配置
- **Windows**: .exe + .pck
- **macOS**: .app 包
- **Linux**: .x86_64 + .pck

## 技术债务

### 当前已知问题
1. 地牢生成偶尔产生不可达房间
2. 大量敌人时 AI 计算耗时
3. 存档系统缺少版本兼容性检查

### 待优化项
1. 实现更高效的寻路算法
2. 添加资源预加载系统
3. 优化 UI 渲染性能

## 扩展性设计

### 添加新敌人
1. 创建敌人场景继承 `EntityBase`
2. 配置属性和 AI 参数
3. 在 `enemy_data` 资源中注册
4. 地牢生成器自动使用

### 添加新物品
1. 创建 `ItemData` 资源
2. 实现 `use()` 方法
3. 添加图标资源
4. 配置掉落权重

### Mod 支持
预留 Mod 接口:
- 自定义物品数据
- 自定义敌人配置
- 自定义关卡生成规则
