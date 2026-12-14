extends Control

const NEON := Color("4fe0f0")
const DARK := Color("050d1f")
const DARK_HOVER := Color("0a2a40")

@onready var start_btn: Button = $VBoxContainer/StartButton
@onready var settings_btn: Button = $VBoxContainer/SettingsButton
@onready var quit_btn: Button = $VBoxContainer/QuitButton

var continue_btn: Button = null   # hanya ada kalau sudah ada progres tersimpan
var restart_btn: Button = null    # "Mulai Lagi" (hapus progres), juga hanya kalau ada progres

@onready var confirm: Control = $ConfirmQuit
@onready var yes_btn: Button = $ConfirmQuit/Panel/VBoxContainer/HBoxContainer/YesButton
@onready var no_btn: Button = $ConfirmQuit/Panel/VBoxContainer/HBoxContainer/NoButton
@onready var confirm_label: Label = $ConfirmQuit/Panel/VBoxContainer/Label

var _confirm_action: Callable = func(): get_tree().quit()
var _confirm_origin: Button = null   # tombol yang kembali difokuskan saat popup ditutup

func _ready():
	for b in [start_btn, settings_btn, quit_btn, yes_btn, no_btn]:
		_style_neon(b)
	settings_btn.pressed.connect(_on_settings_pressed)

	# tombol popup dibuat lebih kecil
	for b in [yes_btn, no_btn]:
		b.custom_minimum_size = Vector2(120, 44)
		b.pivot_offset = b.custom_minimum_size / 2.0

	start_btn.pressed.connect(_on_start_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)
	yes_btn.pressed.connect(func(): _confirm_action.call())
	no_btn.pressed.connect(_close_confirm)

	_setup_continue_button()

	confirm.hide()
	(continue_btn if continue_btn else start_btn).grab_focus()

	# fade-in dari hitam
	var black = ColorRect.new()
	black.color = Color.BLACK
	black.set_anchors_preset(Control.PRESET_FULL_RECT)
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(black)
	create_tween().tween_property(black, "modulate:a", 0.0, 0.8)

# ---------- Popup keluar ----------

func _on_quit_pressed():
	_open_confirm("Keluar dari game?", func(): get_tree().quit(), quit_btn)

func _on_restart_pressed():
	_open_confirm("Hapus progres dan\nmulai dari awal?", _restart_game, restart_btn)

func _restart_game():
	SaveData.clear()
	SaveData.pending_scene = ""
	get_tree().change_scene_to_file("res://LoadingScreen.tscn")

func _open_confirm(text: String, action: Callable, origin: Button):
	confirm_label.text = text
	_confirm_action = action
	_confirm_origin = origin
	_set_menu_focus(false)
	confirm.modulate.a = 0.0
	confirm.show()
	create_tween().tween_property(confirm, "modulate:a", 1.0, 0.15)
	no_btn.grab_focus()

func _close_confirm():
	confirm.hide()
	_set_menu_focus(true)
	(_confirm_origin if _confirm_origin else quit_btn).grab_focus()

func _unhandled_input(event):
	if confirm.visible and event.is_action_pressed("ui_cancel"):
		_close_confirm()
		get_viewport().set_input_as_handled()

# ---------- Menu ----------

func _setup_continue_button():
	var chapter := SaveData.get_chapter()
	if chapter < 2:
		return
	continue_btn = Button.new()
	continue_btn.text = "Lanjutkan (Ch. %d)" % chapter
	_style_neon(continue_btn)
	continue_btn.pressed.connect(_on_continue_pressed)
	$VBoxContainer.add_child(continue_btn)
	$VBoxContainer.move_child(continue_btn, 0)

	restart_btn = Button.new()
	restart_btn.text = "Mulai Lagi"
	_style_neon(restart_btn)
	restart_btn.pressed.connect(_on_restart_pressed)
	$VBoxContainer.add_child(restart_btn)
	$VBoxContainer.move_child(restart_btn, start_btn.get_index() + 1)

func _on_continue_pressed():
	SaveData.pending_scene = SaveData.scene_for(SaveData.get_chapter())
	get_tree().change_scene_to_file("res://LoadingScreen.tscn")

func _on_start_pressed():
	SaveData.pending_scene = ""   # Mulai = dari Chapter 1 (progres tersimpan tidak dihapus)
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
	for b in [start_btn, settings_btn, quit_btn, continue_btn, restart_btn]:
		if b:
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
