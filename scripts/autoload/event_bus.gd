extends Node
# 事件总线 - 全局事件通信

# 游戏事件
signal game_started
signal game_over
signal level_changed(level: int)

# 玩家事件
signal player_moved(position: Vector2)
signal player_health_changed(health: int, max_health: int)
signal player_died

# 战斗事件
signal enemy_damaged(enemy: Node, damage: int)
signal enemy_died(enemy: Node)

# 物品事件
signal item_collected(item: Node)
signal inventory_changed

# 回合事件
signal turn_started(entity: Node)
signal turn_ended(entity: Node)

# 任务事件
signal task_created(task: Task)
signal task_updated(task: Task)
signal task_deleted(task_id: String)
signal task_completed(task_id: String)
signal task_uncompleted(task_id: String)
signal tasks_reloaded(stats: Dictionary)
