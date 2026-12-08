extends Camera2D

@export var camera_smoothing_speed: float = 25.0

var shake_amount: float = 0.0
@onready var timer: Timer = $Timer

func _ready() -> void:
	# The camera is a child of the player. Let Camera2D follow that parent
	# naturally, while its limits keep the view inside the level bounds.
	position = Vector2.ZERO
	offset = Vector2.ZERO
	position_smoothing_enabled = true
	position_smoothing_speed = camera_smoothing_speed
	limit_smoothed = false
	_apply_level_limits()
	make_current()
	reset_smoothing()
	randomize()

func _apply_level_limits() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return

	var tile_map := scene.get_node_or_null("play/TileMap") as TileMap
	if tile_map == null or tile_map.tile_set == null:
		push_warning("CameraFollow: could not find play/TileMap to calculate camera limits.")
		return

	var used_rect: Rect2i = tile_map.get_used_rect()
	if used_rect.size == Vector2i.ZERO:
		return

	var half_tile := Vector2(tile_map.tile_set.tile_size) * 0.5
	var first_cell := used_rect.position
	var last_cell := used_rect.position + used_rect.size - Vector2i.ONE

	var top_left_local := tile_map.map_to_local(first_cell) - half_tile
	var bottom_right_local := tile_map.map_to_local(last_cell) + half_tile
	var top_left_world := tile_map.to_global(top_left_local)
	var bottom_right_world := tile_map.to_global(bottom_right_local)

	# Camera limits are expressed in world/canvas pixels. The TileMap's
	# transform already includes the level's 2.4x scale.
	limit_left = floori(top_left_world.x)
	limit_top = floori(top_left_world.y)
	limit_right = ceili(bottom_right_world.x)
	limit_bottom = ceili(bottom_right_world.y)

func _process(_delta: float) -> void:
	if shake_amount > 0.0:
		offset = Vector2(
			randf_range(-shake_amount, shake_amount),
			randf_range(-shake_amount, shake_amount)
		)
	else:
		offset = Vector2.ZERO

func shake(time: float, amount: float) -> void:
	shake_amount = maxf(amount, 0.0)
	timer.start(maxf(time, 0.0))

func _on_Timer_timeout() -> void:
	shake_amount = 0.0
	offset = Vector2.ZERO
