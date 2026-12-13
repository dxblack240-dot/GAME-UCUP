extends Area2D

@export var active_duration: float = 1.5
@export var inactive_duration: float = 1.5
@export var damage: int = 1

@onready var sprite: Sprite2D = $Sprite2D
@onready var shape: CollisionShape2D = $CollisionShape2D

var _is_active: bool = false
var _timer: float = 0.0
var _anim_t: float = 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_set_active(false)

func _process(delta: float) -> void:
	_timer += delta
	var limit: float = active_duration if _is_active else inactive_duration
	if _timer >= limit:
		_timer = 0.0
		_set_active(not _is_active)

	if _is_active:
		_anim_t += delta * 10.0
		sprite.frame = 2 + (int(_anim_t) % 2)
	else:
		sprite.frame = 1

func _set_active(active: bool) -> void:
	_is_active = active
	shape.set_deferred("disabled", not active)

func _on_body_entered(body: Node2D) -> void:
	if _is_active and body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(damage, Vector2(-80.0, -190.0))
