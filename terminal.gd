extends Node2D

@export var tex_off: Texture2D
@export var tex_insert: Texture2D
@export var tex_verifying: Texture2D
@export var tex_granted: Texture2D
@export var pixel_font: Font 

@onready var sprite: Sprite2D = $Sprite2D
@onready var unlock_audio: AudioStreamPlayer2D = $UnlockAudio
@onready var denied_audio: AudioStreamPlayer2D = $DeniedAudio

var busy: bool = false
var unlocked: bool = false
var pin_input: String = ""
var pin_layer: CanvasLayer
var pin_display: Label

func _ready() -> void:
	add_to_group("powered")
	sprite.texture = tex_off
	$Interactable.interacted.connect(_on_interacted)

func set_powered(on: bool) -> void:
	if busy or unlocked:
		return
	sprite.texture = tex_insert if on else tex_off

func _on_interacted(_player: Node) -> void:
	if busy or unlocked:
		return
	if not GameState.power_on:
		Events.dialog_requested.emit("SISTEM", ["Terminal tidak merespons."])
		return
	if not GameState.is_server_active:
		denied_audio.play()
		Events.dialog_requested.emit("TERMINAL", ["KONEKSI SERVER TERPUTUS. AKTIFKAN SERVER RACK TERLEBIH DAHULU."])
		return
	if not GameState.has_access_disk:
		denied_audio.play()
		Events.dialog_requested.emit("TERMINAL", ["INSERT ACCESS DEVICE"])
		return

	_buka_keypad_pin()

func _input(event: InputEvent) -> void:
	if not pin_layer or not is_instance_valid(pin_layer):
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_tutup_keypad_pin()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_BACKSPACE:
			_on_tombol_pin("CLR")
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			_on_tombol_pin("OK")
			get_viewport().set_input_as_handled()
		elif event.keycode >= KEY_0 and event.keycode <= KEY_9:
			_on_tombol_pin(str(event.keycode - KEY_0))
			get_viewport().set_input_as_handled()
		elif event.keycode >= KEY_KP_0 and event.keycode <= KEY_KP_9:
			_on_tombol_pin(str(event.keycode - KEY_KP_0))
			get_viewport().set_input_as_handled()

func _buka_keypad_pin() -> void:
	if pin_layer:
		return
	pin_input = ""

	pin_layer = CanvasLayer.new()
	pin_layer.layer = 20
	add_child(pin_layer)

	# Latar gelap tipis di belakang popup agar fokus ke keypad
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.02, 0.04, 0.08, 0.65)
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	pin_layer.add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	pin_layer.add_child(center)

	# Bingkai utama terminal sci-fi
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(156, 175)
	panel.add_theme_stylebox_override("panel", _buat_box(
		Color(0.06, 0.09, 0.15, 0.96),
		Color(0.22, 0.78, 0.96, 1.0), 2, 2, 8
	))
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 5)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "AIRLOCK SECURITY"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 9)
	title.add_theme_color_override("font_color", Color(0.45, 0.88, 1.0))
	if pixel_font:
		title.add_theme_font_override("font", pixel_font)
	vbox.add_child(title)

	# Kotak layar LCD angka PIN
	var lcd_box := PanelContainer.new()
	lcd_box.add_theme_stylebox_override("panel", _buat_box(
		Color(0.02, 0.04, 0.07, 1.0),
		Color(0.15, 0.45, 0.6, 1.0), 1, 1, 4
	))
	vbox.add_child(lcd_box)

	pin_display = Label.new()
	pin_display.text = "----"
	pin_display.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pin_display.add_theme_font_size_override("font_size", 13)
	pin_display.add_theme_color_override("font_color", Color(0.3, 1.0, 0.75))
	if pixel_font:
		pin_display.add_theme_font_override("font", pixel_font)
	lcd_box.add_child(pin_display)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	vbox.add_child(grid)

	for tombol in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "CLR", "0", "OK"]:
		var btn := Button.new()
		btn.text = tombol
		btn.custom_minimum_size = Vector2(42, 22)
		btn.add_theme_font_size_override("font_size", 9)
		if pixel_font:
			btn.add_theme_font_override("font", pixel_font)

		var warna_bg := Color(0.11, 0.16, 0.25)
		var warna_border := Color(0.25, 0.55, 0.75)
		var warna_teks := Color(0.9, 0.95, 1.0)

		if tombol == "CLR":
			warna_bg = Color(0.28, 0.1, 0.12)
			warna_border = Color(0.85, 0.3, 0.35)
			warna_teks = Color(1.0, 0.75, 0.75)
		elif tombol == "OK":
			warna_bg = Color(0.08, 0.26, 0.24)
			warna_border = Color(0.25, 0.9, 0.7)
			warna_teks = Color(0.75, 1.0, 0.9)

		btn.add_theme_stylebox_override("normal", _buat_box(warna_bg, warna_border, 1, 1, 2))
		btn.add_theme_stylebox_override("hover", _buat_box(warna_bg.lightened(0.18), warna_border.lightened(0.2), 1, 1, 2))
		btn.add_theme_stylebox_override("pressed", _buat_box(warna_border, Color.WHITE, 1, 1, 2))
		btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		btn.add_theme_color_override("font_color", warna_teks)

		btn.pressed.connect(_on_tombol_pin.bind(tombol))
		grid.add_child(btn)

	var btn_tutup := Button.new()
	btn_tutup.text = "TUTUP [ESC]"
	btn_tutup.add_theme_font_size_override("font_size", 8)
	if pixel_font:
		btn_tutup.add_theme_font_override("font", pixel_font)
	btn_tutup.add_theme_stylebox_override("normal", _buat_box(Color(0.08, 0.1, 0.14), Color(0.35, 0.4, 0.5), 1, 1, 2))
	btn_tutup.add_theme_stylebox_override("hover", _buat_box(Color(0.16, 0.2, 0.28), Color(0.6, 0.7, 0.8), 1, 1, 2))
	btn_tutup.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn_tutup.add_theme_color_override("font_color", Color(0.7, 0.78, 0.88))
	btn_tutup.pressed.connect(_tutup_keypad_pin)
	vbox.add_child(btn_tutup)

func _on_tombol_pin(tombol: String) -> void:
	if tombol == "CLR":
		pin_input = ""
	elif tombol == "OK":
		if pin_input == GameState.airlock_pin:
			_tutup_keypad_pin()
			_proses_otorisasi()
		else:
			denied_audio.play()
			pin_input = ""
			pin_display.text = "SALAH!"
			return
	else:
		if pin_input.length() < 4:
			pin_input += tombol

	pin_display.text = pin_input.rpad(4, "-")

func _tutup_keypad_pin() -> void:
	if pin_layer:
		pin_layer.queue_free()
		pin_layer = null

func _proses_otorisasi() -> void:
	busy = true
	sprite.texture = tex_verifying
	await get_tree().create_timer(1.5).timeout
	busy = false
	unlocked = true
	sprite.texture = tex_granted
	unlock_audio.play()

	Events.dialog_requested.emit("TERMINAL", ["PIN " + GameState.airlock_pin + " DITERIMA. PINTU AIRLOCK TERBUKA!"])
	Events.door_unlocked.emit()

	for body in $Interactable.get_overlapping_bodies():
		if body.is_in_group("player"):
			body.current_interactable = null
	$Interactable.set_deferred("monitoring", false)

func _buat_box(bg: Color, border: Color, border_w: int, radius: int, margin: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	return sb
