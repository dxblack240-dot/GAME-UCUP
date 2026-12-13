extends Control

@onready var grid: GridContainer = $Center/Panel/VBox/Grid
@onready var btn_back: Button = $Center/Panel/VBox/BackBtn

func _ready() -> void:
	var unlocked: int = int(SaveManager.data.get("unlocked_level_index", 0))
	for i in range(GameManager.LEVELS.size()):
		var info: Dictionary = GameManager.LEVELS[i]
		var btn := Button.new()
		btn.text = String(info["name"])
		btn.disabled = i > unlocked
		btn.custom_minimum_size = Vector2(120, 26)
		var idx: int = i
		btn.pressed.connect(func() -> void: GameManager.load_level(idx))
		grid.add_child(btn)
		if i == 0:
			btn.grab_focus()

	btn_back.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn"))
