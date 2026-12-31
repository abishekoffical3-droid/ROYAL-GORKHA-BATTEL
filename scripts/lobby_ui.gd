extends Control

signal start_training_requested(mode: String)

const SETTINGS_PATH := "user://player_settings.cfg"
var mode_select: OptionButton
var status_label: Label
var player_name_input: LineEdit
var settings_panel: PanelContainer
var sensitivity_slider: HSlider
var master_volume_slider: HSlider
var graphics_select: OptionButton
var character_panel: PanelContainer
var character_select: OptionButton
var collection_panel: PanelContainer
var cosmetic_select: OptionButton
var party_panel: PanelContainer
var progress_panel: PanelContainer
var progress_label: Label
var mission_list: VBoxContainer
var party_status_label: Label
var party_address_input: LineEdit

func _ready() -> void:
	_build()

func _build() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color(0.025, 0.045, 0.075, 1.0)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var layout := HBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.offset_left = 48
	layout.offset_top = 36
	layout.offset_right = -48
	layout.offset_bottom = -36
	layout.add_theme_constant_override("separation", 32)
	add_child(layout)

	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_child(left)
	left.add_child(_label("ROYAL GORKHA", 38))
	left.add_child(_label("BATTLE", 54, Color(0.35, 0.85, 0.68)))
	left.add_child(_label("A Nepal-inspired battle royale project", 16, Color(0.72, 0.79, 0.87)))
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 28
	left.add_child(spacer)
	left.add_child(_label("LOCAL DEVELOPMENT BUILD", 13, Color(0.95, 0.72, 0.28)))
	status_label = _label("Offline training is available. Online services are not connected.", 14, Color(0.72, 0.79, 0.87))
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left.add_child(status_label)

	var right_panel := PanelContainer.new()
	right_panel.custom_minimum_size = Vector2(350, 0)
	layout.add_child(right_panel)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 12)
	right_panel.add_child(right)
	right.add_child(_label("PLAYER LOBBY", 24))
	player_name_input = LineEdit.new()
	player_name_input.placeholder_text = "Enter player name"
	player_name_input.max_length = 20
	player_name_input.text = _load_setting("profile", "display_name", "Guest Player")
	right.add_child(player_name_input)
	right.add_child(_label("LOCAL PROFILE  |  LEVEL " + str(LocalProgression.get_player_level()), 12, Color(0.72, 0.79, 0.87)))
	right.add_child(HSeparator.new())
	right.add_child(_label("SELECT MODE", 13))
	mode_select = OptionButton.new()
	mode_select.add_item("Training")
	mode_select.add_item("Battle Royale - Solo (Preview)")
	mode_select.add_item("Battle Royale - Duo (Preview)")
	mode_select.add_item("Battle Royale - Squad (Preview)")
	right.add_child(mode_select)
	var play := Button.new()
	play.text = "ENTER TRAINING"
	play.custom_minimum_size.y = 48
	play.pressed.connect(_on_play_pressed)
	right.add_child(play)
	var party := Button.new()
	party.text = "PARTY"
	party.pressed.connect(_show_party)
	right.add_child(party)
	var character := Button.new()
	character.text = "CHARACTER"
	character.pressed.connect(func(): character_panel.visible = true)
	right.add_child(character)
	var collection := Button.new()
	collection.text = "COLLECTION"
	collection.pressed.connect(func(): collection_panel.visible = true)
	right.add_child(collection)
	var progress_button := Button.new()
	progress_button.text = "MISSIONS & PROGRESS"
	progress_button.pressed.connect(_show_progress)
	right.add_child(progress_button)
	var settings := Button.new()
	settings.text = "SETTINGS"
	settings.pressed.connect(_show_settings)
	right.add_child(settings)
	right.add_spacer(false)
	right.add_child(_label("Build status: Offline prototype", 12, Color(0.72, 0.79, 0.87)))
	_build_settings_panel()
	_build_character_panel()
	_build_collection_panel()
	_build_party_panel()
	_build_progress_panel()
	LANParty.party_status_changed.connect(_on_party_status_changed)
	_apply_graphics_preset(int(_load_setting("graphics", "preset", 1)))

