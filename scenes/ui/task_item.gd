extends Control
# 任务项组件

signal task_clicked(task_id: String)
signal task_completed_changed(task_id: String, is_completed: bool)
signal task_edit_requested(task_id: String)
signal task_delete_requested(task_id: String)

var task_id: String = ""
var _is_completed: bool = false

@onready var check_button: CheckButton = $MarginContainer/HBoxContainer/CheckButton
@onready var title_label: Label = $MarginContainer/HBoxContainer/VBoxContainer/TitleLabel
@onready var description_label: Label = $MarginContainer/HBoxContainer/VBoxContainer/DescriptionLabel
@onready var category_label: Label = $MarginContainer/HBoxContainer/VBoxContainer/CategoryLabel
@onready var priority_label: Label = $MarginContainer/HBoxContainer/VBoxContainer/PriorityLabel

func setup(task: Task) -> void:
	task_id = task.id
	_is_completed = task.is_completed

	title_label.text = task.title
	description_label.text = task.description
	description_label.visible = not task.description.is_empty()

	category_label.text = Task.get_category_name(task.category)
	priority_label.text = Task.get_priority_name(task.priority)

	check_button.button_pressed = task.is_completed

	# 设置颜色
	_set_priority_color(task.priority)
	_set_category_color(task.category)

	# 完成状态样式
	if task.is_completed:
		title_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	else:
		title_label.remove_theme_color_override("font_color")

func _set_priority_color(priority: Task.Priority) -> void:
	var color: Color
	match priority:
		Task.Priority.URGENT:
			color = Color(1, 0.3, 0.3)  # 红色
		Task.Priority.HIGH:
			color = Color(1, 0.6, 0.2)  # 橙色
		Task.Priority.MEDIUM:
			color = Color(1, 1, 0.4)   # 黄色
		Task.Priority.LOW:
			color = Color(0.5, 0.8, 0.5)  # 绿色
	priority_label.add_theme_color_override("font_color", color)

func _set_category_color(category: Task.Category) -> void:
	var color: Color
	match category:
		Task.Category.FEATURE:
			color = Color(0.4, 0.7, 1)  # 蓝色
		Task.Category.BUG:
			color = Color(1, 0.4, 0.4)  # 红色
		Task.Category.OPTIMIZE:
			color = Color(0.7, 1, 0.4)  # 浅绿
		Task.Category.DOCUMENT:
			color = Color(0.8, 0.6, 1)  # 紫色
		Task.Category.OTHER:
			color = Color(0.7, 0.7, 0.7)  # 灰色
	category_label.add_theme_color_override("font_color", color)

func _on_check_button_toggled(toggled_on: bool) -> void:
	_is_completed = toggled_on
	task_completed_changed.emit(task_id, toggled_on)

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		task_clicked.emit(task_id)

func _on_edit_button_pressed() -> void:
	task_edit_requested.emit(task_id)

func _on_delete_button_pressed() -> void:
	task_delete_requested.emit(task_id)
