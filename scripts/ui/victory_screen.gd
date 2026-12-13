extends CanvasLayer

@onready var title_label: Label = $Center/Panel/VBox/TitleLabel
@onready var score_label: Label = $Center/Panel/VBox/ScoreLabel
@onready var btn_next: Button = $Center/Panel/VBox/NextBtn
@onready var btn_menu: Button = $Center/Panel/VBox/MenuBtn

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	btn_next.pressed.connect(func() -> void:
		GameManager.is_end_screen_active = false
		GameManager.load_next_level()
	)
	btn_menu.pressed.connect(func() -> void:
		GameManager.is_end_screen_active = false
		GameManager.go_to_main_menu()
	)

func show_victory(is_final_boss: bool = false) -> void:
	GameManager.is_end_screen_active = true
	get_tree().paused = true
	visible = true
	if is_final_boss:
		title_label.text = "QUEST COMPLETE!"
		btn_next.visible = false
		btn_menu.grab_focus()
	else:
		title_label.text = "LEVEL COMPLETED!"
		btn_next.visible = GameManager.has_next_level()
		btn_next.grab_focus()
	score_label.text = "Total Score: %d   Coins: %d" % [GameManager.score, GameManager.level_coins]
