extends SceneTree

# Headless ground & floor test for all 6 levels (godot-gdscript-headless-testing pattern).
# Run: godot --headless --path . --script res://tests/test_level_ground.gd

const LEVELS: Array[String] = [
	"res://scenes/levels/world1_level1.tscn",
	"res://scenes/levels/world1_level2.tscn",
	"res://scenes/levels/world2_level1.tscn",
	"res://scenes/levels/world2_level2.tscn",
	"res://scenes/levels/world3_level1.tscn",
	"res://scenes/levels/world3_boss.tscn",
]

var passed: int = 0
var failed: int = 0

func _initialize() -> void:
	var ok: bool = await _run_all()
	if not ok:
		failed += 1
		push_error("FAIL: test runner did not complete")
	print("Ground test results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func _assert_true(cond: bool, label: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		push_error("FAIL: " + label)

func _run_all() -> bool:
	await process_frame
	for path: String in LEVELS:
		var packed := load(path) as PackedScene
		_assert_true(packed != null, "load " + path)
		if packed == null:
			continue

		var level: Node = packed.instantiate()
		root.add_child(level)

		# Wait physics frames so _ready() and CharacterBody2D floor contact settle
		for _i in 6:
			await physics_frame

		var build_ok_val: Variant = level.get("build_ok")
		_assert_true(build_ok_val == true, path + " build_ok == true")

		var tile_col: Node = level.get_node_or_null("TileCollision")
		_assert_true(tile_col != null, path + " has TileCollision")
		if tile_col:
			_assert_true(tile_col.get_child_count() > 0, path + " TileCollision has shapes")

		var player := level.get_node_or_null("Player") as CharacterBody2D
		_assert_true(player != null, path + " has Player")
		if player:
			_assert_true(player.is_on_floor(), path + " player.is_on_floor()")
			_assert_true(player.global_position.y <= 226.0, path + " player did not fall through ground (y=%s)" % str(player.global_position.y))

		level.queue_free()
		await process_frame
	return true
