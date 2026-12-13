extends Control

const NEON := Color("4fe0f0")
const DARK := Color("050d1f")
const DARK_HOVER := Color("0a2a40")

@onready var start_btn: Button = $VBoxContainer/StartButton
@onready var settings_btn: Button = $VBoxContainer/SettingsButton
@onready var quit_btn: Button = $VBoxContainer/QuitButton

@onready var confirm: Control = $ConfirmQuit
@onready var yes_btn: Button = $ConfirmQuit/Panel/VBoxContainer/HBoxContainer/YesButton
@onready var no_btn: Button = $ConfirmQuit/Panel/VBoxContainer/HBoxContainer/NoButton

func _ready():
	AudioManager.play_music("menu")
	for b in [start_btn, settings_btn, quit_btn, yes_btn, no_btn]:
		_style_neon(b)
	settings_btn.pressed.connect(_on_settings_pressed)

	# tombol popup dibuat lebih kecil
	for b in [yes_btn, no_btn]:
		b.custom_minimum_size = Vector2(120, 44)
		b.pivot_offset = b.custom_minimum_size / 2.0
		
	for b in [start_btn, settings_btn, quit_btn, yes_btn, no_btn]:
		_style_neon(b)
		AudioManager.hook_button(b)

	start_btn.pressed.connect(_on_start_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)
	yes_btn.pressed.connect(func(): get_tree().quit())
	no_btn.pressed.connect(_close_confirm)

	confirm.hide()
	start_btn.grab_focus()

	# fade-in dari hitam
	var black = ColorRect.new()
	black.color = Color.BLACK
	black.set_anchors_preset(Control.PRESET_FULL_RECT)
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(black)
	create_tween().tween_property(black, "modulate:a", 0.0, 0.8)

# ---------- Popup keluar ----------

func _on_quit_pressed():
	_set_menu_focus(false)
	confirm.modulate.a = 0.0
	confirm.show()
	create_tween().tween_property(confirm, "modulate:a", 1.0, 0.15)
	no_btn.grab_focus()

func _close_confirm():
	confirm.hide()
	_set_menu_focus(true)
	quit_btn.grab_focus()

func _unhandled_input(event):
	if confirm.visible and event.is_action_pressed("ui_cancel"):
		_close_confirm()
		get_viewport().set_input_as_handled()

# ---------- Menu ----------

func _on_start_pressed():
	get_tree().change_scene_to_file("res://LoadingScreen.tscn")

func _on_settings_pressed():
	_set_menu_focus(false)
	var s = load("res://settings.tscn").instantiate()
	add_child(s)
	s.closed.connect(func():
		_set_menu_focus(true)
		settings_btn.grab_focus())

func _set_menu_focus(on: bool):
	var mode = Control.FOCUS_ALL if on else Control.FOCUS_NONE
	for b in [start_btn, settings_btn, quit_btn]:
		b.focus_mode = mode

# ---------- Gaya neon ----------

func _make_box(bg: Color, border: Color, border_w: int, glow: float) -> StyleBoxFlat:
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

func _style_neon(b: Button):
	var normal = _make_box(DARK, NEON, 2, 4)
	var focus = _make_box(DARK_HOVER, Color.WHITE, 3, 14)
	var pressed = _make_box(NEON, Color.WHITE, 3, 18)

	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", normal)
	b.add_theme_stylebox_override("focus", focus)
	b.add_theme_stylebox_override("pressed", pressed)

	b.add_theme_color_override("font_color", NEON)
	b.add_theme_color_override("font_hover_color", NEON)
	b.add_theme_color_override("font_focus_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", DARK)

	b.add_theme_font_size_override("font_size", 22)
	b.custom_minimum_size = Vector2(240, 48)

	b.pivot_offset = b.custom_minimum_size / 2.0
	b.focus_entered.connect(func(): create_tween().tween_property(b, "scale", Vector2(1.06, 1.06), 0.08))
	b.focus_exited.connect(func(): create_tween().tween_property(b, "scale", Vector2.ONE, 0.08))
