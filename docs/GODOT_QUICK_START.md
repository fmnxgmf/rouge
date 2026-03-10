# Godot 4.6 新手入门指南

> 基于官方文档整理，适合零基础新手快速上手 Godot 游戏引擎

---

## 目录

1. [核心概念](#1-核心概念)
2. [编辑器界面](#2-编辑器界面)
3. [节点与场景](#3-节点与场景)
4. [脚本编程 (GDScript)](#4-脚本编程-gdscript)
5. [信号系统](#5-信号系统)
6. [实例化](#6-实例化)
7. [常用节点一览](#7-常用节点一览)
8. [2D 游戏开发](#8-2d-游戏开发)
9. [UI 系统](#9-ui-系统)
10. [物理系统](#10-物理系统)
11. [资源管理](#11-资源管理)
12. [项目结构建议](#12-项目结构建议)

---

## 1. 核心概念

### 1.1 四大基本概念

| 概念 | 说明 |
|------|------|
| **节点 (Node)** | 游戏的基本构建块，每个节点有特定功能（显示图像、播放声音、碰撞检测等） |
| **场景 (Scene)** | 节点的树形组合，一个场景可以保存为 `.tscn` 文件并重复使用 |
| **实例 (Instance)** | 场景在游戏中的具体"化身"，可以创建多个实例 |
| **信号 (Signal)** | 节点之间的事件通信机制，类似观察者模式 |

### 1.2 节点树示例

```
Main (Node)
├── Player (CharacterBody2D)
│   ├── Sprite2D (显示图片)
│   ├── CollisionShape2D (碰撞体)
│   ├── Camera2D (摄像机)
│   └── AnimationPlayer (动画)
├── Ground (StaticBody2D)
│   ├── Sprite2D
│   └── CollisionShape2D
└── Enemy (Node2D)
```

---

## 2. 编辑器界面

### 2.1 主界面布局

```
┌─────────────────────────────────────────────────┐
│  顶部: 菜单栏 + 工具栏                           │
├────────┬────────────────────────────┬──────────┤
│        │                            │          │
│ Scene  │      视口 (Viewport)       │ Inspector│
│ Dock  │     (编辑场景内容)          │  Dock    │
│        │                            │          │
│ 场景   │                            │  属性    │
│ 树     │                            │  编辑    │
│        │                            │          │
├────────┴────────────────────────────┴──────────┤
│  底部: 输出 + 调试 + Audio                      │
└─────────────────────────────────────────────────┘
```

### 2.2 核心面板

- **Scene 面板**: 显示当前场景的节点树结构
- **Inspector 面板**: 查看和编辑选中节点的属性
- **视口**: 可视化编辑场景内容
- **文件系统**: 管理项目中的资源文件

---

## 3. 节点与场景

### 3.1 创建场景

1. 点击 `Scene` 面板的 `+` 按钮或 `Other Node`
2. 选择根节点类型（如 `Node2D`、`Control`、`Node3D`）
3. 添加子节点：选中父节点 → 点击 `+` → 选择节点类型
4. 保存场景：`Ctrl + S` → 选择保存位置

### 3.2 节点属性

所有节点都有：
- **名称 (Name)**: 节点在场景树中的标识
- **属性 (Properties)**: 可在 Inspector 中编辑
- **信号 (Signals)**: 节点发出的事件

---

## 4. 脚本编程 (GDScript)

### 4.1 创建脚本

选中节点 → 点击 Inspector 中的 `+` 或右键 `Attach Script`

### 4.2 脚本结构

```gdscript
extends Node  # 继承的节点类型

# 变量声明
var health: int = 100
var speed: float = 200.0
var is_moving: bool = false

# 常量
const MAX_SPEED = 500

# _ready(): 节点进入场景时调用一次
func _ready() -> void:
    print("节点已准备好")

# _process(delta): 每帧调用
func _process(delta: float) -> void:
    # delta: 上一帧到当前帧的时间（秒）
    pass

# _physics_process(delta): 物理帧调用（固定频率）
func _physics_process(delta: float) -> void:
    pass
```

### 4.3 常用语法

```gdscript
# 变量
var name: String = "Player"
var health: int = 100
var position: Vector2 = Vector2(100, 200)

# 数组
var items: Array = ["sword", "shield"]

# 字典
var player_data: Dictionary = {
    "name": "Hero",
    "level": 1,
    "hp": 100
}

# 条件
if health <= 0:
    die()
elif health < 50:
    show_warning()
else:
    hide_warning()

# 循环
for item in items:
    print(item)

# 匹配（switch）
match direction:
    Vector2.UP: print("向上")
    Vector2.DOWN: print("向下")
    _: print("其他方向")

# 函数
func take_damage(amount: int) -> void:
    health -= amount
    if health <= 0:
        die()

# 信号定义
signal health_changed(new_value: int)
signal player_died

# 发出信号
func die() -> void:
    player_died.emit()
```

### 4.4 获取节点

```gdscript
# 获取子节点（按名称）
var sprite = $Sprite2D
var sprite = get_node("Sprite2D")

# 获取父节点
var parent = get_parent()

# 获取子节点（按类型）
var children = get_children()

# 节点路径
var node = get_node("../Player/Weapon")
var node = get_node("%Player")  # 唯一名称
```

### 4.5 导出变量

```gdscript
@export var speed: float = 200.0
@export var health: int = 100
@export var sprite_path: Texture2D

# 分组显示
@export_group("移动设置")
@export var move_speed: float = 300.0
```

---

## 5. 信号系统

### 5.1 信号概念

信号是节点发出的"通知"，其他节点可以订阅（监听）这些信号。

### 5.2 连接信号（编辑器）

1. 选中发出信号的节点
2. 切换到 `Node` 面板（Scene 面板旁边）
3. 双击信号 → 选择接收节点 → 连接

### 5.3 连接信号（代码）

```gdscript
# 方式1: 在 _ready 中连接
func _ready() -> void:
    $Button.pressed.connect(_on_button_pressed)

func _on_button_pressed() -> void:
    print("按钮被点击")

# 方式2: 使用箭头语法（Godot 4.x）
$Button.pressed.connect(func():
    print("按钮被点击")
)

# 方式3: 连接带参数的信号
func _ready() -> void:
    $Area2D.body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
    print("物体进入:", body.name)
```

### 5.4 自定义信号

```gdscript
# 定义信号
signal health_changed(new_health: int)
signal damage_taken(amount: int, source: Node)

# 发出信号
func take_damage(amount: int) -> void:
    health -= amount
    health_changed.emit(health)
    damage_taken.emit(amount, self)

# 断开信号连接
$Button.pressed.disconnect(_on_button_pressed)
```

---

## 6. 实例化

### 6.1 场景实例化

```gdscript
# 预加载场景
var enemy_scene = preload("res://scenes/enemy.tscn")

# 实例化
func spawn_enemy() -> void:
    var enemy = enemy_scene.instantiate()
    enemy.position = Vector2(100, 200)
    add_child(enemy)

# 或使用 load()
var scene = load("res://scenes/enemy.tscn")
var instance = scene.instantiate()
```

### 6.2 实例管理

```gdscript
# 获取实例的节点
var root = instance.get_parent()

# 释放实例
instance.queue_free()  # 推荐，安全释放

# 唯一名称访问（设置节点名为 %Name）
var player = get_node("%Player")
```

---

## 7. 常用节点一览

### 7.1 2D 节点

| 节点 | 用途 |
|------|------|
| `Node2D` | 2D 节点基类 |
| `Sprite2D` | 显示图片 |
| `AnimatedSprite2D` | 播放动画序列 |
| `Label` | 显示文本 |
| `Button` | 按钮 |
| `TextureRect` | 图片容器 |
| `ColorRect` | 颜色矩形 |
| `Line2D` | 绘制线条 |
| `Polygon2D` | 绘制多边形 |

### 7.2 物理 2D 节点

| 节点 | 用途 |
|------|------|
| `StaticBody2D` | 静态刚体（墙壁、地面） |
| `CharacterBody2D` | 玩家/敌人等可控制角色 |
| `RigidBody2D` | 物理模拟对象 |
| `Area2D` | 区域检测（触发器） |
| `CollisionShape2D` | 碰撞形状 |

### 7.3 容器节点

| 节点 | 用途 |
|------|------|
| `Node` | 通用容器 |
| `Control` | UI 节点基类 |
| `CanvasLayer` | UI 图层 |
| `VBoxContainer` | 垂直布局 |
| `HBoxContainer` | 水平布局 |
| `GridContainer` | 网格布局 |
| `MarginContainer` | 外边距 |
| `PanelContainer` | 面板 |

### 7.4 其他常用节点

| 节点 | 用途 |
|------|------|
| `Camera2D` | 2D 摄像机 |
| `AnimationPlayer` | 动画播放器 |
| `Timer` | 定时器 |
| `Tween` | 动画过渡 |
| `AudioStreamPlayer` | 播放音频 |
| `HTTPRequest` | HTTP 请求 |

---

## 8. 2D 游戏开发

### 8.1 玩家控制

```gdscript
extends CharacterBody2D

const SPEED = 200.0

func _physics_process(delta: float) -> void:
    # 获取输入方向
    var direction = Input.get_axis("ui_left", "ui_right")

    if direction:
        velocity.x = direction * SPEED
    else:
        velocity.x = move_toward(velocity.x, 0, SPEED)

    move_and_slide()
```

### 8.2 碰撞检测

```gdscript
# CharacterBody2D
func _physics_process(delta: float) -> void:
    move_and_slide()

    # 检测碰撞
    for i in get_slide_collision_count():
        var collision = get_slide_collision(i)
        print("碰撞物体:", collision.get_collider().name)

# Area2D
func _ready() -> void:
    area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
    print("进入区域:", area.name)
```

### 8.3 动画控制

```gdscript
@onready var anim = $AnimationPlayer

func _ready() -> void:
    anim.play("idle")

func _process(delta: float) -> void:
    if Input.is_action_just_pressed("jump"):
        anim.play("jump")

# 或使用 AnimatedSprite2D
@onready var sprite = $AnimatedSprite2D
sprite.play("run")
sprite.playing = false  # 暂停
```

---

## 9. UI 系统

### 9.1 基础 UI 节点

```gdscript
# Label - 显示文本
$Label.text = "Hello World"

# Button - 按钮
$Button.pressed.connect(_on_pressed)

# LineEdit - 单行输入
var text = $LineEdit.text

# TextEdit - 多行输入
var text = $TextEdit.text
$TextEdit.text = "多行\n文本"

# CheckButton - 复选框
var checked = $CheckButton.button_pressed
$CheckButton.toggled.connect(func(t): print(t))

# Slider - 滑块
var value = $HSlider.value
```

### 9.2 布局容器

```
CanvasLayer
└── Control (整个UI的根节点)
    ├── MarginContainer (外边距)
    │   └── PanelContainer
    │       └── VBoxContainer
    │           ├── HBoxContainer (标题栏)
    │           │   ├── Label
    │           │   └── Button
    │           ├── ScrollContainer
    │           │   └── VBoxContainer (列表)
    │           └── HBoxContainer (按钮栏)
    │               ├── Button
    │               └── Button
```

### 9.3 样式设置

```gdscript
# 代码设置样式
var style = StyleBoxFlat.new()
style.bg_color = Color(0.2, 0.2, 0.2)
style.corner_radius_top_left = 8
$Panel.add_theme_stylebox_override("panel", style)
```

---

## 10. 物理系统

### 10.1 碰撞层与掩码

```gdscript
# 设置碰撞层（当前对象在哪一层）
collision_layer = 1  # 层1
collision_layer = 1 | 2  # 层1和层2

# 设置碰撞掩码（检测哪些层）
collision_mask = 1  # 只检测层1
collision_mask = 1 | 2  # 检测层1和层2
```

### 10.2 物理材质

```gdscript
# 创建物理材质
var physics_material = PhysicsMaterial.new()
physics_material.friction = 0.5
physics_material.bounce = 0.3

# 应用到刚体
$RigidBody2D.physics_material_override = physics_material
```

---

## 11. 资源管理

### 11.1 资源类型

- **Texture2D**: 图片
- **AudioStream**: 音频
- **PackedScene**: 场景
- **Script**: 脚本
- **JSON**: JSON 数据
- **Resource**: 自定义资源

### 11.2 加载资源

```gdscript
# 预加载（编译时）
var texture = preload("res://assets/sprite.png")

# 运行时加载
var texture = load("res://assets/sprite.png")

# 加载多个
var sprites = [
    preload("res://assets/1.png"),
    preload("res://assets/2.png")
]
```

### 11.3 导出自定义资源

```gdscript
# MyResource.gd
extends Resource
class_name MyResource

@export var name: String = ""
@export var value: int = 0
```

---

## 12. 项目结构建议

```
project/
├── project.godot          # 项目配置
├── icon.svg               # 项目图标
├── assets/                # 资源目录
│   ├── images/
│   ├── audio/
│   └── fonts/
├── scenes/               # 场景目录
│   ├── main/
│   │   ├── main_menu.tscn
│   │   └── game.tscn
│   ├── player/
│   │   └── player.tscn
│   ├── enemies/
│   └── ui/
├── scripts/               # 脚本目录
│   ├── autoload/          # 自动加载（全局脚本）
│   │   ├── game_manager.gd
│   │   ├── event_bus.gd
│   │   └── save_manager.gd
│   ├── entities/          # 游戏实体
│   ├── systems/           # 游戏系统
│   └── ui/                # UI 脚本
├── resources/             # 自定义资源
└── export/                # 导出版本
```

---

## 常用快捷键

| 快捷键 | 功能 |
|--------|------|
| `F5` | 运行游戏 |
| `F6` | 运行当前场景 |
| `Ctrl + S` | 保存场景 |
| `Ctrl + B` | 重新构建项目 |
| `Ctrl + D` | 复制选中节点 |
| `Ctrl + R` | 旋转选中节点（2D） |
| `Alt + F4` | 退出 Godot |

---

## 学习路径建议

1. **入门**: 节点和场景 → 创建第一个脚本
2. **进阶**: 信号系统 → 实例化 → 玩家控制
3. **完善**: UI 系统 → 物理碰撞 → 动画
4. **深入**: 着色器 → 优化 → 导出发布

---

## 官方文档

- 官方文档: https://docs.godotengine.org/
- 中文文档: https://godot-doc-cn.readthedocs.io/
- GDScript 教程: https://gdscript.com/

---

*本文档基于 Godot 4.6 官方文档整理*
