extends Area2D

signal gate_reached

@onready var sprite: Sprite2D = $Sprite2D
var _timer: float = 0.0
var _triggered: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	_timer += delta * 6.0
	sprite.frame = int(_timer) % 4

func _on_body_entered(body: Node2D) -> void:
	if _triggered:
		return
	if body.is_in_group("player"):
		_triggered = true
		gate_reached.emit()
