extends Control

signal closed

@onready var slider: HSlider = $Panel/VBoxContainer/VolumeSlider
@onready var fs_check: CheckButton = $Panel/VBoxContainer/FullscreenCheck
@onready var back_btn: Button = $Panel/VBoxContainer/BackButton

func _ready():
	Neon.style_button(back_btn)
	Neon.style_slider(slider)
	for c in [$Panel/VBoxContainer/VolumeLabel, fs_check]:
		c.add_theme_color_override("font_color", Neon.NEON)
		c.add_theme_color_override("font_focus_color", Color.WHITE)
		c.add_theme_font_size_override("font_size", 20)

	# tampilkan nilai saat ini (tanpa memicu sinyal)
	slider.set_value_no_signal(SettingsManager.volume)
	fs_check.set_pressed_no_signal(SettingsManager.fullscreen)

	slider.value_changed.connect(SettingsManager.set_volume)
	fs_check.toggled.connect(SettingsManager.set_fullscreen)
	back_btn.pressed.connect(_close)

	slider.grab_focus()

func _close():
	SettingsManager.save_settings()
	closed.emit()
	queue_free()

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		_close()
		get_viewport().set_input_as_handled()
