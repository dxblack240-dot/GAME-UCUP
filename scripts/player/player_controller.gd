class_name PlayerController
extends CharacterBody2D

signal player_died

const SPEED: float = 135.0
const GROUND_ACCEL: float = 1350.0
const GROUND_DECEL: float = 1600.0
const AIR_ACCEL: float = 900.0
const AIR_DECEL: float = 650.0
const JUMP_VELOCITY: float = -320.0
const DOUBLE_JUMP_VELOCITY: float = -290.0
const RISE_GRAVITY: float = 914.29
const FALL_GRAVITY: float = 1645.71
const MAX_FALL_SPEED: float = 360.0
const COYOTE_TICKS: int = 6
const BUFFER_TICKS: int = 7
const NEVER_TICK: int = -1000000

@export var fall_limit_y: float = 600.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D

var _tick: int = 0
var _last_ground_tick: int = NEVER_TICK
var _last_jump_press_tick: int = NEVER_TICK
var _can_double_jump: bool = false
var _facing: int = 1
var _was_on_floor: bool = false

var _is_attacking: bool = false
var _is_hurt: bool = false
var _hurt_timer: float = 0.0
var _is_dead: bool = false
var _invuln_timer: float = 0.0
var _land_timer: float = 0.0
var _walk_sfx_timer: float = 0.0
var _spawn_position: Vector2 = Vector2.ZERO

func _ready() -> void:
	add_to_group("player")
	_spawn_position = global_position + Vector2(0, -2)
	if GameManager.has_checkpoint:
		global_position = GameManager.checkpoint_position + Vector2(0, -2)
	else:
		global_position = _spawn_position
	attack_shape.disabled = true
	attack_hitbox.body_entered.connect(_on_attack_hitbox_body_entered)
	anim.animation_finished.connect(_on_animation_finished)

func is_dead() -> bool:
	return _is_dead

func _physics_process(delta: float) -> void:
	if _is_dead:
		velocity.x = move_toward(velocity.x, 0.0, GROUND_DECEL * delta)
		velocity.y = minf(velocity.y + FALL_GRAVITY * delta, MAX_FALL_SPEED)
		move_and_slide()
		return

	_tick += 1
	if _invuln_timer > 0.0:
		_invuln_timer = maxf(0.0, _invuln_timer - delta)
		sprite.modulate.a = 0.5 if int(_invuln_timer * 16.0) % 2 == 0 else 1.0
	else:
		sprite.modulate.a = 1.0

	if _is_hurt:
		_hurt_timer -= delta
		if _hurt_timer <= 0.0:
			_is_hurt = false

	if _land_timer > 0.0:
		_land_timer = maxf(0.0, _land_timer - delta)

	if is_on_floor() and velocity.y >= 0.0:
		_last_ground_tick = _tick
		_can_double_jump = true

	if Input.is_action_just_pressed("jump"):
		_last_jump_press_tick = _tick

	# Gravity with asymmetric rise/fall + apex hang
	if not is_on_floor():
		var grav: float = RISE_GRAVITY if velocity.y < 0.0 else FALL_GRAVITY
		if absf(velocity.y) < 45.0 and Input.is_action_pressed("jump"):
			grav *= 0.5
		velocity.y = minf(velocity.y + grav * delta, MAX_FALL_SPEED)

	# Jump & Double Jump
	var buffered_jump: bool = (_tick - _last_jump_press_tick) <= BUFFER_TICKS
	var has_coyote: bool = (_tick - _last_ground_tick) <= COYOTE_TICKS

	if buffered_jump and not _is_hurt:
		if has_coyote:
			velocity.y = JUMP_VELOCITY
			_last_ground_tick = NEVER_TICK
			_last_jump_press_tick = NEVER_TICK
			AudioManager.play_sfx("jump")
			_play_anim("jump")
		elif _can_double_jump:
			velocity.y = DOUBLE_JUMP_VELOCITY
			_can_double_jump = false
			_last_jump_press_tick = NEVER_TICK
			AudioManager.play_sfx("jump", 0.12)
			_play_anim("double_jump")

	# Variable jump height
	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= 0.48

	# Horizontal movement
	if not _is_hurt:
		var dir: float = Input.get_axis("move_left", "move_right")
		if dir != 0.0:
			_facing = 1 if dir > 0.0 else -1
			sprite.flip_h = (_facing < 0)
			attack_hitbox.position.x = 16.0 * _facing
			var accel: float = GROUND_ACCEL if is_on_floor() else AIR_ACCEL
			velocity.x = move_toward(velocity.x, dir * SPEED, accel * delta)
		else:
			var decel: float = GROUND_DECEL if is_on_floor() else AIR_DECEL
			velocity.x = move_toward(velocity.x, 0.0, decel * delta)

	# Attack trigger
	if Input.is_action_just_pressed("attack") and not _is_attacking and not _is_hurt:
		_start_attack()

	move_and_slide()

	# Landing detection
	if is_on_floor() and not _was_on_floor:
		_land_timer = 0.14
		AudioManager.play_sfx("land")
	_was_on_floor = is_on_floor()

	# Footstep SFX
	if is_on_floor() and absf(velocity.x) > 30.0 and not _is_attacking:
		_walk_sfx_timer -= delta
		if _walk_sfx_timer <= 0.0:
			_walk_sfx_timer = 0.24
			AudioManager.play_sfx("walk", 0.1)
	else:
		_walk_sfx_timer = 0.0

	# Pitfall check
	if global_position.y > fall_limit_y:
		_handle_pitfall()

	_update_animation()

