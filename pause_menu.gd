extends CanvasLayer

@onready var root: Control = $Root
@onready var resume_btn: Button = $Root/Panel/VBoxContainer/ResumeButton
@onready var settings_btn: Button = $Root/Panel/VBoxContainer/SettingsButton
@onready var menu_btn: Button = $Root/Panel/VBoxContainer/MenuButton

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	root.hide()

	for b in [resume_btn, settings_btn, menu_btn]:
		Neon.style_button(b)

	resume_btn.pressed.connect(_resume)
	settings_btn.pressed.connect(_open_settings)
	menu_btn.pressed.connect(_to_menu)

func _unhandled_input(event):
	if event.is_action_pressed("pause"):
		if get_tree().paused:
			_resume()
		else:
			_pause()
		get_viewport().set_input_as_handled()

func _pause():
	get_tree().paused = true
	root.show()
	resume_btn.grab_focus()

func _resume():
	get_tree().paused = false
	root.hide()

func _open_settings():
	_set_buttons_focus(false)
	var s = load("res://settings.tscn").instantiate()
	root.add_child(s)
	s.closed.connect(func():
		_set_buttons_focus(true)
		settings_btn.grab_focus())

func _set_buttons_focus(on: bool):
	var mode = Control.FOCUS_ALL if on else Control.FOCUS_NONE
	for b in [resume_btn, settings_btn, menu_btn]:
		b.focus_mode = mode

func _to_menu():
	get_tree().paused = false   # wajib, kalau tidak menu utama ikut beku
	get_tree().change_scene_to_file("res://main_menu.tscn")
