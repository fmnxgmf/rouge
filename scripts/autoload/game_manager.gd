extends Node
# 游戏管理器 - 管理游戏状态和流程

enum GameState {
	MENU,
	PLAYING,
	PAUSED,
	GAME_OVER
}

var current_state: GameState = GameState.MENU
var current_level: int = 1
var kill_count: int = 0
const MAX_LEVEL: int = 3

func _ready() -> void:
	pass

func start_game() -> void:
	current_state = GameState.PLAYING
	current_level = 1
	EventBus.game_started.emit()

func pause_game() -> void:
	current_state = GameState.PAUSED
	get_tree().paused = true

func resume_game() -> void:
	current_state = GameState.PLAYING
	get_tree().paused = false

func game_over() -> void:
	current_state = GameState.GAME_OVER
	EventBus.game_over.emit()

func reset_game() -> void:
	get_tree().reload_current_scene()
	current_state = GameState.PLAYING
