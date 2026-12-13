extends CanvasLayer

@onready var btn_left: TouchScreenButton = $BottomLeft/LeftBtn
@onready var btn_right: TouchScreenButton = $BottomLeft/RightBtn
@onready var btn_jump: TouchScreenButton = $BottomRight/JumpBtn
@onready var btn_attack: TouchScreenButton = $BottomRight/AttackBtn
@onready var btn_pause: TouchScreenButton = $TopRight/PauseBtn

func _ready() -> void:
	btn_left.action = "move_left"
	btn_right.action = "move_right"
	btn_jump.action = "jump"
	btn_attack.action = "attack"
	btn_pause.action = "pause"
