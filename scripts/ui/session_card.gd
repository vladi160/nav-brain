class_name SessionCard
extends PanelContainer

## A card widget displaying session info in the browser grid.

signal card_pressed(session: SessionData)

var _session: SessionData = null
var _title_label: Label = null
var _desc_label: Label = null
var _duration_label: Label = null
var _accent_bar: ColorRect = null
var _icon_label: Label = null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(280, 160)


func _ready() -> void:
	_build_layout()
	resized.connect(_update_pivot)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)


func _update_pivot() -> void:
	pivot_offset = size * 0.5


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and _session:
			card_pressed.emit(_session)
			accept_event()
	elif event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed and _session:
			card_pressed.emit(_session)
			accept_event()


func setup(session: SessionData) -> void:
	_session = session
	if _title_label:
		_apply_data()


func _build_layout() -> void:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Globals.COL_SURFACE
	style.corner_radius_top_left = 14
	style.corner_radius_top_right = 14
	style.corner_radius_bottom_left = 14
	style.corner_radius_bottom_right = 14
	style.content_margin_left = 0.0
	style.content_margin_right = 0.0
	style.content_margin_top = 0.0
	style.content_margin_bottom = 0.0
	style.shadow_color = Color(0, 0, 0, 0.3)
	style.shadow_size = 4
	style.shadow_offset = Vector2(0, 2)
	add_theme_stylebox_override("panel", style)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 0)
	add_child(vbox)

	# Accent bar at top
	_accent_bar = ColorRect.new()
	_accent_bar.color = Globals.COL_PRIMARY
	_accent_bar.custom_minimum_size.y = 4
	vbox.add_child(_accent_bar)

	# Content area
	var content: MarginContainer = MarginContainer.new()
	content.add_theme_constant_override("margin_left", 18)
	content.add_theme_constant_override("margin_right", 18)
	content.add_theme_constant_override("margin_top", 16)
	content.add_theme_constant_override("margin_bottom", 16)
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(content)

	var inner: VBoxContainer = VBoxContainer.new()
	inner.add_theme_constant_override("separation", 8)
	content.add_child(inner)

	# Icon row
	_icon_label = Label.new()
	_icon_label.text = "◎"
	_icon_label.add_theme_font_size_override("font_size", 28)
	_icon_label.add_theme_color_override("font_color", Globals.COL_PRIMARY)
	inner.add_child(_icon_label)

	# Title
	_title_label = Label.new()
	_title_label.text = "Session"
	_title_label.add_theme_font_size_override("font_size", 18)
	_title_label.add_theme_color_override("font_color", Globals.COL_TEXT)
	inner.add_child(_title_label)

	# Description
	_desc_label = Label.new()
	_desc_label.text = ""
	_desc_label.add_theme_font_size_override("font_size", 13)
	_desc_label.add_theme_color_override("font_color", Globals.COL_TEXT_DIM)
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_label.custom_minimum_size.y = 36
	_desc_label.clip_text = true
	inner.add_child(_desc_label)

	# Duration
	_duration_label = Label.new()
	_duration_label.text = "0 min"
	_duration_label.add_theme_font_size_override("font_size", 12)
	_duration_label.add_theme_color_override("font_color", Globals.COL_SECONDARY)
	inner.add_child(_duration_label)

	if _session:
		_apply_data()


func _apply_data() -> void:
	if _session == null:
		return
	_title_label.text = _session.title
	_desc_label.text = _session.description
	_duration_label.text = _session.get_duration_string()
	_accent_bar.color = _session.accent_color

	# Map icon names to unicode symbols
	match _session.icon_name:
		"tunnel": _icon_label.text = "◉"
		"waves": _icon_label.text = "≋"
		"eye": _icon_label.text = "◎"
		"brain": _icon_label.text = "✦"
		"calm": _icon_label.text = "∞"
		"focus": _icon_label.text = "◈"
		_: _icon_label.text = "◎"
	_icon_label.add_theme_color_override("font_color", _session.accent_color)


func _on_mouse_entered() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.03, 1.03), 0.15).set_ease(Tween.EASE_OUT)


func _on_mouse_exited() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "scale", Vector2.ONE, 0.15).set_ease(Tween.EASE_OUT)
