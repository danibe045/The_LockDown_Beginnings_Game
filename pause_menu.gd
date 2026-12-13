extends CanvasLayer
# Menu jeda. Tekan Esc untuk membuka / menutup.
# Hanya bisa dibuka saat pemain bebas bergerak: dialog, puzzle, dan cutscene
# semuanya mengunci player.can_move, jadi Esc di sana tetap berfungsi seperti biasa
# (menutup puzzle/keypad) dan tidak memunculkan menu jeda.
#
# Pasang di scene game:
#   var pause_menu := preload("res://PauseMenu.tscn").instantiate()
#   pause_menu.player = $Player
#   add_child(pause_menu)   # tambahkan paling akhir agar Esc diperiksa lebih dulu

const MENU_SCENE := "res://main_menu.tscn"
const SETTINGS_SCENE := "res://Settings.tscn"

var player: Node = null

@onready var root: Control = $Root
@onready var panel: Control = $Root/Panel
@onready var box: VBoxContainer = $Root/Panel/VBoxContainer
@onready var resume_btn: Button = $Root/Panel/VBoxContainer/ResumeButton
@onready var settings_btn: Button = $Root/Panel/VBoxContainer/SettingsButton
@onready var menu_btn: Button = $Root/Panel/VBoxContainer/MenuButton

var _settings: Control = null
var _confirm_menu := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # tetap jalan saat game di-pause
	root.hide()

	#var title := Label.new()
	#title.text = "JEDA"
	#title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	#title.add_theme_color_override("font_color", Neon.NEON)
	#title.add_theme_font_size_override("font_size", 28)
	#box.add_child(title)
	#box.move_child(title, 0)

	for b in [resume_btn, settings_btn, menu_btn]:
		Neon.style_button(b)
	resume_btn.pressed.connect(_resume)
	settings_btn.pressed.connect(_open_settings)
	menu_btn.pressed.connect(_on_menu_pressed)
	menu_btn.focus_exited.connect(_reset_menu_confirm)

func _exit_tree() -> void:
	if get_tree():
		get_tree().paused = false

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	if _settings != null:
		return   # layar pengaturan menangani Esc-nya sendiri
	if root.visible:
		_resume()
	elif _can_pause():
		_pause()
	else:
		return
	get_viewport().set_input_as_handled()

func _can_pause() -> bool:
	if player == null or not is_instance_valid(player):
		return true
	var movable = player.get("can_move")
	return movable == null or movable

func _pause() -> void:
	get_tree().paused = true
	_reset_menu_confirm()
	root.show()
	resume_btn.grab_focus()

func _resume() -> void:
	root.hide()
	get_tree().paused = false

func _open_settings() -> void:
	panel.hide()
	_settings = load(SETTINGS_SCENE).instantiate()
	add_child(_settings)
	_settings.closed.connect(func():
		_settings = null
		panel.show()
		settings_btn.grab_focus())

func _on_menu_pressed() -> void:
	if not _confirm_menu:
		_confirm_menu = true
		menu_btn.text = "Yakin? Klik lagi"
		return
	get_tree().paused = false
	get_tree().change_scene_to_file(MENU_SCENE)

func _reset_menu_confirm() -> void:
	_confirm_menu = false
	menu_btn.text = "Kembali ke Menu"
