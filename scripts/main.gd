extends Node3D

const WorldBlockoutScript = preload("res://scripts/world_blockout.gd")

func _ready() -> void:
	var world := Node3D.new()
	world.name = "GorkhaHighlandsBlockout"
	world.set_script(WorldBlockoutScript)
	add_child(world)
	world.build_world()
	print("ROYAL GORKHA BATTLE: Gorkha Highlands greybox loaded.")
