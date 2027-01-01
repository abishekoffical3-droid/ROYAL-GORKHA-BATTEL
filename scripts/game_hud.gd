extends Control

signal return_to_lobby_requested

var match_seconds := 0.0
var paused := false
var timer_label: Label
var zone_label: Label
var health_bar: ProgressBar
var armor_label: Label
var ammo_label: Label
var supplies_label: Label
var notification_label: Label
var _notification_time := 0.0
var pause_panel: PanelContainer
var local_player: Node
var safe_zone: Node
var match_flow: Node
var profile_label: Label
var results_panel: PanelContainer
var results_text: Label
var results_heading: Label
var mission_panel: PanelContainer
var mission_text: Label
var mission_refresh_time := 0.0
var session_recorded := false
const MinimapScript = preload("res://scripts/minimap.gd")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	local_player = get_parent().get_parent().get_node_or_null("LocalPlayer")
	safe_zone = get_parent().get_parent().get_node_or_null("SafeZone")
	match_flow = get_parent().get_parent().get_node_or_null("MatchFlow")
	_build_hud()
	if is_instance_valid(local_player) and local_player.has_signal("eliminated"):
		local_player.eliminated.connect(_on_player_eliminated)
	if is_instance_valid(local_player) and local_player.has_signal("loot_collected"):
		local_player.loot_collected.connect(_on_loot_collected)
	set_process(true)

func _process(delta: float) -> void:
	mission_refresh_time += delta
	if mission_refresh_time >= 1.0:
		mission_refresh_time = 0.0
		_refresh_missions()
	if _notification_time > 0.0:
		_notification_time = maxf(0.0, _notification_time - delta)
		if _notification_time == 0.0 and is_instance_valid(notification_label):
			notification_label.text = ""
	if not paused:
		if is_instance_valid(match_flow):
			match_seconds = match_flow.elapsed_seconds
		else:
			match_seconds += delta
	_update_labels()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_set_paused(not paused)
		get_viewport().set_input_as_handled()

func _build_hud() -> void:
	var top := HBoxContainer.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 24
	top.offset_top = 18
	top.offset_right = -24
	top.offset_bottom = 64
	add_child(top)
	profile_label = _label("ROYAL GORKHA BATTLE", 20)
	top.add_child(profile_label)
	var profile_config := ConfigFile.new()
	if profile_config.load("user://player_settings.cfg") == OK:
		var player_name := str(profile_config.get_value("profile", "display_name", "Guest Player"))
		profile_label.text = "ROYAL GORKHA  |  " + player_name
	top.add_spacer(false)
	zone_label = _label("ZONE 1  |  01:30", 16)
	top.add_child(zone_label)
	top.add_spacer(false)
	timer_label = _label("TRAINING  00:00", 18)
	top.add_child(timer_label)

	var bottom := HBoxContainer.new()
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_left = 24
	bottom.offset_top = -92
	bottom.offset_right = -24
	bottom.offset_bottom = -20
	add_child(bottom)
	var status := VBoxContainer.new()
	status.custom_minimum_size.x = 260
	bottom.add_child(status)
	status.add_child(_label("HEALTH", 13))
	health_bar = ProgressBar.new()
	health_bar.custom_minimum_size = Vector2(240, 18)
	health_bar.max_value = 100
	health_bar.show_percentage = false
	status.add_child(health_bar)
	armor_label = _label("ARMOR  0", 13)
	status.add_child(armor_label)
	bottom.add_spacer(false)
	var right_status := VBoxContainer.new()
	right_status.alignment = BoxContainer.ALIGNMENT_END
	bottom.add_child(right_status)
	ammo_label = _label("KUKRI-AR  |  30 / 90", 20)
	right_status.add_child(ammo_label)
	supplies_label = _label("SUPPLIES  0", 13)
	right_status.add_child(supplies_label)
	notification_label = _label("", 15)
	notification_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	notification_label.offset_top = 76
	notification_label.offset_left = -180
	notification_label.offset_right = 180
	notification_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(notification_label)

	var minimap := Control.new()
	minimap.set_script(MinimapScript)
	minimap.tracked_player = local_player as Node3D
	minimap.safe_zone = safe_zone
	minimap.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	minimap.offset_left = -188
	minimap.offset_top = 82
	minimap.offset_right = -20
	minimap.offset_bottom = 250
	add_child(minimap)
	_build_mission_panel()
	_build_mobile_controls()
	var crosshair := _label("+", 28)
	crosshair.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	crosshair.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	crosshair.offset_left = -20
	crosshair.offset_top = -24
	crosshair.offset_right = 20
	crosshair.offset_bottom = 24
	add_child(crosshair)
	_build_pause_panel()
	_build_results_panel()

