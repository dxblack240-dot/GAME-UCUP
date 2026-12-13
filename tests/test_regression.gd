extends SceneTree

var passed: int = 0
var failed: int = 0

func _initialize() -> void:
	for t: String in [
		"test_all_scenes_instantiate",
		"test_level_tile_collisions_built",
		"test_game_manager_hp_and_lives_bounds",
		"test_player_damage_cooldown_and_respawn",
		"test_pause_blocked_on_end_screen",
	]:
		var res: Variant = await call(t)
		if res != true:
			failed += 1
			push_error("FAIL %s: did not finish cleanly" % t)

	print("Regression results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func assert_true(cond: bool, label: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		push_error("FAIL: %s" % label)

func assert_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: expected %s, got %s" % [label, str(expected), str(actual)])

func test_all_scenes_instantiate() -> bool:
	var scenes: Array[String] = [
		"res://scenes/main/main.tscn",
		"res://scenes/player/player.tscn",
		"res://scenes/ui/main_menu.tscn",
		"res://scenes/ui/level_select.tscn",
		"res://scenes/ui/settings_menu.tscn",
		"res://scenes/levels/world1_level1.tscn",
		"res://scenes/levels/world1_level2.tscn",
		"res://scenes/levels/world2_level1.tscn",
		"res://scenes/levels/world2_level2.tscn",
		"res://scenes/levels/world3_level1.tscn",
		"res://scenes/levels/world3_boss.tscn",
	]
	for path: String in scenes:
		var packed := load(path) as PackedScene
		assert_true(packed != null, "load " + path)
		if packed:
			var inst: Node = packed.instantiate()
			assert_true(inst != null, "instantiate " + path)
			if inst:
				inst.free()
	return true

func test_level_tile_collisions_built() -> bool:
	var lvl_packed := load("res://scenes/levels/world1_level1.tscn") as PackedScene
	var lvl: Node = lvl_packed.instantiate()
	root.add_child(lvl)
	await process_frame
	var tile_col: Node = lvl.get_node_or_null("TileCollision")
	assert_true(tile_col != null, "TileCollision created in world1_level1")
	if tile_col:
		assert_true(tile_col.get_child_count() > 0, "TileCollision has shapes")
	lvl.queue_free()
	await process_frame
	return true

func test_game_manager_hp_and_lives_bounds() -> bool:
	var gm := root.get_node("GameManager")
	gm.set_hp(999)
	assert_eq(gm.hp, gm.MAX_HP, "hp clamped at MAX_HP")
	gm.set_hp(-10)
	assert_eq(gm.hp, 0, "hp clamped at 0")

	gm.lives = 2
	assert_eq(gm.lose_life(), true, "lose_life returns true when 1 left")
	assert_eq(gm.lives, 1, "lives decremented once")
	assert_eq(gm.lose_life(), false, "lose_life returns false at 0")
	assert_eq(gm.lives, 0, "lives stays 0")
	return true

func test_player_damage_cooldown_and_respawn() -> bool:
	var gm := root.get_node("GameManager")
	gm.lives = 3
	gm.set_hp(5)
	var p_packed := load("res://scenes/player/player.tscn") as PackedScene
	var p: Node = p_packed.instantiate()
	root.add_child(p)
	await process_frame

	p.take_damage(1)
	assert_eq(gm.hp, 4, "first hit reduces HP by 1")
	p.take_damage(1)
	assert_eq(gm.hp, 4, "invulnerability blocks immediate second hit")

	p.queue_free()
	await process_frame
	return true

func test_pause_blocked_on_end_screen() -> bool:
	var gm := root.get_node("GameManager")
	var pm_packed := load("res://scenes/ui/pause_menu.tscn") as PackedScene
	var pm: CanvasLayer = pm_packed.instantiate() as CanvasLayer
	root.add_child(pm)
	await process_frame

	gm.is_end_screen_active = true
	paused = true
	pm._toggle_pause()
	assert_eq(paused, true, "pause stays true when end screen active")

	gm.is_end_screen_active = false
	paused = false
	pm.queue_free()
	await process_frame
	return true
