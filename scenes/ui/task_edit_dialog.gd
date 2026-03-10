extends Control
# 任务编辑对话框

signal task_saved(task_data: Dictionary)
signal dialog_closed

var edit_task: Task = null

@onready var title_input: LineEdit = $MarginContainer/VBoxContainer/FormContainer/TitleInput
@onready var description_input: TextEdit = $MarginContainer/VBoxContainer/FormContainer/DescriptionInput
@onready var category_option: OptionButton = $MarginContainer/VBoxContainer/FormContainer/CategoryOption
@onready var priority_option: OptionButton = $MarginContainer/VBoxContainer/FormContainer/PriorityOption
@onready var save_button: Button = $MarginContainer/VBoxContainer/ButtonContainer/SaveButton
@onready var cancel_button: Button = $MarginContainer/VBoxContainer/ButtonContainer/CancelButton

func _ready() -> void:
	_setup_category_options()
	_setup_priority_options()

	save_button.pressed.connect(_on_save_pressed)
	cancel_button.pressed.connect(_on_cancel_pressed)

func _setup_category_options() -> void:
	category_option.clear()
	category_option.add_item("功能", Task.Category.FEATURE)
	category_option.add_item("Bug", Task.Category.BUG)
	category_option.add_item("优化", Task.Category.OPTIMIZE)
	category_option.add_item("文档", Task.Category.DOCUMENT)
	category_option.add_item("其他", Task.Category.OTHER)

func _setup_priority_options() -> void:
	priority_option.clear()
	priority_option.add_item("低", Task.Priority.LOW)
	priority_option.add_item("中", Task.Priority.MEDIUM)
	priority_option.add_item("高", Task.Priority.HIGH)
	priority_option.add_item("紧急", Task.Priority.URGENT)

func open(task: Task = null) -> void:
	edit_task = task
	visible = true

	if task:
		title_input.text = task.title
		description_input.text = task.description
		# 找到对应分类的索引
		for i in range(category_option.item_count):
			if category_option.get_item_id(i) == task.category:
				category_option.selected = i
				break
		# 找到对应优先级的索引
		for i in range(priority_option.item_count):
			if priority_option.get_item_id(i) == task.priority:
				priority_option.selected = i
				break
	else:
		_clear_form()

func _clear_form() -> void:
	title_input.text = ""
	description_input.text = ""
	category_option.selected = Task.Category.OTHER
	priority_option.selected = Task.Priority.MEDIUM

func _on_save_pressed() -> void:
	var title = title_input.text.strip_edges()
	if title.is_empty():
		return

	var task_data = {
		"title": title,
		"description": description_input.text.strip_edges(),
		"category": category_option.get_selected_id(),
		"priority": priority_option.get_selected_id()
	}

	task_saved.emit(task_data)
	_close()

func _on_cancel_pressed() -> void:
	_close()

func _close() -> void:
	visible = false
	dialog_closed.emit()
