extends CharacterBody3D
class_name BattlePlayer

signal eliminated
signal loot_collected(item_name: String, item_type: String, amount: int)
signal vitals_changed(health_value: int, armor_value: int)
signal ammo_changed(magazine: int, reserve: int)
signal movement_state_changed(state_name: String)

@export var walk_speed: float = 5.0
@export var sprint_speed: float = 8.0
@export var jump_velocity: float = 5.0
@export var mouse_sensitivity: float = 0.0025

var health: int = 100
var is_eliminated := false
var is_sprinting := false
var is_jumping := false
var movement_state := "IDLE"
var supplies_collected_this_match := 0
var armor: int = 0
var magazine_ammo: int = 30
var reserve_ammo: int = 90
var weapon_name: String = "KUKRI-AR"
var weapon_damage: int = 24
var fire_interval: float = 0.12
var reload_duration: float = 2.2
var _fire_cooldown := 0.0
var _is_reloading := false
var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))

@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var interaction_area: Area3D = $InteractionArea

func _ready() -> void:
	_ensure_input_actions()
	var config := ConfigFile.new()
	if config.load("user://player_settings.cfg") == OK:
		mouse_sensitivity = float(config.get_value("controls", "sensitivity", mouse_sensitivity))
		var volume := float(config.get_value("audio", "master_volume", 0.8))
		var master_bus := AudioServer.get_bus_index("Master")
		if master_bus >= 0:
			AudioServer.set_bus_volume_linear(master_bus, volume)
	_apply_saved_appearance()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _apply_saved_appearance() -> void:
	# CharacterVisualRig reads the saved character and cosmetic selection itself.
	var visual := get_node_or_null("CharacterVisual") as CharacterVisualRig
	if visual and visual.has_method("refresh_appearance"):
		visual.refresh_appearance()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera_pivot.rotate_x(-event.relative.y * mouse_sensitivity)
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-55), deg_to_rad(45))
	elif event is InputEventScreenDrag:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera_pivot.rotate_x(-event.relative.y * mouse_sensitivity)
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-55), deg_to_rad(45))
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_fire()
	elif event.is_action_pressed("player_reload"):
		_reload()
	elif event.is_action_pressed("player_interact"):
		_try_pickup()

func _physics_process(delta: float) -> void:
	if is_eliminated:
		velocity = Vector3.ZERO
		return
	_fire_cooldown = maxf(0.0, _fire_cooldown - delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("player_jump"):
		velocity.y = jump_velocity
	var input_vector := Input.get_vector("player_left", "player_right", "player_forward", "player_back")
	var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
	is_sprinting = Input.is_action_pressed("player_sprint") and direction.length() > 0.01
	is_jumping = not is_on_floor()
	var speed := sprint_speed if is_sprinting else walk_speed
	if direction.length() > 0.01:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed * 6.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed * 6.0 * delta)
	move_and_slide()
	var next_state := "AIRBORNE" if not is_on_floor() else ("SPRINT" if is_sprinting else ("RUN" if direction.length() > 0.01 else "IDLE"))
	if next_state != movement_state:
		movement_state = next_state
		movement_state_changed.emit(movement_state)

func _fire() -> void:
	if is_eliminated or _is_reloading or _fire_cooldown > 0.0 or magazine_ammo <= 0:
		return
	magazine_ammo -= 1
	ammo_changed.emit(magazine_ammo, reserve_ammo)
	_fire_cooldown = fire_interval
	var origin := camera.global_position
	var target := origin + (-camera.global_transform.basis.z * 120.0)
	var query := PhysicsRayQueryParameters3D.create(origin, target)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var collider: Object = hit.get("collider")
		if collider != null and collider.has_method("take_damage"):
			collider.call("take_damage", weapon_damage)

func _reload() -> void:
	if is_eliminated or _is_reloading or magazine_ammo >= 30 or reserve_ammo <= 0:
		return
	_is_reloading = true
	await get_tree().create_timer(reload_duration).timeout
	var loaded := mini(30 - magazine_ammo, reserve_ammo)
	magazine_ammo += loaded
	reserve_ammo -= loaded
	_is_reloading = false
	ammo_changed.emit(magazine_ammo, reserve_ammo)

func _try_pickup() -> void:
	if is_eliminated:
		return
	for area in interaction_area.get_overlapping_areas():
		if area.has_method("collect") and area.collect(self):
			return

func collect_loot(item_name: String, item_type: String, amount: int) -> bool:
	if is_eliminated:
		return false
	var value := maxi(0, amount)
	match item_type:
		"ammo":
			if value == 0 or reserve_ammo >= 240:
				return false
			var before := reserve_ammo
			add_ammo(value)
			if reserve_ammo == before:
				return false
			ammo_changed.emit(magazine_ammo, reserve_ammo)
		"armor":
			if value == 0 or armor >= 100:
				return false
			armor = mini(100, armor + value)
		"medkit":
			if value == 0 or health >= 100:
				return false
			health = mini(100, health + value)
		_:
			return false
	supplies_collected_this_match += 1
	LocalProgression.record_supply_collected()
	vitals_changed.emit(health, armor)
	loot_collected.emit(item_name, item_type, value)
	return true

func apply_damage(amount: int) -> void:
	if is_eliminated:
		return
	var remaining := maxi(0, amount)
	var absorbed := mini(armor, remaining)
	armor -= absorbed
	remaining -= absorbed
	health = maxi(0, health - remaining)
	vitals_changed.emit(health, armor)
	if health == 0:
		is_eliminated = true
		movement_state = "ELIMINATED"
		movement_state_changed.emit(movement_state)
		velocity = Vector3.ZERO
		eliminated.emit()

func add_ammo(amount: int) -> void:
	reserve_ammo = mini(240, reserve_ammo + maxi(0, amount))

func _ensure_input_actions() -> void:
	_add_key_action("player_forward", KEY_W)
	_add_key_action("player_back", KEY_S)
	_add_key_action("player_left", KEY_A)
	_add_key_action("player_right", KEY_D)
	_add_key_action("player_sprint", KEY_SHIFT)
	_add_key_action("player_jump", KEY_SPACE)
	_add_key_action("player_reload", KEY_R)
	_add_key_action("player_interact", KEY_E)

func _add_key_action(action_name: String, keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	InputMap.action_add_event(action_name, event)
