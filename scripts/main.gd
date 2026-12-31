extends Node3D

const WorldBlockoutScript = preload("res://scripts/world_blockout.gd")
const PlayerScene = preload("res://scenes/player.tscn")
const HudScript = preload("res://scripts/game_hud.gd")
const SafeZoneScript = preload("res://scripts/safe_zone.gd")
const MatchFlowScript = preload("res://scripts/match_flow.gd")

var player: CharacterBody3D
var hud: CanvasLayer
var match_flow: Node
var safe_zone: Node3D

func _ready() -> void:
	_setup_world()
	_spawn_player()
	_setup_match_systems()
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
	player.add_to_group("battle_players")
	add_child(player)

func _setup_match_systems() -> void:
	match_flow = MatchFlowScript.new()
	match_flow.name = "MatchFlow"
	add_child(match_flow)
	match_flow.start_local_training()
	safe_zone = SafeZoneScript.new()
	safe_zone.name = "SafeZone"
	add_child(safe_zone)

func _setup_hud() -> void:
	hud = CanvasLayer.new()
	hud.name = "GameHUD"
	add_child(hud)
	var hud_root := Control.new()
	hud_root.set_script(HudScript)
	hud.add_child(hud_root)
	hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
