extends Node3D
class_name BattleSafeZone

signal phase_changed(phase_index: int, radius: float, seconds_remaining: float)
signal final_zone_reached(radius: float)

@export var center := Vector3.ZERO
@export var starting_radius := 52.0
@export var final_radius := 10.0
@export var phase_durations: Array[float] = [90.0, 75.0, 60.0, 50.0, 40.0]
@export var outside_damage_per_second: float = 4.0
@export_range(0.1, 5.0, 0.1) var damage_interval := 1.0

var phase_index := 0
var phase_elapsed := 0.0
var current_radius := 52.0
var _damage_accumulator := 0.0
var _ring: MeshInstance3D

func _ready() -> void:
	starting_radius = maxf(0.1, starting_radius)
	final_radius = clampf(final_radius, 0.1, starting_radius)
	damage_interval = maxf(0.1, damage_interval)
	current_radius = starting_radius
	_create_ring()
	phase_changed.emit(phase_index, current_radius, get_seconds_remaining())

func _process(delta: float) -> void:
	if phase_index >= phase_durations.size():
		return
	var remaining_delta := maxf(0.0, delta)
	while remaining_delta > 0.0 and phase_index < phase_durations.size():
		var duration := maxf(0.1, phase_durations[phase_index])
		var time_left := maxf(0.0, duration - phase_elapsed)
		var step := minf(remaining_delta, time_left)
		phase_elapsed += step
		remaining_delta -= step
		var progress := clampf(phase_elapsed / duration, 0.0, 1.0)
		var total_progress := (float(phase_index) + progress) / float(phase_durations.size())
		var next_radius := lerpf(starting_radius, final_radius, total_progress)
		if not is_equal_approx(next_radius, current_radius):
			current_radius = next_radius
			_update_ring()
		if phase_elapsed + 0.0001 >= duration:
			phase_elapsed = 0.0
			phase_index += 1
			if phase_index >= phase_durations.size():
				current_radius = final_radius
				_update_ring()
				final_zone_reached.emit(current_radius)
				phase_changed.emit(phase_index, current_radius, 0.0)
				break
			phase_changed.emit(phase_index, current_radius, get_seconds_remaining())
		if step <= 0.0:
			break
	_damage_accumulator += maxf(0.0, delta)
	while _damage_accumulator >= damage_interval:
		_damage_accumulator -= damage_interval
		_damage_players_outside()

func get_seconds_remaining() -> float:
	if phase_index >= phase_durations.size():
		return 0.0
	return maxf(0.0, maxf(0.1, phase_durations[phase_index]) - phase_elapsed)

func get_status_text() -> String:
	if phase_index >= phase_durations.size():
		return "FINAL ZONE"
	var seconds := int(ceil(get_seconds_remaining()))
	return "ZONE %d  |  %02d:%02d" % [phase_index + 1, seconds / 60, seconds % 60]

func _damage_players_outside() -> void:
	var damage := maxi(1, int(ceil(outside_damage_per_second * damage_interval)))
	for node in get_tree().get_nodes_in_group("battle_players"):
		if not node is Node3D or not node.has_method("apply_damage"):
			continue
		var flat_position: Vector2 = Vector2(node.global_position.x - center.x, node.global_position.z - center.z)
		if flat_position.length() > current_radius:
			node.apply_damage(damage)

func _create_ring() -> void:
	_ring = MeshInstance3D.new()
	_ring.name = "SafeZoneBoundary"
	var torus := TorusMesh.new()
	torus.inner_radius = maxf(0.1, current_radius - 0.12)
	torus.outer_radius = current_radius + 0.12
	_ring.mesh = torus
	_ring.rotation.x = deg_to_rad(90.0)
	_ring.position = center + Vector3(0, 0.12, 0)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.15, 0.72, 1.0, 0.72)
	material.emission_enabled = true
	material.emission = Color(0.08, 0.45, 1.0)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ring.material_override = material
	add_child(_ring)

func _update_ring() -> void:
	if not is_instance_valid(_ring):
		return
	var torus := _ring.mesh as TorusMesh
	if torus == null:
		return
	torus.inner_radius = maxf(0.1, current_radius - 0.12)
	torus.outer_radius = current_radius + 0.12
