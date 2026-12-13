extends Area2D

@onready var sprite: Sprite2D = $Sprite2D
var _timer: float = 0.0
var _collected: bool = false

func _ready() -> void:
	add_to_group("coins")
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	_timer += delta * 8.0
	sprite.frame = int(_timer) % 4

func _on_body_entered(body: Node2D) -> void:
	if _collected:
		return
	if body.is_in_group("player"):
		_collected = true
		AudioManager.play_sfx("coin")
		GameManager.add_coin(1)
		queue_free()
