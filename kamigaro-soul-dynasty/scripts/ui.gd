extends RefCounted
## Petits utilitaires d'interface (police Kenney, boutons stylés).

const CRIMSON := Color(0.78, 0.09, 0.16)
const GOLD := Color(1.0, 0.82, 0.38)
const IVORY := Color(0.96, 0.93, 0.86)
const MIDNIGHT := Color(0.05, 0.04, 0.12)


static func label(text: String, size: int = 28, color: Color = IVORY, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", maxi(2, size / 10))
	if Game.ui_font != null:
		l.add_theme_font_override("font", Game.ui_font)
	return l


static func box(bg: Color, border: Color, radius: int = 10, bw: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb


static func button(text: String, size: int = 28, accent: Color = CRIMSON) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 64)
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", IVORY)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", GOLD)
	if Game.ui_font != null:
		b.add_theme_font_override("font", Game.ui_font)
	b.add_theme_stylebox_override("normal", box(Color(0.08, 0.06, 0.16, 0.86), accent.darkened(0.1)))
	b.add_theme_stylebox_override("hover", box(accent.darkened(0.45), accent.lightened(0.2)))
	b.add_theme_stylebox_override("pressed", box(accent.darkened(0.2), GOLD))
	b.pressed.connect(func(): Sfx.play("button_click_01", -6.0))
	return b


static func panel(accent: Color = CRIMSON) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(Color(0.04, 0.03, 0.10, 0.92), accent, 14, 3))
	return p


static func full_rect(c: Control) -> void:
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
