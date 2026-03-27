class_name ThemeBuilder
extends RefCounted

## Builds the full UI theme programmatically for a modern dark aesthetic.
## Call ThemeBuilder.build() to get a configured Theme resource.


static func build() -> Theme:
	var theme: Theme = Theme.new()

	# Default font size
	theme.set_default_font_size(16)

	# -- Panel --
	var panel_style: StyleBoxFlat = StyleBoxFlat.new()
	panel_style.bg_color = Globals.COL_SURFACE
	panel_style.corner_radius_top_left = 12
	panel_style.corner_radius_top_right = 12
	panel_style.corner_radius_bottom_left = 12
	panel_style.corner_radius_bottom_right = 12
	theme.set_stylebox("panel", "PanelContainer", panel_style)
	theme.set_stylebox("panel", "Panel", panel_style)

	# -- Button --
	var btn_normal: StyleBoxFlat = StyleBoxFlat.new()
	btn_normal.bg_color = Globals.COL_PRIMARY
	btn_normal.corner_radius_top_left = 8
	btn_normal.corner_radius_top_right = 8
	btn_normal.corner_radius_bottom_left = 8
	btn_normal.corner_radius_bottom_right = 8
	btn_normal.content_margin_left = 20.0
	btn_normal.content_margin_right = 20.0
	btn_normal.content_margin_top = 12.0
	btn_normal.content_margin_bottom = 12.0

	var btn_hover: StyleBoxFlat = btn_normal.duplicate() as StyleBoxFlat
	btn_hover.bg_color = Globals.COL_PRIMARY.lightened(0.15)

	var btn_pressed: StyleBoxFlat = btn_normal.duplicate() as StyleBoxFlat
	btn_pressed.bg_color = Globals.COL_PRIMARY_DIM

	var btn_disabled: StyleBoxFlat = btn_normal.duplicate() as StyleBoxFlat
	btn_disabled.bg_color = Globals.COL_SURFACE_LIGHT

	theme.set_stylebox("normal", "Button", btn_normal)
	theme.set_stylebox("hover", "Button", btn_hover)
	theme.set_stylebox("pressed", "Button", btn_pressed)
	theme.set_stylebox("disabled", "Button", btn_disabled)
	theme.set_color("font_color", "Button", Globals.COL_TEXT)
	theme.set_color("font_hover_color", "Button", Color.WHITE)
	theme.set_color("font_pressed_color", "Button", Globals.COL_TEXT_DIM)
	theme.set_color("font_disabled_color", "Button", Globals.COL_TEXT_DIM)
	theme.set_font_size("font_size", "Button", 16)

	# -- Label --
	theme.set_color("font_color", "Label", Globals.COL_TEXT)
	theme.set_font_size("font_size", "Label", 16)

	# -- HSlider --
	var slider_bg: StyleBoxFlat = StyleBoxFlat.new()
	slider_bg.bg_color = Globals.COL_SURFACE_LIGHT
	slider_bg.corner_radius_top_left = 4
	slider_bg.corner_radius_top_right = 4
	slider_bg.corner_radius_bottom_left = 4
	slider_bg.corner_radius_bottom_right = 4
	slider_bg.content_margin_top = 4.0
	slider_bg.content_margin_bottom = 4.0

	var slider_fill: StyleBoxFlat = slider_bg.duplicate() as StyleBoxFlat
	slider_fill.bg_color = Globals.COL_PRIMARY

	theme.set_stylebox("slider", "HSlider", slider_bg)
	theme.set_stylebox("grabber_area", "HSlider", slider_fill)
	theme.set_stylebox("grabber_area_highlight", "HSlider", slider_fill)

	# -- ProgressBar --
	var progress_bg: StyleBoxFlat = StyleBoxFlat.new()
	progress_bg.bg_color = Globals.COL_SURFACE_LIGHT
	progress_bg.corner_radius_top_left = 6
	progress_bg.corner_radius_top_right = 6
	progress_bg.corner_radius_bottom_left = 6
	progress_bg.corner_radius_bottom_right = 6

	var progress_fill: StyleBoxFlat = progress_bg.duplicate() as StyleBoxFlat
	progress_fill.bg_color = Globals.COL_PRIMARY

	theme.set_stylebox("background", "ProgressBar", progress_bg)
	theme.set_stylebox("fill", "ProgressBar", progress_fill)

	# -- LineEdit --
	var line_edit_style: StyleBoxFlat = StyleBoxFlat.new()
	line_edit_style.bg_color = Globals.COL_SURFACE_LIGHT
	line_edit_style.corner_radius_top_left = 8
	line_edit_style.corner_radius_top_right = 8
	line_edit_style.corner_radius_bottom_left = 8
	line_edit_style.corner_radius_bottom_right = 8
	line_edit_style.content_margin_left = 12.0
	line_edit_style.content_margin_right = 12.0
	line_edit_style.content_margin_top = 10.0
	line_edit_style.content_margin_bottom = 10.0
	line_edit_style.border_width_bottom = 2
	line_edit_style.border_color = Globals.COL_PRIMARY_DIM

	theme.set_stylebox("normal", "LineEdit", line_edit_style)
	theme.set_color("font_color", "LineEdit", Globals.COL_TEXT)
	theme.set_color("font_placeholder_color", "LineEdit", Globals.COL_TEXT_DIM)

	return theme
