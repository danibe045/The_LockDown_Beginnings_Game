class_name Neon

const NEON := Color("4fe0f0")
const DARK := Color("050d1f")
const DARK_HOVER := Color("0a2a40")

static func make_box(bg: Color, border: Color, border_w: int, glow: float) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(0)
	s.shadow_color = Color(border, 0.55)
	s.shadow_size = int(glow)
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s

static func style_button(b: Button, width: float = 240.0):
	var normal = make_box(DARK, NEON, 2, 4)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", normal)
	b.add_theme_stylebox_override("focus", make_box(DARK_HOVER, Color.WHITE, 3, 14))
	b.add_theme_stylebox_override("pressed", make_box(NEON, Color.WHITE, 3, 18))
	b.add_theme_color_override("font_color", NEON)
	b.add_theme_color_override("font_hover_color", NEON)
	b.add_theme_color_override("font_focus_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", DARK)
	b.add_theme_font_size_override("font_size", 22)
	b.custom_minimum_size = Vector2(width, 48)
	b.custom_minimum_size = Vector2(width, 48)
	AudioManager.hook_button(b)

static func style_slider(s: HSlider):
	var track = make_box(DARK, NEON, 1, 0)
	track.content_margin_top = 4
	track.content_margin_bottom = 4
	s.add_theme_stylebox_override("slider", track)
	s.add_theme_stylebox_override("grabber_area", make_box(NEON, NEON, 0, 6))
	s.add_theme_stylebox_override("grabber_area_highlight", make_box(Color.WHITE, Color.WHITE, 0, 10))
