extends Node3D
class_name CharacterVisualRig

var _left_arm: Node3D
var _right_arm: Node3D
var _left_leg: Node3D
var _right_leg: Node3D
var _torso: Node3D
var _time := 0.0
var _base_y := 0.0

func _ready() -> void:
	_build_character()

func _process(delta: float) -> void:
	_time += delta
	var actor := get_parent() as CharacterBody3D
	var horizontal_speed := 0.0
	if actor:
		horizontal_speed = Vector2(actor.velocity.x, actor.velocity.z).length()
	var movement := clampf(horizontal_speed / 5.0, 0.0, 1.0)
	var sprinting := actor != null and bool(actor.get("is_sprinting"))
	var eliminated := actor != null and bool(actor.get("is_eliminated"))
	var airborne := actor != null and not actor.is_on_floor()
	var cadence := 8.0 if sprinting else 5.5
	var stride := sin(_time * cadence) * movement * (0.92 if sprinting else 0.62)
	var arm_target := stride
	var leg_target := -stride
	if airborne:
		arm_target = -0.55
		leg_target = 0.35
	if eliminated:
		arm_target = 0.0
		leg_target = 0.0
	_left_arm.rotation.x = lerpf(_left_arm.rotation.x, arm_target, delta * 9.0)
	_right_arm.rotation.x = lerpf(_right_arm.rotation.x, -arm_target, delta * 9.0)
	_left_leg.rotation.x = lerpf(_left_leg.rotation.x, leg_target, delta * 9.0)
	_right_leg.rotation.x = lerpf(_right_leg.rotation.x, -leg_target, delta * 9.0)
	var bounce := absf(sin(_time * cadence * 2.0)) * movement * (0.055 if sprinting else 0.035)
	if airborne:
		bounce = 0.0
	_torso.position.y = lerpf(_torso.position.y, _base_y + bounce, delta * 12.0)
	_torso.rotation.z = lerpf(_torso.rotation.z, -0.08 if sprinting else 0.0, delta * 7.0)

func _build_character() -> void:
	var config := ConfigFile.new()
	var character_index := 0
	if config.load("user://player_settings.cfg") == OK:
		character_index = clampi(int(config.get_value("profile", "character_index", 0)), 0, 2)
	var skin_colors := [Color(0.68, 0.43, 0.30), Color(0.55, 0.34, 0.25), Color(0.76, 0.55, 0.40)]
	var outfit_colors := [Color(0.18, 0.38, 0.29), Color(0.24, 0.34, 0.52), Color(0.52, 0.24, 0.19)]
	var accent_colors := [Color(0.78, 0.58, 0.30), Color(0.72, 0.78, 0.88), Color(0.88, 0.66, 0.38)]
	var outfit := outfit_colors[character_index]
	var accent := accent_colors[character_index]
	var skin := skin_colors[character_index]
	var cosmetic_key := LocalProgression.get_equipped_cosmetic()
	if cosmetic_key == "himalayan_outfit":
		outfit = outfit.lerp(Color(0.22, 0.39, 0.58), 0.55)
	elif cosmetic_key == "festival_outfit":
		outfit = outfit.lerp(Color(0.66, 0.34, 0.22), 0.55)

	var skin_material := _material(skin)
	var cloth_material := _material(outfit)
	var dark_material := _material(Color(0.12, 0.16, 0.15))
	var accent_material := _material(accent)
	var hair_material := _material(Color(0.10, 0.085, 0.07))
	var boot_material := _material(Color(0.18, 0.14, 0.11))

	_torso = Node3D.new()
	_torso.name = "Torso"
	_torso.position.y = 1.0
	add_child(_torso)
	_base_y = _torso.position.y
	_part(_torso, _capsule(0.32, 0.82), cloth_material, Vector3(0, 0.12, 0))
	_part(_torso, _box(Vector3(0.66, 0.46, 0.10)), dark_material, Vector3(0, 0.10, -0.25))
	_part(_torso, _box(Vector3(0.12, 0.42, 0.12)), accent_material, Vector3(0, 0.12, -0.315))
	_part(_torso, _box(Vector3(0.70, 0.09, 0.40)), accent_material, Vector3(0, -0.25, 0))
	_part(_torso, _box(Vector3(0.18, 0.18, 0.08)), accent_material, Vector3(0, -0.25, -0.24))

	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0, 1.78, 0)
	add_child(head)
	_part(head, _sphere(0.27), skin_material, Vector3.ZERO)
	_part(head, _sphere(0.285), hair_material, Vector3(0, 0.105, 0.015), Vector3(1.0, 0.58, 1.0))
	_part(head, _box(Vector3(0.12, 0.08, 0.08)), skin_material, Vector3(0, -0.04, -0.255))
	_part(head, _box(Vector3(0.58, 0.10, 0.58)), accent_material, Vector3(0, 0.30, 0))

	var backpack := Node3D.new()
	backpack.name = "Backpack"
	backpack.position = Vector3(0, 1.12, 0.30)
	add_child(backpack)
	_part(backpack, _box(Vector3(0.48, 0.62, 0.24)), dark_material, Vector3(0, 0, 0))
	_part(backpack, _box(Vector3(0.34, 0.20, 0.08)), accent_material, Vector3(0, -0.04, 0.15))

	_left_arm = _make_limb("LeftArm", Vector3(-0.39, 1.42, 0), skin_material, cloth_material, boot_material, true)
	_right_arm = _make_limb("RightArm", Vector3(0.39, 1.42, 0), skin_material, cloth_material, boot_material, true)
	_left_leg = _make_limb("LeftLeg", Vector3(-0.17, 0.72, 0), skin_material, dark_material, boot_material, false)
	_right_leg = _make_limb("RightLeg", Vector3(0.17, 0.72, 0), skin_material, dark_material, boot_material, false)

func _make_limb(limb_name: String, location: Vector3, skin: StandardMaterial3D, cloth: StandardMaterial3D, boots: StandardMaterial3D, is_arm: bool) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = limb_name
	pivot.position = location
	add_child(pivot)
	var limb_length := 0.56 if is_arm else 0.62
	var width := 0.16 if is_arm else 0.19
	_part(pivot, _capsule(width, limb_length), cloth if is_arm else _material(Color(0.16, 0.20, 0.19)), Vector3(0, -limb_length * 0.43, 0))
	if is_arm:
		_part(pivot, _sphere(0.12), skin, Vector3(0, -limb_length * 0.94, 0))
	else:
		_part(pivot, _box(Vector3(0.24, 0.16, 0.38)), boots, Vector3(0, -0.68, -0.07))
	return pivot

func _part(parent: Node3D, mesh: PrimitiveMesh, material: StandardMaterial3D, location: Vector3, part_scale: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = location
	instance.scale = part_scale
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(instance)
	return instance

func _capsule(radius: float, height: float) -> CapsuleMesh:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	return mesh

func _sphere(radius: float) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	return mesh

func _box(size: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh

func _material(tint: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.88
	return material
