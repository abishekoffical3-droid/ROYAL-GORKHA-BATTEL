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
	right.add_child(_label("LOCAL PROFILE  |  LEVEL 1", 12, Color(0.72, 0.79, 0.87)))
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
	party.pressed.connect(func(): party_panel.visible = true)
	right.add_child(party)
	var character := Button.new()
	character.text = "CHARACTER"
	character.pressed.connect(func(): character_panel.visible = true)
	right.add_child(character)
	var collection := Button.new()
	collection.text = "COLLECTION"
	collection.pressed.connect(func(): collection_panel.visible = true)
	right.add_child(collection)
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
	content.add_child(_label("Original roster - visual models are in development.", 12, Color(0.72, 0.79, 0.87)))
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
	collection_panel = _make_overlay_panel(Vector2(-230, -165, 230, 165))
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	collection_panel.add_child(content)
	content.add_child(_label("COLLECTION", 22))
	content.add_child(_label("Cosmetic items - no gameplay advantage", 12, Color(0.72, 0.79, 0.87)))
	cosmetic_select = OptionButton.new()
	cosmetic_select.add_item("Gorkha Heritage Outfit")
	cosmetic_select.add_item("Himalayan Explorer Outfit")
	cosmetic_select.add_item("Crimson Festival Outfit")
	cosmetic_select.select(clampi(int(_load_setting("collection", "equipped_cosmetic", 0)), 0, 2))
	content.add_child(cosmetic_select)
	var equip := Button.new()
	equip.text = "EQUIP COSMETIC"
	equip.pressed.connect(_save_cosmetic)
	content.add_child(equip)
	var close := Button.new()
	close.text = "CLOSE"
	close.pressed.connect(func(): collection_panel.visible = false)
	content.add_child(close)

func _save_cosmetic() -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("collection", "equipped_cosmetic", cosmetic_select.selected)
	if config.save(SETTINGS_PATH) == OK:
		status_label.text = "Cosmetic equipped on this device."
		collection_panel.visible = false
	else:
		status_label.text = "Could not save cosmetic selection."

func _build_party_panel() -> void:
	party_panel = _make_overlay_panel(Vector2(-230, -145, 230, 145))
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	party_panel.add_child(content)
	content.add_child(_label("PARTY ROOM", 22))
	content.add_child(_label("LOCAL PREVIEW - online invites are not connected.", 12, Color(0.72, 0.79, 0.87)))
	content.add_child(_label("Party leader: " + _safe_player_name(), 14))
	content.add_child(_label("Slots: 1 / 4", 14))
	content.add_child(_label("Friends and invite service: planned", 12, Color(0.72, 0.79, 0.87)))
	var close := Button.new()
	close.text = "CLOSE"
	close.pressed.connect(func(): party_panel.visible = false)
	content.add_child(close)

func _make_overlay_panel(rect: Rect2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.visible = false
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = rect.position.x
	panel.offset_top = rect.position.y
	panel.offset_right = rect.size.x
	panel.offset_bottom = rect.size.y
	add_child(panel)
	return panel

func _save_character() -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("profile", "character_index", character_select.selected)
	if config.save(SETTINGS_PATH) == OK:
		status_label.text = "Character selection saved. Character models are still in development."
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
