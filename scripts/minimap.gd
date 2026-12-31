extends Control

var tracked_player: Node3D
var map_extent := 60.0

func _ready() -> void:
	custom_minimum_size = Vector2(168, 168)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var area := Rect2(Vector2.ZERO, size)
	draw_rect(area, Color(0.025, 0.06, 0.08, 0.86), true)
	draw_rect(area, Color(0.45, 0.75, 0.72, 0.9), false, 2.0)
	var river_start := _world_to_map(Vector3(0, 0, -30))
	var river_end := _world_to_map(Vector3(0, 0, 46))
	draw_line(river_start, river_end, Color(0.12, 0.48, 0.72, 0.95), 5.0)
	var landmarks := [
		Vector3(-24, 0, -12), Vector3(25, 0, -20), Vector3(-28, 0, 28),
		Vector3(28, 0, 28), Vector3(0, 0, -38)
	]
	for point in landmarks:
		draw_circle(_world_to_map(point), 3.2, Color(0.95, 0.76, 0.32))
	if is_instance_valid(tracked_player):
		draw_circle(_world_to_map(tracked_player.global_position), 5.0, Color(0.35, 1.0, 0.62))
		draw_arc(_world_to_map(tracked_player.global_position), 8.0, 0.0, TAU, 24, Color(0.35, 1.0, 0.62), 1.5)

func _world_to_map(position: Vector3) -> Vector2:
	var half := size * 0.5
	return Vector2(
		half.x + clampf(position.x / map_extent, -1.0, 1.0) * (half.x - 10.0),
		half.y + clampf(position.z / map_extent, -1.0, 1.0) * (half.y - 10.0)
	)