func _build_mission_panel() -> void:
	mission_panel = PanelContainer.new()
	mission_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	mission_panel.offset_left = 20
	mission_panel.offset_top = 82
	mission_panel.offset_right = 255
	mission_panel.offset_bottom = 226
	mission_panel.modulate = Color(1, 1, 1, 0.92)
	add_child(mission_panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 4)
	mission_panel.add_child(content)
	content.add_child(_label("FIELD OBJECTIVES", 14))
	mission_text = _label("", 11)
	mission_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(mission_text)
	_refresh_missions()

func _refresh_missions() -> void:
	if not is_instance_valid(mission_text):
		return
	var lines := PackedStringArray()
	for mission in LocalProgression.get_mission_status():
		var progress := int(mission["progress"])
		var target := int(mission["target"])
		var title := str(mission["title"])
		var status := "DONE" if bool(mission["completed"]) else "%d/%d" % [progress, target]
		lines.append("%s  %s" % [title, status])
	mission_text.text = "\\n".join(lines)

func _build_mobile_controls() -> void:
	var pad := VBoxContainer.new()
	pad.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	pad.offset_left = 18
	pad.offset_bottom = -110
	pad.add_theme_constant_override("separation", 5)
	add_child(pad)
	var up_row := HBoxContainer.new()
	up_row.alignment = BoxContainer.ALIGNMENT_CENTER
	pad.add_child(up_row)
	up_row.add_child(_touch_action_button("▲", "player_forward"))
	var middle := HBoxContainer.new()
	middle.alignment = BoxContainer.ALIGNMENT_CENTER
	pad.add_child(middle)
	middle.add_child(_touch_action_button("◀", "player_left"))
	middle.add_child(_touch_action_button("▼", "player_back"))
	middle.add_child(_touch_action_button("▶", "player_right"))
	var actions := HBoxContainer.new()
	actions.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	actions.offset_right = -20
	actions.offset_bottom = -112
	actions.add_theme_constant_override("separation", 8)
	add_child(actions)
	actions.add_child(_touch_action_button("JUMP", "player_jump"))
	actions.add_child(_touch_action_button("SPRINT", "player_sprint"))
	actions.add_child(_touch_action_button("COLLECT", "player_interact"))

