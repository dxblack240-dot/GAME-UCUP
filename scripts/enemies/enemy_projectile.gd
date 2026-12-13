extends Area2D

@export var speed: float = 150.0
@export var damage: int = 1
@export var lifetime: float = 3.5

var direction: Vector2 = Vector2.LEFT

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var timer := get_tree().create_timer(lifetime)
	timer.timeout.connect(_on_timeout)

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		var kb_x: float = signf(direction.x) * 110.0
		body.take_damage(damage, Vector2(kb_x, -130.0))
		queue_free()
	elif not body.is_in_group("enemies"):
		queue_free()

func _on_timeout() -> void:
	if is_inside_tree():
		queue_free()
