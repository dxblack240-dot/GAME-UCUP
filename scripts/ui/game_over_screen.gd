extends CanvasLayer

@onready var btn_retry: Button = $Center/Panel/VBox/RetryBtn
@onready var btn_menu: Button = $Center/Panel/VBox/MenuBtn

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	btn_retry.pressed.connect(func() -> void:
		GameManager.lives = GameManager.STARTING_LIVES
		GameManager.restart_current_level()
	)
	btn_menu.pressed.connect(func() -> void: GameManager.go_to_main_menu())

func show_game_over() -> void:
	get_tree().paused = true
	visible = true
	btn_retry.grab_focus()
