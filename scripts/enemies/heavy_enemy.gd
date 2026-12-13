extends EnemyBase

@onready var ledge_ray: RayCast2D = $LedgeRay

func _ready() -> void:
	max_hp = 4
	move_speed = 28.0
	chase_speed = 55.0
	knockback_resist = 2.5
	score_value = 120
	super._ready()

func _process_ai(_delta: float) -> void:
	var player: Node2D = _get_player()
	var dist: float = INF
	if player:
		dist = global_position.distance_to(player.global_position)

	if dist < detection_range and player:
		facing = 1 if player.global_position.x > global_position.x else -1
		if dist < attack_range and _attack_cooldown <= 0.0:
			state = State.ATTACK
			velocity.x = facing * (chase_speed * 1.5)
			_attack_cooldown = 1.4
		else:
			state = State.CHASE
			velocity.x = facing * chase_speed
	else:
		state = State.PATROL
		velocity.x = facing * move_speed
		if is_on_wall():
			facing *= -1
		elif is_on_floor() and ledge_ray:
			ledge_ray.position.x = 14.0 * facing
			ledge_ray.force_raycast_update()
			if not ledge_ray.is_colliding():
				facing *= -1
