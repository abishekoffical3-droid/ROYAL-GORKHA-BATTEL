extends Node3D
class_name WorldBlockout

# Lightweight greybox environment for the first Gorkha Highlands layout.
# All geometry is generated from primitive meshes so no paid assets are needed.

func build_world() -> void:
	_add_box("BaseTerrain", Vector3(0, -0.6, 0), Vector3(120, 1.2, 120), Color(0.22, 0.34, 0.24))
	_add_box("NorthRidge", Vector3(0, 5.0, -48), Vector3(120, 10, 24), Color(0.28, 0.31, 0.30))
	_add_box("EastRidge", Vector3(48, 4.0, 0), Vector3(24, 8, 120), Color(0.27, 0.30, 0.29))
	_add_box("WestRidge", Vector3(-48, 3.5, 0), Vector3(24, 7, 120), Color(0.27, 0.30, 0.29))

	# Central valley and readable named points of interest.
	_add_landmark("Valley Market", Vector3(-24, 0, -12), Color(0.55, 0.39, 0.24), 5)
	_add_landmark("Terrace Fields", Vector3(25, 0, -20), Color(0.35, 0.48, 0.25), 4)
	_add_landmark("Pinewatch", Vector3(-28, 0, 28), Color(0.18, 0.34, 0.22), 6)
	_add_landmark("Ridge Camp", Vector3(28, 0, 28), Color(0.45, 0.40, 0.31), 5)
	_add_landmark("Gorkha Citadel", Vector3(0, 0, -38), Color(0.48, 0.43, 0.36), 8)

	# River strip and bridge are visual greybox elements with collision.
	_add_box("River", Vector3(0, -0.02, 8), Vector3(9, 0.12, 76), Color(0.10, 0.34, 0.52), false)
	_add_box("Stonebridge", Vector3(0, 0.35, 8), Vector3(13, 0.7, 5), Color(0.52, 0.50, 0.43))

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

func _add_box(box_name: String, center: Vector3, dimensions: Vector3, tint: Color, solid: bool = true) -> void:
	var parent: Node3D
	if solid:
		parent = StaticBody3D.new()
	else:
		parent = Node3D.new()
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
