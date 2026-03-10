extends Resource
class_name Task
# 任务数据类

## 任务分类
enum Category {
	FEATURE,  # 功能
	BUG,      # Bug修复
	OPTIMIZE, # 优化
	DOCUMENT, # 文档
	OTHER     # 其他
}

## 任务优先级
enum Priority {
	LOW = 0,     # 低
	MEDIUM = 1, # 中
	HIGH = 2,   # 高
	URGENT = 3  # 紧急
}

## 任务ID
var id: String = ""
## 任务标题
var title: String = ""
## 任务描述
var description: String = ""
## 任务分类
var category: Category = Category.OTHER
## 任务优先级
var priority: Priority = Priority.MEDIUM
## 是否完成
var is_completed: bool = false
## 创建时间
var created_at: int = 0
## 完成时间
var completed_at: int = 0

func _init(
	p_title: String = "",
	p_description: String = "",
	p_category: Category = Category.OTHER,
	p_priority: Priority = Priority.MEDIUM
) -> void:
	id = str(Time.get_unix_time_from_system()) + "_" + str(randi() % 10000)
	title = p_title
	description = p_description
	category = p_category
	priority = p_priority
	created_at = Time.get_unix_time_from_system()
	is_completed = false
	completed_at = 0

## 转换为字典用于序列化
func to_dict() -> Dictionary:
	return {
		"id": id,
		"title": title,
		"description": description,
		"category": category,
		"priority": priority,
		"is_completed": is_completed,
		"created_at": created_at,
		"completed_at": completed_at
	}

## 从字典创建任务
static func from_dict(data: Dictionary) -> Task:
	var task = Task.new()
	task.id = data.get("id", "")
	task.title = data.get("title", "")
	task.description = data.get("description", "")
	task.category = data.get("category", Category.OTHER)
	task.priority = data.get("priority", Priority.MEDIUM)
	task.is_completed = data.get("is_completed", false)
	task.created_at = data.get("created_at", 0)
	task.completed_at = data.get("completed_at", 0)
	return task

## 标记为完成
func complete() -> void:
	is_completed = true
	completed_at = Time.get_unix_time_from_system()

## 标记为未完成
func uncomplete() -> void:
	is_completed = false
	completed_at = 0

## 获取分类名称
static func get_category_name(cat: Category) -> String:
	match cat:
		Category.FEATURE: return "功能"
		Category.BUG: return "Bug"
		Category.OPTIMIZE: return "优化"
		Category.DOCUMENT: return "文档"
		_: return "其他"

## 获取优先级名称
static func get_priority_name(pri: Priority) -> String:
	match pri:
		Priority.LOW: return "低"
		Priority.MEDIUM: return "中"
		Priority.HIGH: return "高"
		Priority.URGENT: return "紧急"
		_: return "中"

## 获取优先级排序值（高优先级在前）
static func get_priority_sort_value(pri: Priority) -> int:
	return 3 - pri  # URGENT=0, HIGH=1, MEDIUM=2, LOW=3
