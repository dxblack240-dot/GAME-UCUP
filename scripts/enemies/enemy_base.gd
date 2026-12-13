class_name EnemyBase
extends CharacterBody2D

enum State { IDLE, PATROL, CHASE, ATTACK, HURT, DEATH }

@export var max_hp: int = 2
@export var move_speed: float = 45.0
@export var chase_speed: float = 70.0
@export var detection_range: float = 140.0
@export var attack_range: float = 24.0
@export var score_value: int = 50
@export var knockback_resist: float = 1.0
@export var has_gravity: bool = true

var state: State = State.PATROL
var hp: int = 2
var facing: int = -1
var _anim_timer: float = 0.0
var _anim_frame: int = 0
var _hurt_timer: float = 0.0
var _attack_cooldown: float = 0.0
var _active_on_screen: bool = true

@onready var sprite: Sprite2D = $Sprite2D
@onready var contact_area: Area2D = $ContactArea

func _ready() -> void:
	add_to_group("enemies")
	hp = max_hp
	if contact_area:
		contact_area.body_entered.connect(_on_contact_body_entered)
	var notifier := get_node_or_null("VisibleOnScreenNotifier2D") as VisibleOnScreenNotifier2D
	if notifier:
		notifier.screen_entered.connect(func() -> void: _active_on_screen = true)
		notifier.screen_exited.connect(func() -> void: _active_on_screen = false)

func _physics_process(delta: float) -> void:
	if state == State.DEATH:
		_update_sprite_anim(delta, 6.0, false)
		return

	if not _active_on_screen:
		return

	if _attack_cooldown > 0.0:
		_attack_cooldown -= delta

	if state == State.HURT:
		_hurt_timer -= delta
		if has_gravity and not is_on_floor():
			velocity.y += 900.0 * delta
		velocity.x = move_toward(velocity.x, 0.0, 400.0 * delta)
		move_and_slide()
		_update_sprite_anim(delta, 10.0, true)
		if _hurt_timer <= 0.0:
			state = State.PATROL
		return

	if has_gravity and not is_on_floor():
		velocity.y = minf(velocity.y + 900.0 * delta, 320.0)

	_process_ai(delta)
	move_and_slide()
	_update_sprite_anim(delta, 8.0, true)

func _process_ai(_delta: float) -> void:
	pass

func _get_player() -> Node2D:
	var players: Array[Node] = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		return players[0] as Node2D
	return null

func _on_contact_body_entered(body: Node2D) -> void:
	if state == State.DEATH or state == State.HURT:
		return
	if body.is_in_group("player") and body.has_method("take_damage"):
		var dir: float = signf(body.global_position.x - global_position.x)
		if dir == 0.0:
			dir = float(facing)
		body.take_damage(1, Vector2(dir * 130.0, -160.0))

func take_damage(amount: int, knockback: Vector2 = Vector2.ZERO) -> void:
	if state == State.DEATH:
		return
	hp -= amount
	AudioManager.play_sfx("enemy_hit")
	if hp <= 0:
		_die()
	else:
		state = State.HURT
		_hurt_timer = 0.22
		velocity = knockback / maxf(knockback_resist, 0.25)

func _die() -> void:
	state = State.DEATH
	_anim_frame = 0
	_anim_timer = 0.0
	if contact_area:
		contact_area.set_deferred("monitoring", false)
	set_collision_layer_value(3, false)
	GameManager.add_score(score_value)
	await get_tree().create_timer(0.5).timeout
	if is_inside_tree():
		queue_free()

func _update_sprite_anim(delta: float, fps: float, looping: bool) -> void:
	if not sprite:
		return
	sprite.flip_h = (facing > 0)
	_anim_timer += delta
	var frame_time: float = 1.0 / fps
	if _anim_timer >= frame_time:
		_anim_timer -= frame_time
		if looping:
			_anim_frame = (_anim_frame + 1) % 4
		else:
			_anim_frame = mini(_anim_frame + 1, 3)
	sprite.frame = int(state) * 4 + _anim_frame
