extends Node3D

const WorldBlockoutScript = preload("res://scripts/world_blockout.gd")
const PlayerScene = preload("res://scenes/player.tscn")
const HudScript = preload("res://scripts/game_hud.gd")

var player: CharacterBody3D
var hud: CanvasLayer

func _ready() -> void:
	_setup_world()
	_spawn_player()
	_setup_hud()
	print("ROYAL GORKHA BATTLE: local training prototype initialized.")

func _setup_world() -> void:
	var world := WorldBlockoutScript.new()
	world.name = "GorkhaHighlandsBlockout"
	add_child(world)
	world.build_world()

func _spawn_player() -> void:
	player = PlayerScene.instantiate() as CharacterBody3D
	player.name = "LocalPlayer"
	player.position = Vector3(0, 0.15, 20)
	add_child(player)

func _setup_hud() -> void:
	hud = CanvasLayer.new()
	hud.name = "GameHUD"
	add_child(hud)
	var hud_root := Control.new()
	hud_root.set_script(HudScript)
	hud.add_child(hud_root)
	hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
