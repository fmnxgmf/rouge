# 开发指南

## GDScript 编码规范

### 命名约定

- **变量和函数**：使用 `snake_case`
  ```gdscript
  var player_health: int = 100
  func calculate_damage() -> int:
  ```

- **类名**：使用 `PascalCase`
  ```gdscript
  class_name EntityBase
  class_name ItemData
  ```

- **常量**：使用 `UPPER_SNAKE_CASE`
  ```gdscript
  const MAX_HEALTH = 100
  const MOVE_SPEED = 200.0
  ```

- **信号**：使用 `snake_case`
  ```gdscript
  signal player_died
  signal health_changed
  ```

### 类型注解

始终使用类型注解提高代码可读性：

```gdscript
var health: int = 100
var speed: float = 5.0
var items: Array[Item] = []

func move(direction: Vector2) -> void:
    position += direction * speed
```

### 代码组织

脚本内容按以下顺序组织：

1. `class_name` 声明
2. `extends` 声明
3. 文档注释
4. 信号定义
5. 枚举
6. 常量
7. @export 变量
8. 公共变量
9. 私有变量（以 `_` 开头）
10. @onready 变量
11. 内置回调函数（`_ready`, `_process` 等）
12. 公共方法
13. 私有方法

## 场景创建流程

1. **规划场景结构**：确定需要哪些节点
2. **创建根节点**：选择合适的节点类型
3. **添加子节点**：构建节点层级
4. **附加脚本**：为需要逻辑的节点添加脚本
5. **配置属性**：设置节点的导出变量
6. **保存场景**：使用描述性文件名

## 脚本编写最佳实践

### 使用信号解耦

❌ 不好的做法：
```gdscript
func take_damage(amount: int):
    health -= amount
    get_node("/root/UI/HealthBar").update(health)
```

✅ 好的做法：
```gdscript
func take_damage(amount: int):
    health -= amount
    EventBus.player_health_changed.emit(health, max_health)
```

### 使用 @export 暴露参数

```gdscript
@export var max_health: int = 100
@export var move_speed: float = 200.0
@export_range(0, 1) var dodge_chance: float = 0.1
```

### 使用 @onready 延迟初始化

```gdscript
@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D
```

## 资源管理规范

### 创建自定义 Resource

```gdscript
class_name ItemData
extends Resource

@export var item_name: String
@export var description: String
@export var icon: Texture2D
@export var value: int
```

### 预加载资源

```gdscript
const PLAYER_SCENE = preload("res://scenes/player/player.tscn")
const ITEM_DATA = preload("res://resources/items/health_potion.tres")
```

## 调试技巧

### 使用 print_debug

```gdscript
print_debug("Player position:", position)
```

### 使用断言

```gdscript
assert(health > 0, "Health should be positive")
```

### 使用调试绘制

```gdscript
func _draw():
    if OS.is_debug_build():
        draw_circle(Vector2.ZERO, 10, Color.RED)
```

## 常见问题解决

### 节点未找到

确保使用 `@onready` 或在 `_ready()` 中获取节点：

```gdscript
@onready var sprite = $Sprite2D

func _ready():
    if sprite == null:
        push_error("Sprite not found!")
```

### 信号连接失败

检查信号名称和参数是否匹配：

```gdscript
EventBus.player_died.connect(_on_player_died)

func _on_player_died():
    print("Player died!")
```

### 场景实例化问题

使用 `instantiate()` 而非 `instance()`（Godot 4）：

```gdscript
var enemy = ENEMY_SCENE.instantiate()
add_child(enemy)
```

## Git 工作流

1. 提交前确保代码无错误
2. 使用描述性的提交信息
3. 不要提交 `.godot/` 目录
4. 定期推送到远程仓库
