extends Node

const SAVE_PATH := "user://royal_gorkha_progress.cfg"
const XP_PER_LEVEL := 500

var data: ConfigFile

func _ready() -> void:
	data = ConfigFile.new()
	data.load(SAVE_PATH)
	_ensure_defaults()
	_save()

func _ensure_defaults() -> void:
	var defaults := {
		"profile/experience": 0,
		"profile/level": 1,
		"stats/training_sessions": 0,
		"stats/seconds_played": 0,
		"stats/supplies_collected": 0,
		"stats/landmarks_visited": 0,
		"collection/heritage_outfit": true,
		"collection/himalayan_outfit": false,
		"collection/festival_outfit": false,
		"collection/equipped": "heritage_outfit",
		"missions/supplies_5": 0,
		"missions/training_10m": 0,
		"missions/visit_3_landmarks": 0,
		"missions/reward_supplies_claimed": false,
		"missions/reward_training_claimed": false,
		"missions/reward_landmarks_claimed": false
	}
	for path in defaults:
		var parts: PackedStringArray = path.split("/")
		if not data.has_section_key(parts[0], parts[1]):
			data.set_value(parts[0], parts[1], defaults[path])

func _save() -> void:
	data.save(SAVE_PATH)

func get_player_level() -> int:
	return int(data.get_value("profile", "level", 1))

func get_experience() -> int:
	return int(data.get_value("profile", "experience", 0))

func get_progress_summary() -> Dictionary:
	return {
		"level": get_player_level(),
		"experience": get_experience(),
		"next_level_xp": get_player_level() * XP_PER_LEVEL,
		"training_sessions": int(data.get_value("stats", "training_sessions", 0)),
		"seconds_played": int(data.get_value("stats", "seconds_played", 0)),
		"supplies_collected": int(data.get_value("stats", "supplies_collected", 0)),
		"landmarks_visited": int(data.get_value("stats", "landmarks_visited", 0))
	}

func record_training_completed(seconds_played: int) -> void:
	data.set_value("stats", "training_sessions", int(data.get_value("stats", "training_sessions", 0)) + 1)
	data.set_value("stats", "seconds_played", int(data.get_value("stats", "seconds_played", 0)) + maxi(0, seconds_played))
	_add_xp(100 + mini(100, maxi(0, seconds_played) / 6))
	_update_missions()
	_save()

func record_supply_collected() -> void:
	data.set_value("stats", "supplies_collected", int(data.get_value("stats", "supplies_collected", 0)) + 1)
	data.set_value("missions", "supplies_5", int(data.get_value("missions", "supplies_5", 0)) + 1)
	if int(data.get_value("missions", "supplies_5", 0)) >= 5 and not bool(data.get_value("missions", "reward_supplies_claimed", false)):
		_add_xp(75)
		data.set_value("missions", "reward_supplies_claimed", true)
	_update_missions()
	_save()

func record_landmark_visited(landmark_id: String) -> void:
	var visited: Array = data.get_value("exploration", "visited", [])
	if visited.has(landmark_id):
		return
	visited.append(landmark_id)
	data.set_value("exploration", "visited", visited)
	data.set_value("stats", "landmarks_visited", visited.size())
	if visited.size() >= 3 and not bool(data.get_value("missions", "reward_landmarks_claimed", false)):
		_add_xp(100)
		data.set_value("missions", "reward_landmarks_claimed", true)
	_update_missions()
	_save()

func _update_missions() -> void:
	var seconds := int(data.get_value("stats", "seconds_played", 0))
	var landmarks := int(data.get_value("stats", "landmarks_visited", 0))
	data.set_value("missions", "training_10m", mini(600, seconds))
	data.set_value("missions", "visit_3_landmarks", mini(3, landmarks))
	if seconds >= 600 and not bool(data.get_value("missions", "reward_training_claimed", false)):
		_add_xp(100)
		data.set_value("missions", "reward_training_claimed", true)

func get_missions() -> Array[Dictionary]:
	return [
		{"title": "Supply Collector", "description": "Collect 5 supply crates", "progress": mini(5, int(data.get_value("missions", "supplies_5", 0))), "target": 5, "reward": "75 XP"},
		{"title": "Training Routine", "description": "Spend 10 minutes in training", "progress": mini(600, int(data.get_value("missions", "training_10m", 0))), "target": 600, "reward": "100 XP"},
		{"title": "Highland Explorer", "description": "Visit 3 map landmarks", "progress": mini(3, int(data.get_value("missions", "visit_3_landmarks", 0))), "target": 3, "reward": "100 XP"}
	]

func get_mission_status() -> Array[Dictionary]:
	var missions := get_missions()
	var keys := ["supplies_5", "training_10m", "visit_3_landmarks"]
	var claimed_keys := ["reward_supplies_claimed", "reward_training_claimed", "reward_landmarks_claimed"]
	for index in range(missions.size()):
		var mission: Dictionary = missions[index]
		mission["id"] = keys[index]
		mission["claimed"] = bool(data.get_value("missions", claimed_keys[index], false))
		mission["completed"] = int(mission["progress"]) >= int(mission["target"])
		mission["fraction"] = clampf(float(mission["progress"]) / float(mission["target"]), 0.0, 1.0)
		missions[index] = mission
	return missions

func get_total_mission_count() -> int:
	var completed := 0
	for mission in get_mission_status():
		if bool(mission["completed"]):
			completed += 1
	return completed

func get_xp_to_next_level() -> int:
	var remaining := get_experience()
	var level := 1
	while remaining >= level * XP_PER_LEVEL:
		remaining -= level * XP_PER_LEVEL
		level += 1
	return maxi(0, level * XP_PER_LEVEL - remaining)

func get_equipped_cosmetic_label() -> String:
	return str(get_equipped_cosmetic()).replace("_", " ").capitalize()

func _add_xp(amount: int) -> void:
	var xp := get_experience() + maxi(0, amount)
	var level := 1
	var remaining := xp
	while remaining >= level * XP_PER_LEVEL:
		remaining -= level * XP_PER_LEVEL
		level += 1
	data.set_value("profile", "experience", xp)
	data.set_value("profile", "level", level)
	if level >= 2:
		data.set_value("collection", "himalayan_outfit", true)
	if level >= 3:
		data.set_value("collection", "festival_outfit", true)

func get_owned_cosmetics() -> Array[String]:
	var owned: Array[String] = []
	for key in ["heritage_outfit", "himalayan_outfit", "festival_outfit"]:
		if bool(data.get_value("collection", key, false)):
			owned.append(key)
	return owned

func is_cosmetic_owned(key: String) -> bool:
	return bool(data.get_value("collection", key, false))

func equip_cosmetic(key: String) -> bool:
	if not is_cosmetic_owned(key):
		return false
	data.set_value("collection", "equipped", key)
	_save()
	return true

func get_equipped_cosmetic() -> String:
	return str(data.get_value("collection", "equipped", "heritage_outfit"))
