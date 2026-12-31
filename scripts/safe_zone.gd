extends Node3D
class_name BattleSafeZone

signal phase_changed(phase_index: int, radius: float, seconds_remaining: float)

@export var center := Vector3.ZERO
@export var starting_radius := 52.0
@export var final_radius := 10.0
@export var phase_durations: Array[float] = [90.0, 75.0, 60.0, 50.0, 40.0]
@export var outside_damage_per_second: float = 4.0

var phase_index := 0
var phase_elapsed := 0.0
var current_radius := 52.0
var _damage_accumulator := 0.0
var _ring: MeshInstance3D

func _ready() -> void:
	current_radius = starting_radius
	_create_ring()

func _process(delta: float) -> void:
	if phase_index >= phase_durations.size():
		return
	phase_elapsed += delta
	var duration: float = phase_durations[phase_index]
	var progress := clampf(phase_elapsed / duration, 0.0, 1.0)
	var next_radius := lerpf(starting_radius, final_radius, float(phase_index + progress) / float(phase_durations.size()))
	if not is_equal_approx(next_radius, current_radius):
		current_radius = next_radius
		_update_ring()
	_damage_accumulator += delta
	if _damage_accumulator >= 1.0:
		_damage_accumulator = 0.0
		_damage_players_outside()
	if phase_elapsed >= duration:
		phase_elapsed = 0.0
		phase_index += 1
		phase_changed.emit(phase_index, current_radius, get_seconds_remaining())

func get_seconds_remaining() -> float:
	if phase_index >= phase_durations.size():
		return 0.0
	return maxf(0.0, phase_durations[phase_index] - phase_elapsed)

func get_status_text() -> String:
	if phase_index >= phase_durations.size():
		return "FINAL ZONE"
	return "ZONE %d  |  %02d:%02d" % [phase_index + 1, int(get_seconds_remaining()) / 60, int(get_seconds_remaining()) % 60]

func _damage_players_outside() -> void:
	for node in get_tree().get_nodes_in_group("battle_players"):
		if not node is Node3D or not node.has_method("apply_damage"):
			continue
		var flat_position: Vector2 = Vector2(node.global_position.x - center.x, node.global_position.z - center.z)
		if flat_position.length() > current_radius:
			node.apply_damage(int(ceil(outside_damage_per_second)))

func _create_ring() -> void:
	_ring = MeshInstance3D.new()
	_ring.name = "SafeZoneBoundary"
	var torus := TorusMesh.new()
	torus.inner_radius = current_radius - 0.12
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
	var torus := _ring.mesh as TorusMesh
	torus.inner_radius = maxf(0.1, current_radius - 0.12)
	torus.outer_radius = current_radius + 0.12
