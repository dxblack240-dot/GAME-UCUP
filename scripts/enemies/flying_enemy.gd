extends EnemyBase

var _hover_time: float = 0.0
var _patrol_origin: Vector2 = Vector2.ZERO

func _ready() -> void:
	has_gravity = false
	_patrol_origin = global_position
	super._ready()

func _process_ai(delta: float) -> void:
	_hover_time += delta
	var player: Node2D = _get_player()
	var dist: float = INF
	if player:
		dist = global_position.distance_to(player.global_position)

	if dist < detection_range and player:
		state = State.CHASE if dist > attack_range else State.ATTACK
		var to_player: Vector2 = (player.global_position + Vector2(0, -12) - global_position).normalized()
		facing = 1 if to_player.x >= 0.0 else -1
		velocity = to_player * chase_speed
	else:
		state = State.PATROL
		if absf(global_position.x - _patrol_origin.x) > 48.0 or is_on_wall():
			facing *= -1
		velocity.x = facing * move_speed
		velocity.y = sin(_hover_time * 4.0) * 24.0
