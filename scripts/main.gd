extends Node3D

const WorldBlockoutScript = preload("res://scripts/world_blockout.gd")
const PlayerScene = preload("res://scenes/player.tscn")
const HudScript = preload("res://scripts/game_hud.gd")
const SafeZoneScript = preload("res://scripts/safe_zone.gd")
const MatchFlowScript = preload("res://scripts/match_flow.gd")
const LobbyScript = preload("res://scripts/lobby_ui.gd")

var lobby_layer: CanvasLayer
var match_root: Node3D

func _ready() -> void:
	_show_lobby()
	print("ROYAL GORKHA BATTLE: lobby shell initialized.")

func _show_lobby() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	lobby_layer = CanvasLayer.new()
	lobby_layer.name = "LobbyLayer"
	add_child(lobby_layer)
	var lobby := Control.new()
	lobby.set_script(LobbyScript)
	lobby_layer.add_child(lobby)
	lobby.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lobby.connect("start_training_requested", _start_training)

func _start_training(_mode: String) -> void:
	if is_instance_valid(lobby_layer):
		lobby_layer.queue_free()
	match_root = Node3D.new()
	match_root.name = "LocalTrainingMatch"
	add_child(match_root)
	var world := WorldBlockoutScript.new()
	world.name = "GorkhaHighlandsBlockout"
	match_root.add_child(world)
	world.build_world()

	var player := PlayerScene.instantiate() as CharacterBody3D
	player.name = "LocalPlayer"
	player.position = Vector3(0, 0.15, 20)
	player.add_to_group("battle_players")
	match_root.add_child(player)

	var match_flow := MatchFlowScript.new()
	match_flow.name = "MatchFlow"
	match_root.add_child(match_flow)
	match_flow.start_local_training()

	var safe_zone := SafeZoneScript.new()
	safe_zone.name = "SafeZone"
	match_root.add_child(safe_zone)

	var hud_layer := CanvasLayer.new()
	hud_layer.name = "GameHUD"
	match_root.add_child(hud_layer)
	var hud := Control.new()
	hud.set_script(HudScript)
	hud_layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.connect("return_to_lobby_requested", _return_to_lobby)

func _return_to_lobby() -> void:
	if is_instance_valid(match_root):
		match_root.queue_free()
	_show_lobby()
