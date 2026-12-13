extends CanvasLayer

const HEART_FULL: Texture2D = preload("res://assets/ui/heart_full.png")
const HEART_EMPTY: Texture2D = preload("res://assets/ui/heart_empty.png")

@onready var hearts_box: HBoxContainer = $TopLeft/VBox/HeartsBox
@onready var coins_label: Label = $TopLeft/VBox/StatsRow/CoinsLabel
@onready var lives_label: Label = $TopLeft/VBox/StatsRow/LivesLabel
@onready var level_label: Label = $TopCenter/LevelLabel
@onready var boss_box: VBoxContainer = $BottomCenter/BossBox
@onready var boss_bar: ProgressBar = $BottomCenter/BossBox/BossBar

func _ready() -> void:
	GameManager.hp_changed.connect(_on_hp_changed)
	GameManager.coins_changed.connect(_on_coins_changed)
	GameManager.lives_changed.connect(_on_lives_changed)
	GameManager.boss_hp_changed.connect(_on_boss_hp_changed)

	var info: Dictionary = GameManager.LEVELS[GameManager.current_level_index]
	level_label.text = String(info["name"])
	boss_box.visible = false
	_on_hp_changed(GameManager.hp, GameManager.MAX_HP)
	_on_coins_changed(GameManager.level_coins)
	_on_lives_changed(GameManager.lives)

func _on_hp_changed(current_hp: int, max_hp: int) -> void:
	for child in hearts_box.get_children():
		child.queue_free()
	for i in range(max_hp):
		var icon := TextureRect.new()
		icon.texture = HEART_FULL if i < current_hp else HEART_EMPTY
		icon.stretch_mode = TextureRect.STRETCH_KEEP
		hearts_box.add_child(icon)

func _on_coins_changed(level_coins: int) -> void:
	coins_label.text = "Coins: %d" % level_coins

func _on_lives_changed(current_lives: int) -> void:
	lives_label.text = "Lives: %d" % current_lives

func _on_boss_hp_changed(current_hp: int, max_hp: int, is_visible: bool) -> void:
	boss_box.visible = is_visible
	boss_bar.max_value = max_hp
	boss_bar.value = current_hp
