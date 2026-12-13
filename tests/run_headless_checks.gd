extends SceneTree

func _initialize() -> void:
	var errors: int = 0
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
		if packed == null:
			push_error("FAIL: Could not load scene: " + path)
			errors += 1
		else:
			var inst: Node = packed.instantiate()
			if inst == null:
				push_error("FAIL: Could not instantiate scene: " + path)
				errors += 1
			else:
				inst.free()

	print("Headless scene load check completed with %d error(s)." % errors)
	quit(0 if errors == 0 else 1)
