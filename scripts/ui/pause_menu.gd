extends CanvasLayer

@onready var panel: PanelContainer = $Center/Panel
@onready var btn_resume: Button = $Center/Panel/VBox/ResumeBtn
@onready var btn_restart: Button = $Center/Panel/VBox/RestartBtn
@onready var btn_settings: Button = $Center/Panel/VBox/SettingsBtn
@onready var btn_menu: Button = $Center/Panel/VBox/MenuBtn
@onready var settings_overlay: Control = $SettingsOverlay

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	settings_overlay.visible = false
	settings_overlay.set("_return_to_menu", false)

	btn_resume.pressed.connect(_toggle_pause)
	btn_restart.pressed.connect(func() -> void:
		GameManager.lives = GameManager.STARTING_LIVES
		GameManager.restart_current_level()
	)
	btn_settings.pressed.connect(func() -> void: settings_overlay.visible = true)
	btn_menu.pressed.connect(func() -> void: GameManager.go_to_main_menu())

func _unhandled_input(event: InputEvent) -> void:
	if GameManager.is_end_screen_active:
		return
	if event.is_action_pressed("pause"):
		_toggle_pause()

func _toggle_pause() -> void:
	if GameManager.is_end_screen_active:
		return
	var next_paused: bool = not get_tree().paused
	get_tree().paused = next_paused
	visible = next_paused
	settings_overlay.visible = false
	if next_paused:
		btn_resume.grab_focus()
