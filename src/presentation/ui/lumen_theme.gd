class_name LumenTheme
extends RefCounted

const COLOR_INK: Color = Color("07101f")
const COLOR_PANEL: Color = Color("101d2d")
const COLOR_PANEL_SOFT: Color = Color("17283a")
const COLOR_CYAN: Color = Color("6fe8ef")
const COLOR_GOLD: Color = Color("ffbd4a")
const COLOR_TEXT: Color = Color("eef6f7")
const COLOR_MUTED: Color = Color("91a5af")
const COLOR_VIOLET: Color = Color("8d5bd1")


static func create() -> Theme:
	var theme: Theme = Theme.new()
	theme.default_font_size = 30
	theme.set_color("font_color", "Label", COLOR_TEXT)
	theme.set_color("font_shadow_color", "Label", Color(0.0, 0.0, 0.0, 0.6))
	theme.set_constant("shadow_offset_x", "Label", 2)
	theme.set_constant("shadow_offset_y", "Label", 2)
	theme.set_color("font_color", "Button", COLOR_TEXT)
	theme.set_color("font_hover_color", "Button", Color.WHITE)
	theme.set_color("font_pressed_color", "Button", COLOR_INK)
	theme.set_color("font_focus_color", "Button", COLOR_CYAN)
	theme.set_color("font_disabled_color", "Button", Color("61717b"))
	theme.set_stylebox("normal", "Button", _button_box(COLOR_PANEL_SOFT, Color("315064"), 2))
	theme.set_stylebox("hover", "Button", _button_box(Color("1d3448"), COLOR_CYAN, 3))
	theme.set_stylebox("pressed", "Button", _button_box(COLOR_CYAN, COLOR_CYAN, 3))
	theme.set_stylebox("focus", "Button", _button_box(Color("1a3044"), COLOR_GOLD, 4))
	theme.set_stylebox("disabled", "Button", _button_box(Color("0c1622"), Color("22313d"), 1))
	theme.set_stylebox("panel", "PanelContainer", _panel_box())
	theme.set_stylebox("background", "ProgressBar", _button_box(Color("0a1521"), Color("263b49"), 2))
	theme.set_stylebox("fill", "ProgressBar", _button_box(COLOR_GOLD, Color("ffe29a"), 2))
	theme.set_color("font_color", "CheckButton", COLOR_TEXT)
	theme.set_font_size("font_size", "CheckButton", 30)
	return theme


static func make_accent_button(button: Button, accent: Color) -> void:
	button.add_theme_stylebox_override("normal", _button_box(accent.darkened(0.65), accent.darkened(0.2), 3))
	button.add_theme_stylebox_override("hover", _button_box(accent.darkened(0.45), accent, 4))
	button.add_theme_stylebox_override("pressed", _button_box(accent, accent.lightened(0.2), 4))
	button.add_theme_stylebox_override("focus", _button_box(accent.darkened(0.5), Color.WHITE, 4))


static func make_signal_button(button: Button, accent: Color) -> void:
	make_accent_button(button, accent)
	button.add_theme_color_override("font_pressed_color", COLOR_INK)
	button.add_theme_font_size_override("font_size", 28)


static func _panel_box() -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(COLOR_PANEL, 0.92)
	style.border_color = Color("2a4558")
	style.set_border_width_all(2)
	style.set_corner_radius_all(22)
	style.content_margin_left = 22.0
	style.content_margin_right = 22.0
	style.content_margin_top = 16.0
	style.content_margin_bottom = 16.0
	return style


static func _button_box(background: Color, border: Color, border_width: int) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(18)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 10.0
	style.content_margin_bottom = 10.0
	return style