func _build_settings_panel() -> void:
	settings_panel = PanelContainer.new()
	settings_panel.visible = false
	settings_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	settings_panel.offset_left = -220
	settings_panel.offset_top = -190
	settings_panel.offset_right = 220
	settings_panel.offset_bottom = 190
	add_child(settings_panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	settings_panel.add_child(content)
	content.add_child(_label("GAME SETTINGS", 22))
	content.add_child(_label("Look sensitivity", 13))
	sensitivity_slider = HSlider.new()
	sensitivity_slider.min_value = 0.001
	sensitivity_slider.max_value = 0.006
	sensitivity_slider.step = 0.0005
	sensitivity_slider.value = float(_load_setting("controls", "sensitivity", 0.0025))
	content.add_child(sensitivity_slider)
	content.add_child(_label("Master volume", 13))
	master_volume_slider = HSlider.new()
	master_volume_slider.min_value = 0.0
	master_volume_slider.max_value = 1.0
	master_volume_slider.step = 0.05
	master_volume_slider.value = float(_load_setting("audio", "master_volume", 0.8))
	content.add_child(master_volume_slider)
	content.add_child(_label("Graphics preset", 13))
	graphics_select = OptionButton.new()
	graphics_select.add_item("Low")
	graphics_select.add_item("Balanced")
	graphics_select.add_item("High")
	graphics_select.select(int(_load_setting("graphics", "preset", 1)))
	content.add_child(graphics_select)
	var save_button := Button.new()
	save_button.text = "SAVE SETTINGS"
	save_button.pressed.connect(_save_settings)
	content.add_child(save_button)
	var close_button := Button.new()
	close_button.text = "CLOSE"
	close_button.pressed.connect(func(): settings_panel.visible = false)
	content.add_child(close_button)

func _build_character_panel() -> void:
	character_panel = PanelContainer.new()
	character_panel.visible = false
	character_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	character_panel.offset_left = -220
	character_panel.offset_top = -145
	character_panel.offset_right = 220
	character_panel.offset_bottom = 145
	add_child(character_panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	character_panel.add_child(content)
	content.add_child(_label("CHARACTER SELECT", 22))
	content.add_child(_label("Original characters with distinct training appearances.", 12, Color(0.72, 0.79, 0.87)))
	character_select = OptionButton.new()
	character_select.add_item("Aarav - Ridge Scout")
	character_select.add_item("Mira - Valley Guardian")
	character_select.add_item("Tenzing - Trail Runner")
	character_select.select(int(_load_setting("profile", "character_index", 0)))
	content.add_child(character_select)
	var save_character := Button.new()
	save_character.text = "SAVE CHARACTER"
	save_character.pressed.connect(_save_character)
	content.add_child(save_character)
	var close_character := Button.new()
	close_character.text = "CLOSE"
	close_character.pressed.connect(func(): character_panel.visible = false)
	content.add_child(close_character)

func _build_collection_panel() -> void:
	collection_panel = _make_overlay_panel(Rect2(-230, -165, 460, 330))
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	collection_panel.add_child(content)
	content.add_child(_label("COLLECTION", 22))
	content.add_child(_label("Cosmetic items - no gameplay advantage", 12, Color(0.72, 0.79, 0.87)))
	cosmetic_select = OptionButton.new()
	cosmetic_select.add_item("Gorkha Heritage Outfit")
	cosmetic_select.add_item("Himalayan Explorer Outfit - Level 2")
	cosmetic_select.add_item("Crimson Festival Outfit - Level 3")
	var owned := LocalProgression.get_owned_cosmetics()
	for i in range(3):
		var keys := ["heritage_outfit", "himalayan_outfit", "festival_outfit"]
		if not LocalProgression.is_cosmetic_owned(keys[i]):
			cosmetic_select.set_item_disabled(i, true)
	var equipped := ["heritage_outfit", "himalayan_outfit", "festival_outfit"].find(LocalProgression.get_equipped_cosmetic())
	cosmetic_select.select(maxi(0, equipped))
	content.add_child(cosmetic_select)
	var equip := Button.new()
	equip.text = "EQUIP COSMETIC"
	equip.pressed.connect(_save_cosmetic)
	content.add_child(equip)
	var close := Button.new()
	close.text = "CLOSE"
	close.pressed.connect(func(): collection_panel.visible = false)
	content.add_child(close)

func _build_progress_panel() -> void:
	progress_panel = _make_overlay_panel(Rect2(-260, -220, 520, 440))
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	progress_panel.add_child(content)
	content.add_child(_label("PLAYER PROGRESSION", 22))
	progress_label = _label("", 13)
	content.add_child(progress_label)
	content.add_child(HSeparator.new())
	content.add_child(_label("DAILY-STYLE TRAINING MISSIONS", 15))
	mission_list = VBoxContainer.new()
	mission_list.add_theme_constant_override("separation", 8)
	content.add_child(mission_list)
	var close := Button.new()
	close.text = "CLOSE"
	close.pressed.connect(func(): progress_panel.visible = false)
	content.add_child(close)
	_refresh_progress_panel()

func _show_progress() -> void:
	_refresh_progress_panel()
	progress_panel.visible = true

func _refresh_progress_panel() -> void:
	if not is_instance_valid(progress_label) or not is_instance_valid(mission_list):
		return
	var summary: Dictionary = LocalProgression.get_progress_summary()
	var seconds := int(summary["seconds_played"])
	progress_label.text = "LEVEL %d  |  %d XP\nTraining sessions: %d  |  Time played: %02d:%02d\nSupplies collected: %d  |  Landmarks visited: %d" % [summary["level"], summary["experience"], summary["training_sessions"], seconds / 60, seconds % 60, summary["supplies_collected"], summary["landmarks_visited"]]
	for child in mission_list.get_children():
		child.queue_free()
	for mission in LocalProgression.get_missions():
		var current := int(mission["progress"])
		var target := int(mission["target"])
		var line := _label("%s  |  %d / %d  |  %s\n%s" % [mission["title"], current, target, mission["reward"], mission["description"]], 12)
		mission_list.add_child(line)

func _save_cosmetic() -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	var keys := ["heritage_outfit", "himalayan_outfit", "festival_outfit"]
	if cosmetic_select.selected < 0 or not LocalProgression.equip_cosmetic(keys[cosmetic_select.selected]):
		status_label.text = "That cosmetic is locked. Earn levels through training missions."
		return
	status_label.text = "Cosmetic equipped on this device."
	collection_panel.visible = false

func _build_party_panel() -> void:
	party_panel = _make_overlay_panel(Rect2(-230, -145, 460, 290))
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	party_panel.add_child(content)
	content.add_child(_label("PARTY ROOM - LOCAL NETWORK", 22))
	content.add_child(_label("Host or join on the same Wi-Fi/LAN. Internet matchmaking is not included.", 12, Color(0.72, 0.79, 0.87)))
	content.add_child(_label("Party leader: " + _safe_player_name(), 14))
	party_status_label = _label(LANParty.get_status_message(), 12, Color(0.35, 0.85, 0.68))
	party_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(party_status_label)
	party_address_input = LineEdit.new()
	party_address_input.placeholder_text = "Host local IP address (e.g. 192.168.1.5)"
	content.add_child(party_address_input)
	var host_button := Button.new()
	host_button.text = "HOST PARTY"
	host_button.pressed.connect(func(): LANParty.host_party())
	content.add_child(host_button)
	var join_button := Button.new()
	join_button.text = "JOIN PARTY"
	join_button.pressed.connect(func(): LANParty.join_party(party_address_input.text))
	content.add_child(join_button)
	var disconnect_button := Button.new()
	disconnect_button.text = "DISCONNECT"
	disconnect_button.pressed.connect(func(): LANParty.disconnect_party())
	content.add_child(disconnect_button)
	var close := Button.new()
	close.text = "CLOSE"
	close.pressed.connect(func(): party_panel.visible = false)
	content.add_child(close)

func _show_party() -> void:
	party_panel.visible = true
	_on_party_status_changed(LANParty.get_status_message())

func _on_party_status_changed(message: String) -> void:
	if is_instance_valid(party_status_label):
		party_status_label.text = message + "\nPlayers: %d / 4" % LANParty.get_party_count()

func _make_overlay_panel(rect: Rect2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.visible = false
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = rect.position.x
	panel.offset_top = rect.position.y
	panel.offset_right = rect.position.x + rect.size.x
	panel.offset_bottom = rect.position.y + rect.size.y
	add_child(panel)
	return panel

func _save_character() -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("profile", "character_index", character_select.selected)
	if config.save(SETTINGS_PATH) == OK:
		status_label.text = "Character selection saved and applied in training."
		character_panel.visible = false
	else:
		status_label.text = "Could not save character selection."

func _on_play_pressed() -> void:
	_save_profile()
	var mode_names := ["TRAINING", "SOLO", "DUO", "SQUAD"]
	var selected_mode := mode_names[mode_select.selected]
	if selected_mode != "TRAINING":
		status_label.text = "Online matchmaking is not available yet. Select Training for local play."
		return
	start_training_requested.emit(selected_mode)

func _show_settings() -> void:
	settings_panel.visible = true

func _save_settings() -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("controls", "sensitivity", sensitivity_slider.value)
	config.set_value("audio", "master_volume", master_volume_slider.value)
	config.set_value("graphics", "preset", graphics_select.selected)
	config.set_value("profile", "display_name", _safe_player_name())
	var error := config.save(SETTINGS_PATH)
	if error == OK:
		var bus := AudioServer.get_bus_index("Master")
		if bus >= 0:
			AudioServer.set_bus_volume_linear(bus, master_volume_slider.value)
		_apply_graphics_preset(graphics_select.selected)
		status_label.text = "Settings saved on this device."
		settings_panel.visible = false
	else:
		status_label.text = "Could not save settings. Check available device storage."

func _save_profile() -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("profile", "display_name", _safe_player_name())
	config.save(SETTINGS_PATH)

func _apply_graphics_preset(preset: int) -> void:
	var scale_values := [0.75, 1.0, 1.15]
	var selected := clampi(preset, 0, scale_values.size() - 1)
	get_viewport().scaling_3d_scale = scale_values[selected]

func _safe_player_name() -> String:
	var value := player_name_input.text.strip_edges()
	return value if not value.is_empty() else "Guest Player"

func _load_setting(section: String, key: String, fallback: Variant) -> Variant:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		return config.get_value(section, key, fallback)
	return fallback

func _label(value: String, font_size: int, tint: Color = Color(0.94, 0.97, 1.0)) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", tint)
	return label
