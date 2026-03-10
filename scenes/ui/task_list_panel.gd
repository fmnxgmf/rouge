extends Control
# 任务列表面板

const TASK_ITEM_SCENE = preload("res://scenes/ui/task_item.tscn")

@onready var title_label: Label = $MarginContainer/VBoxContainer/TitleBar/TitleLabel
@onready var stats_label: Label = $MarginContainer/VBoxContainer/TitleBar/StatsLabel
@onready var filter_option: OptionButton = $MarginContainer/VBoxContainer/FilterBar/FilterOption
@onready var sort_option: OptionButton = $MarginContainer/VBoxContainer/FilterBar/SortOption
@onready var scroll_container: ScrollContainer = $MarginContainer/VBoxContainer/ScrollContainer
@onready var task_list: VBoxContainer = $MarginContainer/VBoxContainer/ScrollContainer/TaskList
@onready var add_button: Button = $MarginContainer/VBoxContainer/BottomBar/AddButton
@onready var close_button: Button = $MarginContainer/VBoxContainer/TitleBar/CloseButton
@onready var task_edit_dialog: Control = $TaskEditDialog

var _task_item_instances: Dictionary = {}

func _ready() -> void:
	_setup_filter_options()
	_setup_sort_options()

	# 连接信号
	add_button.pressed.connect(_on_add_button_pressed)
	close_button.pressed.connect(_on_close_button_pressed)
	filter_option.item_selected.connect(_on_filter_changed)
	sort_option.item_selected.connect(_on_sort_changed)

	task_edit_dialog.task_saved.connect(_on_task_saved)
	task_edit_dialog.dialog_closed.connect(_on_dialog_closed)

	# 连接任务管理器事件
	EventBus.task_created.connect(_on_task_created)
	EventBus.task_updated.connect(_on_task_updated)
	EventBus.task_deleted.connect(_on_task_deleted)
	EventBus.task_completed.connect(_on_task_completed)
	EventBus.task_uncompleted.connect(_on_task_uncompleted)

	_refresh_task_list()

func _setup_filter_options() -> void:
	filter_option.clear()
	filter_option.add_item("全部", TaskManager.FilterType.ALL)
	filter_option.add_item("进行中", TaskManager.FilterType.ACTIVE)
	filter_option.add_item("已完成", TaskManager.FilterType.COMPLETED)
	filter_option.add_item("功能", TaskManager.FilterType.FEATURE)
	filter_option.add_item("Bug", TaskManager.FilterType.BUG)
	filter_option.add_item("优化", TaskManager.FilterType.OPTIMIZE)
	filter_option.add_item("文档", TaskManager.FilterType.DOCUMENT)
	filter_option.add_item("其他", TaskManager.FilterType.OTHER)

func _setup_sort_options() -> void:
	sort_option.clear()
	sort_option.add_item("按优先级", TaskManager.SortType.PRIORITY)
	sort_option.add_item("按创建时间", TaskManager.SortType.CREATED_AT)
	sort_option.add_item("按分类", TaskManager.SortType.CATEGORY)
	sort_option.add_item("按完成状态", TaskManager.SortType.COMPLETED)

func _refresh_task_list() -> void:
	# 清除旧项目
	for child in task_list.get_children():
		child.queue_free()
	_task_item_instances.clear()

	# 获取任务
	var tasks = TaskManager.get_filtered_tasks()

	for task in tasks:
		_add_task_item(task)

	_update_stats()

func _add_task_item(task: Task) -> void:
	var item = TASK_ITEM_SCENE.instantiate()
	task_list.add_child(item)
	item.setup(task)

	item.task_completed_changed.connect(_on_task_completed_changed)
	item.task_edit_requested.connect(_on_task_edit_requested)
	item.task_delete_requested.connect(_on_task_delete_requested)

	_task_item_instances[task.id] = item

func _update_stats() -> void:
	var stats = TaskManager.get_task_stats()
	stats_label.text = "总计: %d | 已完成: %d | 进行中: %d" % [stats.total, stats.completed, stats.active]

func _on_filter_changed(index: int) -> void:
	var filter_type = filter_option.get_item_id(index)
	TaskManager.set_filter_type(filter_type)
	_refresh_task_list()

func _on_sort_changed(index: int) -> void:
	var sort_type = sort_option.get_item_id(index)
	TaskManager.set_sort_type(sort_type)
	_refresh_task_list()

func _on_add_button_pressed() -> void:
	task_edit_dialog.open()

func _on_close_button_pressed() -> void:
	visible = false

func _on_task_saved(task_data: Dictionary) -> void:
	if task_edit_dialog.edit_task:
		TaskManager.update_task(task_edit_dialog.edit_task.id, task_data)
	else:
		TaskManager.create_task(
			task_data.title,
			task_data.description,
			task_data.category,
			task_data.priority
		)

func _on_dialog_closed() -> void:
	pass

func _on_task_created(task: Task) -> void:
	_refresh_task_list()

func _on_task_updated(task: Task) -> void:
	_refresh_task_list()

func _on_task_deleted(task_id: String) -> void:
	_refresh_task_list()

func _on_task_completed(task_id: String) -> void:
	_refresh_task_list()

func _on_task_uncompleted(task_id: String) -> void:
	_refresh_task_list()

func _on_task_completed_changed(task_id: String, is_completed: bool) -> void:
	if is_completed:
		TaskManager.complete_task(task_id)
	else:
		TaskManager.uncomplete_task(task_id)

func _on_task_edit_requested(task_id: String) -> void:
	var task = TaskManager.get_task_by_id(task_id)
	if task:
		task_edit_dialog.open(task)

func _on_task_delete_requested(task_id: String) -> void:
	TaskManager.delete_task(task_id)
