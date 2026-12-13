extends AnimatableBody2D

@export var move_offset: Vector2 = Vector2(64, 0)
@export var speed: float = 1.4

var _start_pos: Vector2 = Vector2.ZERO
var _time: float = 0.0

func _ready() -> void:
	_start_pos = global_position

func _physics_process(delta: float) -> void:
	_time += delta * speed
	var t: float = (sin(_time) + 1.0) * 0.5
	global_position = _start_pos.lerp(_start_pos + move_offset, t)
