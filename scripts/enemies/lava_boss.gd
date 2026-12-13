extends EnemyBase

signal boss_defeated

const PROJECTILE_SCENE: PackedScene = preload("res://scenes/enemies/enemy_projectile.tscn")

enum BossPattern { VOLLEY, DASH, LEAP_SLAM }

var _pattern_index: int = 0
var _pattern_timer: float = 1.2
var _is_dashing: bool = false
var _was_in_air: bool = false

func _ready() -> void:
	max_hp = 20
	move_speed = 50.0
	chase_speed = 95.0
	detection_range = 400.0
	knockback_resist = 5.0
	score_value = 1000
	super._ready()
	_active_on_screen = true
	GameManager.boss_hp_changed.emit(hp, max_hp, true)

func _process_ai(delta: float) -> void:
	var player: Node2D = _get_player()
	if not player:
		state = State.IDLE
		velocity.x = 0.0
		return

	if _is_dashing:
		state = State.ATTACK
		if is_on_wall():
			_is_dashing = false
			velocity.x = 0.0
		return

	if not is_on_floor():
		_was_in_air = true
	elif _was_in_air:
		_was_in_air = false
		_spawn_shockwave()

	facing = 1 if player.global_position.x > global_position.x else -1
	_pattern_timer -= delta

	var phase_mult: float = 0.72 if hp <= max_hp / 2 else 1.0
	if _pattern_timer <= 0.0:
		var pat: BossPattern = (_pattern_index % 3) as BossPattern
		_pattern_index += 1
		match pat:
			BossPattern.VOLLEY:
				state = State.ATTACK
				velocity.x = 0.0
				_fire_volley(player.global_position + Vector2(0, -10))
				_pattern_timer = 1.6 * phase_mult
			BossPattern.DASH:
				_execute_dash()
				_pattern_timer = 1.5 * phase_mult
			BossPattern.LEAP_SLAM:
				state = State.ATTACK
				velocity.y = -270.0
				velocity.x = facing * 130.0
				_pattern_timer = 1.8 * phase_mult
	else:
		state = State.CHASE
		velocity.x = facing * move_speed

func _fire_volley(target_pos: Vector2) -> void:
	var base_dir: Vector2 = (target_pos - (global_position + Vector2(0, -24))).normalized()
	for angle_deg: float in [-18.0, 0.0, 18.0]:
		var proj: Area2D = PROJECTILE_SCENE.instantiate() as Area2D
		proj.global_position = global_position + Vector2(facing * 16.0, -24.0)
		proj.set("direction", base_dir.rotated(deg_to_rad(angle_deg)))
		proj.set("speed", 165.0)
		get_parent().add_child(proj)

func _execute_dash() -> void:
	_is_dashing = true
	velocity.x = facing * 195.0
	await get_tree().create_timer(0.65).timeout
	if is_inside_tree():
		_is_dashing = false
		velocity.x = 0.0

func _spawn_shockwave() -> void:
	for dir_x: float in [-1.0, 1.0]:
		var proj: Area2D = PROJECTILE_SCENE.instantiate() as Area2D
		proj.global_position = global_position + Vector2(dir_x * 14.0, -8.0)
		proj.set("direction", Vector2(dir_x, 0.0))
		proj.set("speed", 140.0)
		get_parent().add_child(proj)

func take_damage(amount: int, knockback: Vector2 = Vector2.ZERO) -> void:
	super.take_damage(amount, knockback)
	GameManager.boss_hp_changed.emit(maxi(0, hp), max_hp, hp > 0)

func _die() -> void:
	GameManager.boss_hp_changed.emit(0, max_hp, false)
	boss_defeated.emit()
	super._die()
