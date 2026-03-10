extends Node
# 任务管理器 - 处理任务的CRUD、排序、过滤、持久化

const SAVE_PATH = "user://tasks.save"

## 排序类型
enum SortType {
	PRIORITY,    # 按优先级
	CREATED_AT,  # 按创建时间
	CATEGORY,    # 按分类
	COMPLETED    # 按完成状态
}

## 筛选类型
enum FilterType {
	ALL,       # 全部
	ACTIVE,    # 进行中
	COMPLETED, # 已完成
	FEATURE,   # 功能
	BUG,       # Bug
	OPTIMIZE,  # 优化
	DOCUMENT,  # 文档
	OTHER      # 其他
}

var _tasks: Dictionary = {}  # task_id -> Task
var _current_sort: SortType = SortType.PRIORITY
var _current_filter: FilterType = FilterType.ALL

func _ready() -> void:
	load_tasks()

## 创建任务
func create_task(
	title: String,
	description: String = "",
	category: Task.Category = Task.Category.OTHER,
	priority: Task.Priority = Task.Priority.MEDIUM
) -> Task:
	var task = Task.new(title, description, category, priority)
	_tasks[task.id] = task
	_save_tasks()
	EventBus.task_created.emit(task)
	return task

## 更新任务
func update_task(task_id: String, updates: Dictionary) -> Task:
	var task = _tasks.get(task_id)
	if not task:
		return null

	if updates.has("title"):
		task.title = updates["title"]
	if updates.has("description"):
		task.description = updates["description"]
	if updates.has("category"):
		task.category = updates["category"]
	if updates.has("priority"):
		task.priority = updates["priority"]

	_save_tasks()
	EventBus.task_updated.emit(task)
	return task

## 删除任务
func delete_task(task_id: String) -> bool:
	if not _tasks.has(task_id):
		return false

	_tasks.erase(task_id)
	_save_tasks()
	EventBus.task_deleted.emit(task_id)
	return true

## 完成任务
func complete_task(task_id: String) -> bool:
	var task = _tasks.get(task_id)
	if not task:
		return false

	task.complete()
	_save_tasks()
	EventBus.task_completed.emit(task_id)
	return true

## 取消完成任务
func uncomplete_task(task_id: String) -> bool:
	var task = _tasks.get(task_id)
	if not task:
		return false

	task.uncomplete()
	_save_tasks()
	EventBus.task_uncompleted.emit(task_id)
	return true

## 根据ID获取任务
func get_task_by_id(task_id: String) -> Task:
	return _tasks.get(task_id)

## 获取所有任务（按当前排序和筛选）
func get_filtered_tasks() -> Array[Task]:
	var result: Array[Task] = []

	# 筛选
	for task in _tasks.values():
		if not _matches_filter(task):
			continue
		result.append(task)

	# 排序
	_sort_tasks(result)

	return result

## 获取任务统计
func get_task_stats() -> Dictionary:
	var total = _tasks.size()
	var completed = 0
	var by_category: Dictionary = {}
	var by_priority: Dictionary = {}

	for task in _tasks.values():
		if task.is_completed:
			completed += 1

		var cat_name = Task.get_category_name(task.category)
		by_category[cat_name] = by_category.get(cat_name, 0) + 1

		var pri_name = Task.get_priority_name(task.priority)
		by_priority[pri_name] = by_priority.get(pri_name, 0) + 1

	return {
		"total": total,
		"completed": completed,
		"active": total - completed,
		"by_category": by_category,
		"by_priority": by_priority
	}

## 设置排序类型
func set_sort_type(sort_type: SortType) -> void:
	_current_sort = sort_type

## 设置筛选类型
func set_filter_type(filter_type: FilterType) -> void:
	_current_filter = filter_type

## 获取所有任务数量
func get_task_count() -> int:
	return _tasks.size()

## 筛选是否匹配
func _matches_filter(task: Task) -> bool:
	match _current_filter:
		FilterType.ACTIVE:
			return not task.is_completed
		FilterType.COMPLETED:
			return task.is_completed
		FilterType.FEATURE:
			return task.category == Task.Category.FEATURE
		FilterType.BUG:
			return task.category == Task.Category.BUG
		FilterType.OPTIMIZE:
			return task.category == Task.Category.OPTIMIZE
		FilterType.DOCUMENT:
			return task.category == Task.Category.DOCUMENT
		FilterType.OTHER:
			return task.category == Task.Category.OTHER

	return true  # FilterType.ALL

## 排序任务
func _sort_tasks(tasks: Array[Task]) -> void:
	match _current_sort:
		SortType.PRIORITY:
			tasks.sort_custom(func(a, b):
				if a.is_completed != b.is_completed:
					return not a.is_completed  # 未完成在前
				return Task.get_priority_sort_value(a.priority) < Task.get_priority_sort_value(b.priority)
			)
		SortType.CREATED_AT:
			tasks.sort_custom(func(a, b):
				if a.is_completed != b.is_completed:
					return not a.is_completed
				return b.created_at < a.created_at  # 新的在前
			)
		SortType.CATEGORY:
			tasks.sort_custom(func(a, b):
				if a.is_completed != b.is_completed:
					return not a.is_completed
				if a.category != b.category:
					return a.category < b.category
				return Task.get_priority_sort_value(a.priority) < Task.get_priority_sort_value(b.priority)
			)
		SortType.COMPLETED:
			tasks.sort_custom(func(a, b):
				if a.is_completed != b.is_completed:
					return a.is_completed  # 完成的在前
				return Task.get_priority_sort_value(a.priority) < Task.get_priority_sort_value(b.priority)
			)

## 保存任务到文件
func _save_tasks() -> void:
	var data: Array = []
	for task in _tasks.values():
		data.append(task.to_dict())

	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		var json = JSON.stringify(data)
		file.store_string(json)
		file.close()

## 从文件加载任务
func load_tasks() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return

	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var json = file.get_string()
		file.close()

		var json_array = JSON.parse_string(json)
		if json_array and typeof(json_array) == TYPE_ARRAY:
			_tasks.clear()
			for task_data in json_array:
				var task = Task.from_dict(task_data)
				_tasks[task.id] = task

			var stats = get_task_stats()
			EventBus.tasks_reloaded.emit(stats)
