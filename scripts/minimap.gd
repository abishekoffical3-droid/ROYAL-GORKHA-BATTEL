extends Control

var tracked_player: Node3D
var safe_zone: Node3D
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
	_draw_grid(area)
	_draw_safe_zone()
	var landmarks := [
		Vector3(-24, 0, -12), Vector3(25, 0, -20), Vector3(-28, 0, 28),
		Vector3(28, 0, 28), Vector3(0, 0, -38)
	]
	for point in landmarks:
		draw_circle(_world_to_map(point), 3.2, Color(0.95, 0.76, 0.32))
	if is_instance_valid(tracked_player):
		draw_circle(_world_to_map(tracked_player.global_position), 5.0, Color(0.35, 1.0, 0.62))
		draw_arc(_world_to_map(tracked_player.global_position), 8.0, 0.0, TAU, 24, Color(0.35, 1.0, 0.62), 1.5)
		var heading := tracked_player.global_rotation.y
		var marker := _world_to_map(tracked_player.global_position)
		draw_line(marker, marker + Vector2(sin(heading), -cos(heading)) * 11.0, Color(0.85, 1.0, 0.92), 2.0)

func _world_to_map(position: Vector3) -> Vector2:
	var half := size * 0.5
	return Vector2(
		half.x + clampf(position.x / map_extent, -1.0, 1.0) * (half.x - 10.0),
		half.y + clampf(position.z / map_extent, -1.0, 1.0) * (half.y - 10.0)
	)

func _draw_grid(area: Rect2) -> void:
	var center := area.size * 0.5
	for fraction in [-0.5, 0.0, 0.5]:
		var x := center.x + area.size.x * fraction
		var z := center.y + area.size.y * fraction
		draw_line(Vector2(x, 4), Vector2(x, area.size.y - 4), Color(0.35, 0.52, 0.52, 0.16), 1.0)
		draw_line(Vector2(4, z), Vector2(area.size.x - 4, z), Color(0.35, 0.52, 0.52, 0.16), 1.0)

func _draw_safe_zone() -> void:
	if not is_instance_valid(safe_zone):
		return
	if not safe_zone is Node3D:
		return
	var zone_center: Vector3 = safe_zone.get("center")
	var radius := float(safe_zone.get("current_radius"))
	var map_radius := radius / map_extent * (minf(size.x, size.y) * 0.5 - 10.0)
	var center_point := _world_to_map(zone_center)
	draw_arc(center_point, maxf(2.0, map_radius), 0.0, TAU, 64, Color(0.22, 0.76, 1.0, 0.85), 1.6)
