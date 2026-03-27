class_name MainMenu
extends Control

## Landing screen with app branding and navigation.

signal navigate_to_sessions
signal navigate_to_settings

var _fade_tween: Tween = null


func _ready() -> void:
	_build_layout()
	_animate_in()


func _build_layout() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	# Full-screen background
	var bg: ColorRect = ColorRect.new()
	bg.color = Globals.COL_BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	# Center container
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 20)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(vbox)

	# Branding icon
	var icon: Label = Label.new()
	icon.text = "◉"
	icon.add_theme_font_size_override("font_size", 72)
	icon.add_theme_color_override("font_color", Globals.COL_PRIMARY)
	icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(icon)

	# Title
	var title: Label = Label.new()
	title.text = "NavBrain"
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Globals.COL_TEXT)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	# Subtitle
	var subtitle: Label = Label.new()
	subtitle.text = "Audiovisual Neurostimulation"
	subtitle.add_theme_font_size_override("font_size", 16)
	subtitle.add_theme_color_override("font_color", Globals.COL_TEXT_DIM)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(subtitle)

	# Spacer
	var spacer: Control = Control.new()
	spacer.custom_minimum_size.y = 40
	vbox.add_child(spacer)

	# Begin button
	var begin_btn: Button = Button.new()
	begin_btn.text = "  Begin Session  "
	begin_btn.add_theme_font_size_override("font_size", 18)
	begin_btn.pressed.connect(func() -> void: navigate_to_sessions.emit())
	vbox.add_child(begin_btn)

	# Settings button (smaller, secondary style)
	var settings_btn: Button = Button.new()
	settings_btn.text = "Settings"
	settings_btn.add_theme_font_size_override("font_size", 14)
	var secondary_style: StyleBoxFlat = StyleBoxFlat.new()
	secondary_style.bg_color = Color.TRANSPARENT
	secondary_style.border_width_bottom = 1
	secondary_style.border_color = Globals.COL_TEXT_DIM
	secondary_style.content_margin_left = 16.0
	secondary_style.content_margin_right = 16.0
	secondary_style.content_margin_top = 8.0
	secondary_style.content_margin_bottom = 8.0
	settings_btn.add_theme_stylebox_override("normal", secondary_style)
	var secondary_hover: StyleBoxFlat = secondary_style.duplicate() as StyleBoxFlat
	secondary_hover.border_color = Globals.COL_PRIMARY
	settings_btn.add_theme_stylebox_override("hover", secondary_hover)
	settings_btn.add_theme_color_override("font_color", Globals.COL_TEXT_DIM)
	settings_btn.add_theme_color_override("font_hover_color", Globals.COL_PRIMARY)
	settings_btn.pressed.connect(func() -> void: navigate_to_settings.emit())
	vbox.add_child(settings_btn)

	# Version tag
	var version: Label = Label.new()
	version.text = "v0.1.0"
	version.add_theme_font_size_override("font_size", 11)
	version.add_theme_color_override("font_color", Color(Globals.COL_TEXT_DIM, 0.4))
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(version)


func _animate_in() -> void:
	modulate.a = 0.0
	_fade_tween = create_tween()
	_fade_tween.tween_property(self, "modulate:a", 1.0, 0.8).set_ease(Tween.EASE_OUT)
