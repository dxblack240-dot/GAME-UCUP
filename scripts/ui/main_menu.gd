extends Control

@onready var btn_continue: Button = $Center/Panel/VBox/ContinueBtn
@onready var btn_play: Button = $Center/Panel/VBox/PlayBtn
@onready var btn_levels: Button = $Center/Panel/VBox/LevelsBtn
@onready var btn_settings: Button = $Center/Panel/VBox/SettingsBtn
@onready var btn_exit: Button = $Center/Panel/VBox/ExitBtn
@onready var stats_label: Label = $Center/Panel/VBox/StatsLabel

func _ready() -> void:
	var unlocked: int = int(SaveManager.data.get("unlocked_level_index", 0))
	var high_score: int = int(SaveManager.data.get("high_score", 0))
	var total_coins: int = int(SaveManager.data.get("total_coins", 0))
	stats_label.text = "High Score: %d   Coins: %d" % [high_score, total_coins]
	btn_continue.disabled = (unlocked == 0 and int(SaveManager.data.get("last_level_index", 0)) == 0)

	btn_play.pressed.connect(func() -> void: GameManager.start_new_game())
	btn_continue.pressed.connect(func() -> void: GameManager.continue_game())
	btn_levels.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/ui/level_select.tscn"))
	btn_settings.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/ui/settings_menu.tscn"))
	btn_exit.pressed.connect(func() -> void: get_tree().quit())
	btn_play.grab_focus()