func _touch_action_button(caption: String, action: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(62, 48)
	button.modulate = Color(1, 1, 1, 0.72)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	return button

func _build_pause_panel() -> void:
	pause_panel = PanelContainer.new()
	pause_panel.visible = false
	pause_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	pause_panel.offset_left = -190
	pause_panel.offset_top = -155
	pause_panel.offset_right = 190
	pause_panel.offset_bottom = 155
	add_child(pause_panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	pause_panel.add_child(content)
	var heading := _label("PAUSED", 24)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(heading)
	content.add_child(_label("Training session settings", 14))
	var resume := Button.new()
	resume.text = "RESUME"
	resume.pressed.connect(func(): _set_paused(false))
	content.add_child(resume)
	content.add_child(_label("Look sensitivity", 14))
	var sensitivity := HSlider.new()
	sensitivity.min_value = 0.001
	sensitivity.max_value = 0.006
	sensitivity.step = 0.0005
	var saved_settings := ConfigFile.new()
	if saved_settings.load("user://player_settings.cfg") == OK:
		sensitivity.value = float(saved_settings.get_value("controls", "sensitivity", 0.0025))
	else:
		sensitivity.value = 0.0025
	sensitivity.value_changed.connect(_on_sensitivity_changed)
	content.add_child(sensitivity)
	var hint := _label("WASD Move  |  Shift Sprint  |  Space Jump\nMouse Fire  |  R Reload  |  E Collect  |  Esc Pause", 11)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(hint)
	var leave := Button.new()
	leave.text = "RETURN TO LOBBY"
	leave.pressed.connect(_show_match_results)
	content.add_child(leave)

func _build_results_panel() -> void:
	results_panel = PanelContainer.new()
	results_panel.visible = false
	results_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	results_panel.offset_left = -210
	results_panel.offset_top = -145
	results_panel.offset_right = 210
	results_panel.offset_bottom = 145
	add_child(results_panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	results_panel.add_child(content)
	results_heading = _label("TRAINING SUMMARY", 24)
	content.add_child(results_heading)
	results_text = _label("", 14)
	content.add_child(results_text)
	var continue_button := Button.new()
	continue_button.text = "CONTINUE TO LOBBY"
	continue_button.pressed.connect(_return_after_results)
	content.add_child(continue_button)

func _show_match_results() -> void:
	if is_instance_valid(match_flow):
		match_flow.finish_match()
	results_heading.text = "TRAINING SUMMARY"
	paused = true
	get_tree().paused = true
	pause_panel.visible = false
	if not session_recorded:
		LocalProgression.record_training_completed(int(match_seconds))
		session_recorded = true
	var seconds := int(match_seconds)
	var summary: Dictionary = LocalProgression.get_progress_summary()
	var match_supplies := int(local_player.supplies_collected_this_match) if is_instance_valid(local_player) else 0
	results_text.text = "Session time: %02d:%02d\nPlayer level: %d\nTotal XP: %d\nSupplies this session: %d\nSupplies collected overall: %d\nLandmarks discovered: %d" % [seconds / 60, seconds % 60, summary["level"], summary["experience"], match_supplies, summary["supplies_collected"], summary["landmarks_visited"]]
	results_panel.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_player_eliminated() -> void:
	if is_instance_valid(match_flow):
		match_flow.finish_match()
	if session_recorded:
		return
	paused = true
	get_tree().paused = true
	pause_panel.visible = false
	LocalProgression.record_training_completed(int(match_seconds))
	session_recorded = true
	var seconds := int(match_seconds)
	var summary: Dictionary = LocalProgression.get_progress_summary()
	var match_supplies := int(local_player.supplies_collected_this_match) if is_instance_valid(local_player) else 0
	results_heading.text = "SESSION ENDED"
	results_text.text = "Your training session has ended.\nSession time: %02d:%02d\nPlayer level: %d\nTotal XP: %d\nSupplies this session: %d\nSupplies collected overall: %d\nLandmarks discovered: %d" % [seconds / 60, seconds % 60, summary["level"], summary["experience"], match_supplies, summary["supplies_collected"], summary["landmarks_visited"]]
	results_panel.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _return_after_results() -> void:
	get_tree().paused = false
	return_to_lobby_requested.emit()

func _on_sensitivity_changed(value: float) -> void:
	if is_instance_valid(local_player):
		local_player.mouse_sensitivity = value
	var config := ConfigFile.new()
	config.load("user://player_settings.cfg")
	config.set_value("controls", "sensitivity", value)
	config.save("user://player_settings.cfg")

func _set_paused(value: bool) -> void:
	paused = value
	pause_panel.visible = paused
	get_tree().paused = paused
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED

func _update_labels() -> void:
	if timer_label:
		var seconds := int(match_seconds)
		timer_label.text = "TRAINING  %02d:%02d" % [seconds / 60, seconds % 60]
	if is_instance_valid(safe_zone):
		zone_label.text = safe_zone.get_status_text()
	if is_instance_valid(local_player):
		health_bar.value = local_player.health
		armor_label.text = "ARMOR  %d" % local_player.armor
		ammo_label.text = "%s  |  %d / %d" % [local_player.weapon_name, local_player.magazine_ammo, local_player.reserve_ammo]
		supplies_label.text = "SUPPLIES  %d" % local_player.supplies_collected_this_match

func _on_loot_collected(item_name: String, item_type: String, _amount: int) -> void:
	notification_label.text = "%s COLLECTED  |  %s" % [item_name.to_upper(), item_type.to_upper()]
	_notification_time = 2.2

func _label(value: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(0.94, 0.97, 1.0))
	return label
