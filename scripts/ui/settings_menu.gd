extends Control

@onready var music_slider: HSlider = $Center/Panel/VBox/MusicRow/MusicSlider
@onready var sfx_slider: HSlider = $Center/Panel/VBox/SfxRow/SfxSlider
@onready var fps_btn: Button = $Center/Panel/VBox/FpsRow/FpsBtn
@onready var btn_back: Button = $Center/Panel/VBox/BackBtn

var _return_to_menu: bool = true

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	music_slider.value = float(SaveManager.data.get("music_volume", 0.75))
	sfx_slider.value = float(SaveManager.data.get("sfx_volume", 0.85))
	_update_fps_text()

	music_slider.value_changed.connect(func(v: float) -> void: AudioManager.set_music_volume(v))
	sfx_slider.value_changed.connect(func(v: float) -> void: AudioManager.set_sfx_volume(v))
	fps_btn.pressed.connect(_on_toggle_fps)
	btn_back.pressed.connect(_on_back)
	btn_back.grab_focus()

func _on_toggle_fps() -> void:
	var cur: int = int(SaveManager.data.get("target_fps", 60))
	SaveManager.data["target_fps"] = 30 if cur >= 60 else 60
	GameManager.apply_performance_settings()
	_update_fps_text()

func _update_fps_text() -> void:
	var cur: int = int(SaveManager.data.get("target_fps", 60))
	fps_btn.text = "%d FPS" % cur

func _on_back() -> void:
	SaveManager.save_game()
	if _return_to_menu:
		get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
	else:
		visible = false
