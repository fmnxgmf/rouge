extends Node
# 回合制系统 - 管理玩家和敌人的行动顺序

var action_queue: Array = []
var current_entity: Node = null

func _ready() -> void:
	EventBus.turn_ended.connect(_on_turn_ended)

func add_entity(entity: Node) -> void:
	if entity not in action_queue:
		action_queue.append(entity)

func remove_entity(entity: Node) -> void:
	action_queue.erase(entity)

func start_turn() -> void:
	if action_queue.is_empty():
		return

	current_entity = action_queue[0]
	EventBus.turn_started.emit(current_entity)

func end_turn() -> void:
	EventBus.turn_ended.emit(current_entity)

func _on_turn_ended(_entity: Node) -> void:
	# 移动到队列末尾
	if not action_queue.is_empty():
		action_queue.append(action_queue.pop_front())
	start_turn()
