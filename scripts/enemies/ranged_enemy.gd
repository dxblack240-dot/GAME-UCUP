extends EnemyBase

const PROJECTILE_SCENE: PackedScene = preload("res://scenes/enemies/enemy_projectile.tscn")

func _process_ai(_delta: float) -> void:
	var player: Node2D = _get_player()
	var dist: float = INF
	if player:
		dist = global_position.distance_to(player.global_position)

	if dist < detection_range and player:
		facing = 1 if player.global_position.x > global_position.x else -1
		velocity.x = 0.0
		if _attack_cooldown <= 0.0:
			state = State.ATTACK
			_fire_projectile(player.global_position + Vector2(0, -10))
			_attack_cooldown = 1.8
		else:
			state = State.IDLE
	else:
		state = State.PATROL
		velocity.x = facing * (move_speed * 0.6)
		if is_on_wall():
			facing *= -1

func _fire_projectile(target_pos: Vector2) -> void:
	var proj: Area2D = PROJECTILE_SCENE.instantiate() as Area2D
	proj.global_position = global_position + Vector2(facing * 10.0, -12.0)
	proj.set("direction", (target_pos - proj.global_position).normalized())
	get_parent().add_child(proj)
