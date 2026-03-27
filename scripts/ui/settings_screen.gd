class_name SettingsScreen
extends Control

## Application settings — audio volume, visual intensity, device info.

signal back_pressed

var _master_slider: HSlider = null
var _intensity_slider: HSlider = null


func _ready() -> void:
	_build_layout()


func _build_layout() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	var bg: ColorRect = ColorRect.new()
	bg.color = Globals.COL_BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 32)
	margin.add_theme_constant_override("margin_right", 32)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 20)
	margin.add_child(vbox)

	# Header
	var header: HBoxContainer = HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	vbox.add_child(header)

	var back_btn: Button = Button.new()
	back_btn.text = "←"
	back_btn.add_theme_font_size_override("font_size", 22)
	var back_style: StyleBoxFlat = StyleBoxFlat.new()
	back_style.bg_color = Globals.COL_SURFACE_LIGHT
	back_style.corner_radius_top_left = 8
	back_style.corner_radius_top_right = 8
	back_style.corner_radius_bottom_left = 8
	back_style.corner_radius_bottom_right = 8
	back_style.content_margin_left = 14.0
	back_style.content_margin_right = 14.0
	back_style.content_margin_top = 6.0
	back_style.content_margin_bottom = 6.0
	back_btn.add_theme_stylebox_override("normal", back_style)
	back_btn.pressed.connect(func() -> void: back_pressed.emit())
	header.add_child(back_btn)

	var title: Label = Label.new()
	title.text = "Settings"
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Globals.COL_TEXT)
	header.add_child(title)

	# Settings card
	var card: PanelContainer = PanelContainer.new()
	var card_style: StyleBoxFlat = StyleBoxFlat.new()
	card_style.bg_color = Globals.COL_SURFACE
	card_style.corner_radius_top_left = 14
	card_style.corner_radius_top_right = 14
	card_style.corner_radius_bottom_left = 14
	card_style.corner_radius_bottom_right = 14
	card_style.content_margin_left = 24.0
	card_style.content_margin_right = 24.0
	card_style.content_margin_top = 20.0
	card_style.content_margin_bottom = 20.0
	card.add_theme_stylebox_override("panel", card_style)
	vbox.add_child(card)

	var card_content: VBoxContainer = VBoxContainer.new()
	card_content.add_theme_constant_override("separation", 24)
	card.add_child(card_content)

	# Audio section
	var audio_title: Label = Label.new()
	audio_title.text = "Audio"
	audio_title.add_theme_font_size_override("font_size", 20)
	audio_title.add_theme_color_override("font_color", Globals.COL_PRIMARY)
	card_content.add_child(audio_title)

	_master_slider = _create_slider("Master Volume", 0.0, 1.0, 0.7)
	card_content.add_child(_master_slider.get_parent().get_parent())

	# Visual section
	var visual_title: Label = Label.new()
	visual_title.text = "Visual"
	visual_title.add_theme_font_size_override("font_size", 20)
	visual_title.add_theme_color_override("font_color", Globals.COL_PRIMARY)
	card_content.add_child(visual_title)

	_intensity_slider = _create_slider("Effect Intensity", 0.0, 1.5, 1.0)
	card_content.add_child(_intensity_slider.get_parent().get_parent())

	# Info section
	var info_title: Label = Label.new()
	info_title.text = "About"
	info_title.add_theme_font_size_override("font_size", 20)
	info_title.add_theme_color_override("font_color", Globals.COL_PRIMARY)
	card_content.add_child(info_title)

	var info_text: Label = Label.new()
	info_text.text = "NavBrain v0.1.0\nAudiovisual neurostimulation engine\nHeadphones recommended for binaural beats"
	info_text.add_theme_font_size_override("font_size", 13)
	info_text.add_theme_color_override("font_color", Globals.COL_TEXT_DIM)
	info_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card_content.add_child(info_text)


func _create_slider(label_text: String, min_val: float, max_val: float, default_val: float) -> HSlider:
	var container: VBoxContainer = VBoxContainer.new()
	container.add_theme_constant_override("separation", 6)

	var row: HBoxContainer = HBoxContainer.new()
	container.add_child(row)

	var label: Label = Label.new()
	label.text = label_text
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Globals.COL_TEXT)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)

	var value_label: Label = Label.new()
	value_label.text = "%d%%" % int(default_val * 100)
	value_label.add_theme_font_size_override("font_size", 14)
	value_label.add_theme_color_override("font_color", Globals.COL_TEXT_DIM)
	row.add_child(value_label)

	# Wrap in another container for the caller to retrieve
	var wrapper: PanelContainer = PanelContainer.new()
	var transparent: StyleBoxEmpty = StyleBoxEmpty.new()
	wrapper.add_theme_stylebox_override("panel", transparent)
	wrapper.add_child(container)

	var slider: HSlider = HSlider.new()
	slider.min_value = min_val
	slider.max_value = max_val
	slider.value = default_val
	slider.step = 0.01
	slider.custom_minimum_size = Vector2(0, 24)
	slider.value_changed.connect(func(val: float) -> void:
		value_label.text = "%d%%" % int(val * 100)
	)
	container.add_child(slider)

	return slider
