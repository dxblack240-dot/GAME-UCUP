extends Area2D

@onready var sprite: Sprite2D = $Sprite2D
var _activated: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if _activated:
		return
	if body.is_in_group("player"):
		_activated = true
		sprite.frame = 1
		GameManager.checkpoint_position = global_position
		GameManager.has_checkpoint = true
		AudioManager.play_sfx("coin", 0.02)
