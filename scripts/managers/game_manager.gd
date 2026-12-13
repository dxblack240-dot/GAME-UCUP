extends Node

signal hp_changed(current_hp: int, max_hp: int)
signal lives_changed(current_lives: int)
signal coins_changed(level_coins: int)
signal score_changed(total_score: int)
signal boss_hp_changed(current_hp: int, max_hp: int, visible: bool)

const LEVELS: Array[Dictionary] = [
	{"id": 0, "world": 1, "name": "1-1 Green Forest", "scene": "res://scenes/levels/world1_level1.tscn", "bgm": "forest"},
	{"id": 1, "world": 1, "name": "1-2 Deep Woods", "scene": "res://scenes/levels/world1_level2.tscn", "bgm": "forest"},
	{"id": 2, "world": 2, "name": "2-1 Crystal Cavern", "scene": "res://scenes/levels/world2_level1.tscn", "bgm": "cave"},
	{"id": 3, "world": 2, "name": "2-2 Abyssal Depths", "scene": "res://scenes/levels/world2_level2.tscn", "bgm": "cave"},
	{"id": 4, "world": 3, "name": "3-1 Lava Keep", "scene": "res://scenes/levels/world3_level1.tscn", "bgm": "castle"},
	{"id": 5, "world": 3, "name": "3-2 Obsidian Throne", "scene": "res://scenes/levels/world3_boss.tscn", "bgm": "boss"},
]

const MAX_HP: int = 5
const STARTING_LIVES: int = 3

var current_level_index: int = 0
var hp: int = MAX_HP
var lives: int = STARTING_LIVES
var level_coins: int = 0
var score: int = 0
var _level_start_score: int = 0
var checkpoint_position: Vector2 = Vector2.ZERO
var has_checkpoint: bool = false
var is_end_screen_active: bool = false

func _ready() -> void:
	apply_performance_settings()

func apply_performance_settings() -> void:
	var fps: int = int(SaveManager.data.get("target_fps", 60))
	Engine.max_fps = 60 if fps >= 60 else 30

func start_new_game() -> void:
	lives = STARTING_LIVES
	score = 0
	_level_start_score = 0
	load_level(0)

func continue_game() -> void:
	lives = STARTING_LIVES
	score = 0
	_level_start_score = 0
	var idx: int = clampi(int(SaveManager.data.get("last_level_index", 0)), 0, LEVELS.size() - 1)
	load_level(idx)

func load_level(index: int, is_retry: bool = false) -> void:
	current_level_index = clampi(index, 0, LEVELS.size() - 1)
	hp = MAX_HP
	level_coins = 0
	has_checkpoint = false
	checkpoint_position = Vector2.ZERO
	is_end_screen_active = false
	if is_retry:
		score = _level_start_score
	else:
		_level_start_score = score
	get_tree().paused = false
	var info: Dictionary = LEVELS[current_level_index]
	AudioManager.play_bgm(String(info["bgm"]))
	get_tree().change_scene_to_file(String(info["scene"]))

func restart_current_level() -> void:
	load_level(current_level_index, true)

func go_to_main_menu() -> void:
	get_tree().paused = false
	is_end_screen_active = false
	AudioManager.stop_bgm()
	boss_hp_changed.emit(0, 1, false)
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")

func add_coin(amount: int = 1) -> void:
	level_coins += amount
	add_score(amount * 25)
	coins_changed.emit(level_coins)

func add_score(points: int) -> void:
	score += points
	score_changed.emit(score)

func set_hp(new_hp: int) -> void:
	hp = clampi(new_hp, 0, MAX_HP)
	hp_changed.emit(hp, MAX_HP)

func lose_life() -> bool:
	lives = maxi(0, lives - 1)
	lives_changed.emit(lives)
	return lives > 0

func complete_current_level() -> void:
	add_score(250 + hp * 50)
	SaveManager.record_level_progress(current_level_index, level_coins, score)
	AudioManager.play_sfx("victory")

func has_next_level() -> bool:
	return current_level_index + 1 < LEVELS.size()

func load_next_level() -> void:
	if has_next_level():
		load_level(current_level_index + 1)
	else:
		go_to_main_menu()
