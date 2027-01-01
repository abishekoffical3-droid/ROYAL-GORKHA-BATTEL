extends Node3D
class_name WorldBlockout

const LootPickupScript = preload("res://scripts/loot_pickup.gd")
const LandmarkTriggerScript = preload("res://scripts/landmark_trigger.gd")

func build_world() -> void:
	_add_box("BaseTerrain", Vector3(0, -0.6, 0), Vector3(120, 1.2, 120), Color(0.22, 0.34, 0.24))
	_add_box("NorthRidge", Vector3(0, 5.0, -48), Vector3(120, 10, 24), Color(0.28, 0.31, 0.30))
	_add_box("EastRidge", Vector3(48, 4.0, 0), Vector3(24, 8, 120), Color(0.27, 0.30, 0.29))
	_add_box("WestRidge", Vector3(-48, 3.5, 0), Vector3(24, 7, 120), Color(0.27, 0.30, 0.29))
	_add_landmark("Valley Market", Vector3(-24, 0, -12), Color(0.55, 0.39, 0.24), 5)
	_add_landmark("Terrace Fields", Vector3(25, 0, -20), Color(0.35, 0.48, 0.25), 4)
	_add_landmark("Pinewatch", Vector3(-28, 0, 28), Color(0.18, 0.34, 0.22), 6)
	_add_landmark("Ridge Camp", Vector3(28, 0, 28), Color(0.45, 0.40, 0.31), 5)
	_add_landmark("Gorkha Citadel", Vector3(0, 0, -38), Color(0.48, 0.43, 0.36), 8)
	_add_box("River", Vector3(0, -0.02, 8), Vector3(9, 0.12, 76), Color(0.10, 0.34, 0.52), false)
	_add_box("Stonebridge", Vector3(0, 0.35, 8), Vector3(13, 0.7, 5), Color(0.52, 0.50, 0.43))
	_add_pickup("Ammo Cache", "ammo", 30, Vector3(4, 0.6, 18), Color(0.88, 0.68, 0.20))
	_add_pickup("Armor Plate", "armor", 25, Vector3(-5, 0.6, 16), Color(0.22, 0.55, 0.88))
	_add_pickup("Field Med Kit", "medkit", 35, Vector3(8, 0.6, 24), Color(0.22, 0.78, 0.42))
	_add_pickup("Market Ammo Box", "ammo", 24, Vector3(-31, 0.6, -14), Color(0.88, 0.68, 0.20))
	_add_pickup("Pinewatch Armor", "armor", 20, Vector3(-31, 0.6, 32), Color(0.22, 0.55, 0.88))
	_add_pickup("Citadel Med Kit", "medkit", 25, Vector3(5, 0.6, -35), Color(0.22, 0.78, 0.42))
	_add_pickup("Terrace Ammo Cache", "ammo", 30, Vector3(30, 0.6, -23), Color(0.88, 0.68, 0.20))
	_add_pickup("Ridge Armor Plate", "armor", 25, Vector3(32, 0.6, 32), Color(0.22, 0.55, 0.88))
	_add_pickup("Bridge Supply Pack", "ammo", 18, Vector3(-3, 0.6, 11), Color(0.88, 0.68, 0.20))
	_add_scenery()
	_add_box("MarketRoad", Vector3(-20, 0.025, -17), Vector3(24, 0.08, 3.2), Color(0.34, 0.31, 0.26), false)
	_add_box("CitadelTrail", Vector3(0, 0.03, -30), Vector3(3.0, 0.08, 20), Color(0.38, 0.34, 0.28), false)
	_add_box("RiverPathWest", Vector3(-8, 0.025, 8), Vector3(12, 0.08, 2.2), Color(0.37, 0.33, 0.27), false)
	_add_box("RiverPathEast", Vector3(8, 0.025, 8), Vector3(12, 0.08, 2.2), Color(0.37, 0.33, 0.27), false)
	_add_box("CitadelCourtyard", Vector3(0, 0.035, -39), Vector3(19, 0.08, 14), Color(0.42, 0.39, 0.34), false)
	_add_box("TerraceFootpath", Vector3(25, 0.035, -13), Vector3(2.5, 0.08, 15), Color(0.38, 0.34, 0.27), false)

