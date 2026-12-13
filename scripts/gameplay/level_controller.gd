extends Node2D

# Tilemap level dibangun dari `tile_rows` tanpa API TileSet/TileData runtime.
# Visual digambar langsung lewat _draw(); collision dibuat dari StaticBody2D
# dengan RectangleShape2D hasil penggabungan tile yang bersebelahan.

const TILE: int = 16
const WALLS_LAYER: int = 2          # layer fisik "walls" (player mask mencakup bit ini)
const SOLID_CHARS: String = "#=B"
const PLATFORM_CHARS: String = "-"
const PLATFORM_HEIGHT: float = 6.0  # one-way: hanya 6 px bagian atas tile
# Kolom tile pada forest_tiles.png / cave_tiles.png / castle_tiles.png
const TILE_COLUMN: Dictionary = {"#": 0, "=": 1, "-": 2, "B": 3}

@export var tileset_texture: Texture2D
@export var tile_rows: PackedStringArray = []
@export var level_width_px: int = 1280
@export var is_boss_level: bool = false

@onready var player: PlayerController = $Player
@onready var game_over_screen: CanvasLayer = $GameOverScreen
@onready var victory_screen: CanvasLayer = $VictoryScreen

var build_ok: bool = false

func _ready() -> void:
	build_ok = _build_tilemap()
	if not build_ok:
		push_error("LevelController: gagal membangun tilemap/collision (%s)" % scene_file_path)
		return

	if player:
		player.player_died.connect(_on_player_died)
		var cam := player.get_node_or_null("Camera2D") as Camera2D
		if cam:
			cam.limit_right = level_width_px

	var gate := get_node_or_null("Objects/LevelGate")
	if gate and gate.has_signal("gate_reached"):
		gate.connect("gate_reached", _on_level_completed)

	if is_boss_level:
		var boss := get_node_or_null("Enemies/LavaBoss")
		if boss and boss.has_signal("boss_defeated"):
			boss.connect("boss_defeated", _on_boss_defeated)

func _build_tilemap() -> bool:
	if tileset_texture == null:
		push_error("LevelController: tileset_texture kosong, tanah tidak akan muncul (%s)" % scene_file_path)
		return false
	if tile_rows.is_empty():
		push_error("LevelController: tile_rows kosong (%s)" % scene_file_path)
		return false

	var body := StaticBody2D.new()
	body.name = "TileCollision"
	body.collision_layer = WALLS_LAYER
	body.collision_mask = 0
	add_child(body)

	_build_solid_collision(body)
	_build_platform_collision(body)
	if body.get_child_count() == 0:
		push_error("LevelController: 0 collision shape terbentuk (%s)" % scene_file_path)
		body.queue_free()
		return false

	queue_redraw()
	print("LevelController: %d baris tile, %d collision shape (%s)" % [
		tile_rows.size(), body.get_child_count(), scene_file_path])
	return true

func _draw() -> void:
	if tileset_texture == null:
		return
	for y in range(tile_rows.size()):
		var row: String = tile_rows[y]
		for x in range(row.length()):
			var ch: String = row[x]
			if not TILE_COLUMN.has(ch):
				continue
			var col: int = TILE_COLUMN[ch]
			draw_texture_rect_region(
				tileset_texture,
				Rect2(x * TILE, y * TILE, TILE, TILE),
				Rect2(col * TILE, 0, TILE, TILE))

# Rentang kolom [mulai, akhir) berurutan pada satu baris yang karakternya ada di `chars`.
func _runs_in_row(row: String, chars: String) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var start: int = -1
	for x in range(row.length() + 1):
		var hit: bool = x < row.length() and chars.contains(row[x])
		if hit and start < 0:
			start = x
		elif not hit and start >= 0:
			out.append(Vector2i(start, x))
			start = -1
	return out

# Tile padat: gabungkan run yang sama persis pada baris-baris berurutan menjadi satu kotak
# supaya tidak ada sambungan antar-kotak yang bisa menahan pemain.
func _build_solid_collision(body: StaticBody2D) -> void:
	var open: Dictionary = {}  # Vector2i(x0, x1) -> baris awal
	for y in range(tile_rows.size() + 1):
		var runs: Array[Vector2i] = []
		if y < tile_rows.size():
			runs = _runs_in_row(tile_rows[y], SOLID_CHARS)
		for key in open.keys():
			var run: Vector2i = key
			if not runs.has(run):
				var y0: int = open[key]
				_add_box(body, run.x, y0, run.y, y, false)
				open.erase(key)
		for run in runs:
			if not open.has(run):
				open[run] = y

# Platform tipis: one-way, tinggi 6 px di bagian atas tile.
func _build_platform_collision(body: StaticBody2D) -> void:
	for y in range(tile_rows.size()):
		for run in _runs_in_row(tile_rows[y], PLATFORM_CHARS):
			var shape := RectangleShape2D.new()
			var w: float = float((run.y - run.x) * TILE)
			shape.size = Vector2(w, PLATFORM_HEIGHT)
			var cs := CollisionShape2D.new()
			cs.shape = shape
			cs.position = Vector2(run.x * TILE + w * 0.5, y * TILE + PLATFORM_HEIGHT * 0.5)
			cs.one_way_collision = true
			body.add_child(cs)

func _add_box(body: StaticBody2D, x0: int, y0: int, x1: int, y1: int, one_way: bool) -> void:
	var w: float = float((x1 - x0) * TILE)
	var h: float = float((y1 - y0) * TILE)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(w, h)
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = Vector2(x0 * TILE + w * 0.5, y0 * TILE + h * 0.5)
	cs.one_way_collision = one_way
	body.add_child(cs)

func _on_player_died() -> void:
	game_over_screen.call("show_game_over")

func _on_level_completed() -> void:
	GameManager.complete_current_level()
	victory_screen.call("show_victory", false)

func _on_boss_defeated() -> void:
	await get_tree().create_timer(1.0).timeout
	if not is_inside_tree():
		return
	GameManager.complete_current_level()
	victory_screen.call("show_victory", true)
