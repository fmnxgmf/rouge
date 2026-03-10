# 系统详解

## 回合制系统

### 实现原理

回合制系统使用行动队列管理所有实体的行动顺序。

### 工作流程

1. 游戏开始时，所有实体加入行动队列
2. 系统从队列头部取出实体，发送 `turn_started` 信号
3. 实体执行行动（移动、攻击等）
4. 行动完成后发送 `turn_ended` 信号
5. 实体移动到队列尾部，循环继续

### 代码示例

```gdscript
# 添加实体到回合系统
TurnSystem.add_entity(player)
TurnSystem.add_entity(enemy)

# 监听回合开始
EventBus.turn_started.connect(_on_turn_started)

func _on_turn_started(entity: Node):
    if entity == self:
        # 轮到我行动
        perform_action()
```

## 程序化生成算法

### 房间放置算法

1. **随机生成房间**：在地图范围内随机生成矩形房间
2. **碰撞检测**：检查新房间是否与已有房间重叠
3. **放置房间**：如果不重叠，将房间添加到地图
4. **生成走廊**：连接相邻房间

### 地图表示

- `0` = 地板（可通行）
- `1` = 墙壁（不可通行）

### 扩展方向

- 实现 BSP（二叉空间分割）算法
- 添加房间模板系统
- 实现 Cellular Automata 生成洞穴

## 战斗系统

### 伤害计算公式

```
最终伤害 = 基础伤害 × (1 + 攻击力 / 100) × (1 - 防御力 / 200)
```

### 战斗流程

1. 攻击者选择目标
2. 计算命中率
3. 如果命中，计算伤害
4. 应用伤害到目标
5. 检查目标是否死亡
6. 触发相关事件

### 状态效果

支持的状态效果：
- **中毒**：每回合损失生命值
- **眩晕**：跳过回合
- **加速**：额外行动机会
- **护盾**：吸收伤害

## 物品系统

### 物品数据结构

使用 Resource 定义物品：

```gdscript
class_name ItemData
extends Resource

@export var id: String
@export var name: String
@export var description: String
@export var icon: Texture2D
@export var item_type: ItemType
@export var effect_value: int

enum ItemType {
    CONSUMABLE,
    WEAPON,
    ARMOR,
    QUEST
}
```

### 背包管理

- 使用 Array 存储物品
- 支持堆叠相同物品
- 限制背包容量

### 装备系统

装备槽位：
- 武器槽
- 防具槽
- 饰品槽

## 永久死亡机制

### 实现方式

1. 玩家死亡时触发 `player_died` 信号
2. SaveManager 删除当前存档
3. 返回主菜单
4. 玩家需要重新开始游戏

### 元进度系统（可选）

保留跨局游戏的进度：
- 解锁的角色
- 收集的图鉴
- 累计统计数据

## 存档系统

### 存档内容

```gdscript
var save_data = {
    "player": {
        "position": player.position,
        "health": player.health,
        "inventory": player.inventory
    },
    "level": {
        "seed": level_seed,
        "floor": current_floor
    },
    "enemies": []
}
```

### 存档时机

- 进入新楼层时自动保存
- 玩家手动保存（如果允许）
- 退出游戏时保存

### 读档流程

1. 检查存档文件是否存在
2. 读取存档数据
3. 恢复玩家状态
4. 重建关卡
5. 恢复敌人状态