func _add_scenery() -> void:
	var tree_positions := [
		Vector3(-42, 0, -30), Vector3(-38, 0, -18), Vector3(-44, 0, 2),
		Vector3(-40, 0, 18), Vector3(-35, 0, 40), Vector3(-18, 0, 42),
		Vector3(18, 0, 42), Vector3(38, 0, 34), Vector3(42, 0, 14),
		Vector3(40, 0, -12), Vector3(36, 0, -36), Vector3(12, 0, -46),
		Vector3(-12, 0, -46), Vector3(-30, 0, -42), Vector3(12, 0, 32)
	]
	for i in range(tree_positions.size()):
		_add_pine_tree("Pine_%02d" % i, tree_positions[i], 3.2 + float(i % 3) * 0.45)
	_add_house("MarketHouse_A", Vector3(-29, 0, -10), Color(0.62, 0.48, 0.34))
	_add_house("MarketHouse_B", Vector3(-18, 0, -15), Color(0.55, 0.42, 0.31))
	_add_house("MarketHouse_C", Vector3(-25, 0, -24), Color(0.67, 0.54, 0.39))
	_add_lamp_post("MarketLamp_A", Vector3(-34, 0, -17))
	_add_lamp_post("MarketLamp_B", Vector3(-14, 0, -20))
	_add_lamp_post("BridgeLamp_A", Vector3(-8, 0, 8))
	_add_lamp_post("BridgeLamp_B", Vector3(8, 0, 8))
	_add_rock_cluster(Vector3(-38, 0, 28))
	_add_rock_cluster(Vector3(36, 0, -30))
	_add_rock_cluster(Vector3(14, 0, 38))
	for i in range(5):
		var terrace := MeshInstance3D.new()
		terrace.name = "TerraceWall_%02d" % i
		terrace.position = Vector3(20.0 + float(i) * 3.0, 0.08, -29.0 + float(i) * 4.0)
		var mesh := BoxMesh.new()
		mesh.size = Vector3(18, 0.16, 1.0)
		terrace.mesh = mesh
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.39, 0.47, 0.25)
		terrace.material_override = material
		add_child(terrace)

func _add_pine_tree(tree_name: String, location: Vector3, tree_height: float) -> void:
	var tree := Node3D.new()
	tree.name = tree_name
	tree.position = location
	add_child(tree)
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.18
	trunk_mesh.bottom_radius = 0.28
	trunk_mesh.height = tree_height * 0.42
	trunk.mesh = trunk_mesh
	trunk.position.y = tree_height * 0.21
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.30, 0.20, 0.13)
	trunk.material_override = bark
	tree.add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := ConeMesh.new()
	crown_mesh.bottom_radius = tree_height * 0.32
	crown_mesh.height = tree_height * 0.8
	crown.mesh = crown_mesh
	crown.position.y = tree_height * 0.72
	var leaves := StandardMaterial3D.new()
	leaves.albedo_color = Color(0.12, 0.29, 0.20)
	leaves.roughness = 1.0
	crown.material_override = leaves
	tree.add_child(crown)

func _add_house(house_name: String, location: Vector3, wall_color: Color) -> void:
	var house := StaticBody3D.new()
	house.name = house_name
	house.position = location
	add_child(house)
	var walls := MeshInstance3D.new()
	var wall_mesh := BoxMesh.new()
	wall_mesh.size = Vector3(6.0, 3.2, 5.0)
	walls.mesh = wall_mesh
	walls.position.y = 1.6
	var walls_material := StandardMaterial3D.new()
	walls_material.albedo_color = wall_color
	walls.material_override = walls_material
	house.add_child(walls)
	var roof := MeshInstance3D.new()
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(6.8, 0.35, 5.8)
	roof.mesh = roof_mesh
	roof.position = Vector3(0, 3.35, 0)
	roof.rotation.z = deg_to_rad(-5.0)
	var roof_material := StandardMaterial3D.new()
	roof_material.albedo_color = Color(0.25, 0.20, 0.17)
	roof.material_override = roof_material
	house.add_child(roof)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = wall_mesh.size
	collision.shape = shape
	collision.position.y = 1.6
	house.add_child(collision)
	var door := MeshInstance3D.new()
	var door_mesh := BoxMesh.new()
	door_mesh.size = Vector3(1.0, 2.25, 0.12)
	door.mesh = door_mesh
	door.position = Vector3(0, 1.12, -2.56)
	var door_material := StandardMaterial3D.new()
	door_material.albedo_color = Color(0.22, 0.15, 0.10)
	door.material_override = door_material
	house.add_child(door)
	for side in [-1.0, 1.0]:
		var window_frame := MeshInstance3D.new()
		var frame_mesh := BoxMesh.new()
		frame_mesh.size = Vector3(1.25, 1.0, 0.14)
		window_frame.mesh = frame_mesh
		window_frame.position = Vector3(side * 1.85, 1.9, -2.58)
		var frame_material := StandardMaterial3D.new()
		frame_material.albedo_color = Color(0.18, 0.15, 0.12)
		window_frame.material_override = frame_material
		house.add_child(window_frame)
		var window_glass := MeshInstance3D.new()
		var glass_mesh := BoxMesh.new()
		glass_mesh.size = Vector3(0.94, 0.72, 0.05)
		window_glass.mesh = glass_mesh
		window_glass.position = Vector3(side * 1.85, 1.9, -2.66)
		var glass_material := StandardMaterial3D.new()
		glass_material.albedo_color = Color(0.22, 0.39, 0.43)
		glass_material.roughness = 0.35
		window_glass.material_override = glass_material
		house.add_child(window_glass)
	var eave := MeshInstance3D.new()
	var eave_mesh := BoxMesh.new()
	eave_mesh.size = Vector3(7.0, 0.18, 6.0)
	eave.mesh = eave_mesh
	eave.position = Vector3(0, 3.05, 0)
	var eave_material := StandardMaterial3D.new()
	eave_material.albedo_color = Color(0.31, 0.24, 0.18)
	eave.material_override = eave_material
	house.add_child(eave)

