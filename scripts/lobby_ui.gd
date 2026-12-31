extends Control

signal start_training_requested(mode: String)

var mode_select: OptionButton
var status_label: Label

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
	status_label = _label("Online services are not connected yet.", 14, Color(0.72, 0.79, 0.87))
	left.add_child(status_label)

	var right_panel := PanelContainer.new()
	right_panel.custom_minimum_size = Vector2(330, 0)
	layout.add_child(right_panel)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 14)
	right_panel.add_child(right)
	right.add_child(_label("PLAYER LOBBY", 24))
	right.add_child(_label("Guest Player  |  Level 1", 14, Color(0.72, 0.79, 0.87)))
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
	party.text = "PARTY  -  Coming Later"
	party.disabled = true
	right.add_child(party)
	var character := Button.new()
	character.text = "CHARACTER  -  Coming Later"
	character.disabled = true
	right.add_child(character)
	var collection := Button.new()
	collection.text = "COLLECTION  -  Coming Later"
	collection.disabled = true
	right.add_child(collection)
	var settings := Button.new()
	settings.text = "SETTINGS"
	settings.pressed.connect(_show_settings)
	right.add_child(settings)
	right.add_spacer(false)
	right.add_child(_label("Build status: Offline prototype", 12, Color(0.72, 0.79, 0.87)))

func _on_play_pressed() -> void:
	var mode_names := ["TRAINING", "SOLO", "DUO", "SQUAD"]
	var selected_mode := mode_names[mode_select.selected]
	if selected_mode != "TRAINING":
		status_label.text = "Online matchmaking is not available yet. Training is ready for local testing."
		return
	start_training_requested.emit(selected_mode)

func _show_settings() -> void:
	status_label.text = "Settings will be expanded with saved controls, graphics and audio preferences."

func _label(value: String, font_size: int, tint: Color = Color(0.94, 0.97, 1.0)) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", tint)
	return label
