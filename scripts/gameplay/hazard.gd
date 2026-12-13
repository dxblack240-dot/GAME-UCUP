extends Area2D

@export var damage: int = 1

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		var dir: float = signf(body.global_position.x - global_position.x)
		if dir == 0.0:
			dir = -1.0
		body.take_damage(damage, Vector2(dir * 90.0, -180.0))
