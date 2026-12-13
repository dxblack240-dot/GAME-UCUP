extends Node2D

@export var tileset_texture: Texture2D
@export var tile_rows: PackedStringArray = []
@export var level_width_px: int = 1280
@export var is_boss_level: bool = false

@onready var tile_map_layer: TileMapLayer = $TileMapLayer
@onready var player: PlayerController = $Player
@onready var game_over_screen: CanvasLayer = $GameOverScreen
@onready var victory_screen: CanvasLayer = $VictoryScreen

func _ready() -> void:
	_build_tilemap()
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

func _build_tilemap() -> void:
	if not tile_map_layer or not tileset_texture:
		return

	var ts := TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 2)
	ts.set_physics_layer_collision_mask(0, 0)

	var atlas := TileSetAtlasSource.new()
	atlas.texture = tileset_texture
	atlas.texture_region_size = Vector2i(16, 16)
	ts.add_source(atlas, 0)

	var full_poly := PackedVector2Array([
		Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)
	])
	var plat_poly := PackedVector2Array([
		Vector2(-8, -8), Vector2(8, -8), Vector2(8, -2), Vector2(-8, -2)
	])

	for coord: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(3, 0)]:
		atlas.create_tile(coord)
		var td: TileData = atlas.get_tile_data(coord, 0)
		td.add_collision_polygon(0)
		td.set_collision_polygon_points(0, 0, full_poly)

	atlas.create_tile(Vector2i(2, 0))
	var plat_td: TileData = atlas.get_tile_data(Vector2i(2, 0), 0)
	plat_td.add_collision_polygon(0)
	plat_td.set_collision_polygon_points(0, 0, plat_poly)
	plat_td.set_collision_polygon_one_way(0, 0, true)

	tile_map_layer.tile_set = ts

	for y in range(tile_rows.size()):
		var row: String = tile_rows[y]
		for x in range(row.length()):
			var ch: String = row[x]
			match ch:
				"#":
					tile_map_layer.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))
				"=":
					tile_map_layer.set_cell(Vector2i(x, y), 0, Vector2i(1, 0))
				"-":
					tile_map_layer.set_cell(Vector2i(x, y), 0, Vector2i(2, 0))
				"B":
					tile_map_layer.set_cell(Vector2i(x, y), 0, Vector2i(3, 0))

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
