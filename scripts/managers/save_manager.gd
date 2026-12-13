extends Node

const SAVE_PATH: String = "user://embervale_save.json"
const SAVE_VERSION: int = 1

var data: Dictionary = {}

func _ready() -> void:
	load_game()

func get_default_data() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"last_level_index": 0,
		"unlocked_level_index": 0,
		"total_coins": 0,
		"high_score": 0,
		"music_volume": 0.75,
		"sfx_volume": 0.85,
		"target_fps": 60,
	}

func load_game() -> void:
	var loaded: Dictionary = {}
	for path in [SAVE_PATH, SAVE_PATH + ".bak"]:
		if FileAccess.file_exists(path):
			var raw: String = FileAccess.get_file_as_string(path)
			var parsed: Variant = JSON.parse_string(raw)
			if parsed is Dictionary and parsed.has("version"):
				loaded = parsed
				break

	if loaded.is_empty():
		data = get_default_data()
	else:
		data = _migrate(loaded)

func _migrate(raw_data: Dictionary) -> Dictionary:
	var defaults: Dictionary = get_default_data()
	for key in defaults.keys():
		if not raw_data.has(key):
			raw_data[key] = defaults[key]
	raw_data["version"] = int(raw_data.get("version", SAVE_VERSION))
	raw_data["last_level_index"] = int(raw_data.get("last_level_index", 0))
	raw_data["unlocked_level_index"] = int(raw_data.get("unlocked_level_index", 0))
	raw_data["total_coins"] = int(raw_data.get("total_coins", 0))
	raw_data["high_score"] = int(raw_data.get("high_score", 0))
	raw_data["music_volume"] = float(raw_data.get("music_volume", 0.75))
	raw_data["sfx_volume"] = float(raw_data.get("sfx_volume", 0.85))
	raw_data["target_fps"] = int(raw_data.get("target_fps", 60))
	return raw_data

func save_game() -> Error:
	var tmp_path: String = SAVE_PATH + ".tmp"
	var f: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	if not f.store_string(JSON.stringify(data, "\t")):
		f.close()
		return ERR_FILE_CANT_WRITE
	f.close()
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.rename_absolute(SAVE_PATH, SAVE_PATH + ".bak")
	return DirAccess.rename_absolute(tmp_path, SAVE_PATH)

func record_level_progress(level_idx: int, coins_earned: int, score_earned: int) -> void:
	data["last_level_index"] = level_idx
	if level_idx + 1 > int(data["unlocked_level_index"]):
		data["unlocked_level_index"] = mini(level_idx + 1, 5)
	data["total_coins"] = int(data["total_coins"]) + coins_earned
	if score_earned > int(data["high_score"]):
		data["high_score"] = score_earned
	save_game()

func reset_progress() -> void:
	var music_vol: float = float(data.get("music_volume", 0.75))
	var sfx_vol: float = float(data.get("sfx_volume", 0.85))
	var fps: int = int(data.get("target_fps", 60))
	data = get_default_data()
	data["music_volume"] = music_vol
	data["sfx_volume"] = sfx_vol
	data["target_fps"] = fps
	save_game()