func _start_attack() -> void:
	_is_attacking = true
	attack_hitbox.position.x = 16.0 * _facing
	attack_shape.set_deferred("disabled", false)
	AudioManager.play_sfx("attack")
	_play_anim("attack")

func _on_attack_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies") and body.has_method("take_damage"):
		body.take_damage(1, Vector2(_facing * 140.0, -90.0))

func take_damage(amount: int, knockback: Vector2 = Vector2(-120.0, -140.0)) -> void:
	if amount <= 0 or _is_dead or _invuln_timer > 0.0:
		return
	_is_hurt = true
	_hurt_timer = 0.30
	_is_attacking = false
	attack_shape.set_deferred("disabled", true)
	_invuln_timer = 1.0
	velocity = knockback
	AudioManager.play_sfx("hurt")

	var new_hp: int = maxi(0, GameManager.hp - amount)
	GameManager.set_hp(new_hp)
	if new_hp <= 0:
		_die()
	else:
		anim.stop()
		_play_anim("hurt")

func _handle_pitfall() -> void:
	if _is_dead:
		return
	AudioManager.play_sfx("hurt")
	GameManager.set_hp(0)
	_die()

func _die() -> void:
	if _is_dead:
		return
	_is_dead = true
	_is_attacking = false
	_is_hurt = false
	attack_shape.set_deferred("disabled", true)
	_play_anim("death")
	await get_tree().create_timer(0.9).timeout
	if not is_inside_tree():
		return
	if GameManager.lose_life():
		GameManager.set_hp(GameManager.MAX_HP)
		_is_dead = false
		_is_hurt = false
		_hurt_timer = 0.0
		_is_attacking = false
		_can_double_jump = false
		_last_ground_tick = NEVER_TICK
		_last_jump_press_tick = NEVER_TICK
		_invuln_timer = 1.5
		velocity = Vector2.ZERO
		var safe_pos: Vector2 = GameManager.checkpoint_position if GameManager.has_checkpoint else _spawn_position
		global_position = safe_pos + Vector2(0, -2)
	else:
		player_died.emit()

func _update_animation() -> void:
	if _is_dead or _is_hurt or _is_attacking:
		return
	if not is_on_floor():
		if velocity.y < 0.0:
			if anim.current_animation != "double_jump":
				_play_anim("jump")
		else:
			_play_anim("fall")
	elif _land_timer > 0.0 and absf(velocity.x) < 10.0:
		_play_anim("land")
	elif absf(velocity.x) > 80.0:
		_play_anim("run")
	elif absf(velocity.x) > 8.0:
		_play_anim("walk")
	else:
		_play_anim("idle")

func _play_anim(anim_name: String) -> void:
	if anim.current_animation != anim_name:
		anim.play(anim_name)

func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"attack":
		_is_attacking = false
		attack_shape.set_deferred("disabled", true)
	elif anim_name == &"hurt":
		_is_hurt = false
		_hurt_timer = 0.0
	elif anim_name == &"land":
		_land_timer = 0.0
