class_name SessionBrowser
extends Control

## Grid of session cards for selecting a stimulation protocol.

signal session_selected(session: SessionData)
signal back_pressed

var _grid: GridContainer = null
var _sessions: Array[SessionData] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	_build_layout()


func set_sessions(sessions: Array[SessionData]) -> void:
	_sessions = sessions
	_populate_grid()


func _build_layout() -> void:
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

	var outer_vbox: VBoxContainer = VBoxContainer.new()
	outer_vbox.add_theme_constant_override("separation", 24)
	margin.add_child(outer_vbox)

	# Header row
	var header: HBoxContainer = HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	outer_vbox.add_child(header)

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
	var back_hover: StyleBoxFlat = back_style.duplicate() as StyleBoxFlat
	back_hover.bg_color = Globals.COL_SURFACE_LIGHT.lightened(0.1)
	back_btn.add_theme_stylebox_override("hover", back_hover)
	back_btn.pressed.connect(func() -> void: back_pressed.emit())
	header.add_child(back_btn)

	var title: Label = Label.new()
	title.text = "Choose Protocol"
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Globals.COL_TEXT)
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(title)

	# Scrollable grid
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer_vbox.add_child(scroll)

	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.add_theme_constant_override("h_separation", 20)
	_grid.add_theme_constant_override("v_separation", 20)
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_grid)


func _populate_grid() -> void:
	if _grid == null:
		return
	for child: Node in _grid.get_children():
		child.queue_free()

	for session: SessionData in _sessions:
		var card: SessionCard = SessionCard.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_grid.add_child(card)
		card.setup(session)
		card.card_pressed.connect(_on_card_pressed)


func _on_card_pressed(session: SessionData) -> void:
	session_selected.emit(session)


func update_columns() -> void:
	if _grid == null:
		return
	var width: float = size.x
	if width < float(Globals.MOBILE_WIDTH):
		_grid.columns = 1
	elif width < float(Globals.TABLET_WIDTH):
		_grid.columns = 2
	else:
		_grid.columns = 3
