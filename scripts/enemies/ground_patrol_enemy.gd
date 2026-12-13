extends EnemyBase

@onready var ledge_ray: RayCast2D = $LedgeRay

func _process_ai(_delta: float) -> void:
	var player: Node2D = _get_player()
	var dist: float = INF
	if player:
		dist = global_position.distance_to(player.global_position)

	if dist < detection_range and player:
		state = State.CHASE
		facing = 1 if player.global_position.x > global_position.x else -1
		velocity.x = facing * chase_speed
		if dist < attack_range and _attack_cooldown <= 0.0 and is_on_floor():
			state = State.ATTACK
			velocity.y = -130.0
			velocity.x = facing * (chase_speed * 1.35)
			_attack_cooldown = 1.1
	else:
		state = State.PATROL
		velocity.x = facing * move_speed
		if is_on_wall():
			facing *= -1
		elif is_on_floor() and ledge_ray:
			ledge_ray.position.x = 10.0 * facing
			ledge_ray.force_raycast_update()
			if not ledge_ray.is_colliding():
				facing *= -1