func _add_lamp_post(lamp_name: String, location: Vector3) -> void:
	var lamp := Node3D.new()
	lamp.name = lamp_name
	lamp.position = location
	add_child(lamp)
	var post := MeshInstance3D.new()
	var post_mesh := CylinderMesh.new()
	post_mesh.top_radius = 0.07
	post_mesh.bottom_radius = 0.10
	post_mesh.height = 2.8
	post.mesh = post_mesh
	post.position.y = 1.4
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.16, 0.18, 0.17)
	post.material_override = metal
	lamp.add_child(post)
	var lantern := MeshInstance3D.new()
	var lantern_mesh := BoxMesh.new()
	lantern_mesh.size = Vector3(0.38, 0.32, 0.38)
	lantern.mesh = lantern_mesh
	lantern.position.y = 2.92
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(0.88, 0.68, 0.35)
	glow.emission_enabled = true
	glow.emission = Color(0.45, 0.25, 0.08)
	lantern.material_override = glow
	lamp.add_child(lantern)

func _add_rock_cluster(location: Vector3) -> void:
	for i in range(4):
		var rock := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 0.8 + float(i % 2) * 0.25
		mesh.height = mesh.radius * 1.3
		rock.mesh = mesh
		rock.position = location + Vector3(float(i) * 0.8 - 1.2, 0.35, float(i % 2) * 0.7)
		rock.scale = Vector3(1.2, 0.75, 0.9)
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.32 + float(i) * 0.025, 0.33, 0.31)
		material.roughness = 1.0
		rock.material_override = material
		add_child(rock)

func _add_pickup(item_name: String, item_type: String, amount: int, location: Vector3, tint: Color) -> void:
	var pickup := Area3D.new()
	pickup.name = item_name.replace(" ", "")
	pickup.position = location
	pickup.set_script(LootPickupScript)
	pickup.set("item_name", item_name)
	pickup.set("item_type", item_type)
	pickup.set("amount", amount)
	add_child(pickup)
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.65, 0.65, 0.65)
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.emission_enabled = true
	material.emission = tint * 0.25
	mesh_instance.material_override = material
	pickup.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 2.0
	collision.shape = shape
	pickup.add_child(collision)
	var marker := Label3D.new()
	marker.text = item_name
	marker.position.y = 1.0
	marker.font_size = 32
	marker.outline_size = 6
	marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	pickup.add_child(marker)

func _add_landmark(label_text: String, center: Vector3, tint: Color, height: float) -> void:
	var body := StaticBody3D.new()
	body.name = label_text.replace(" ", "")
	body.position = center
	add_child(body)
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(13, height, 13)
	mesh_instance.mesh = mesh
	mesh_instance.position.y = height * 0.5
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = mesh.size
	collision.shape = shape
	collision.position.y = height * 0.5
	body.add_child(collision)
	var marker := Label3D.new()
	marker.text = label_text
	marker.position = Vector3(0, height + 2.0, 0)
	marker.font_size = 48
	marker.outline_size = 8
	marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	body.add_child(marker)
	var trigger := Area3D.new()
	trigger.name = "DiscoveryTrigger"
	trigger.set_script(LandmarkTriggerScript)
	trigger.set("landmark_id", label_text.to_snake_case())
	trigger.position.y = 1.0
	trigger.collision_layer = 0
	trigger.collision_mask = 1
	var trigger_shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 9.0
	trigger_shape.shape = sphere
	trigger.add_child(trigger_shape)
	body.add_child(trigger)

func _add_box(box_name: String, center: Vector3, dimensions: Vector3, tint: Color, solid: bool = true) -> void:
	var parent: Node3D = StaticBody3D.new() if solid else Node3D.new()
	parent.name = box_name
	parent.position = center
	add_child(parent)
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)
	if solid:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = dimensions
		collision.shape = shape
		parent.add_child(collision)
