extends Control

signal closed

const SAVE_PATH = "user://settings.cfg"

@onready var slider: HSlider = $Panel/VBoxContainer/VolumeSlider
@onready var music_slider: HSlider = get_node_or_null("Panel/VBoxContainer/MusicSlider")
@onready var fs_check: CheckButton = $Panel/VBoxContainer/FullscreenCheck
@onready var back_btn: Button = $Panel/VBoxContainer/BackButton

func _ready() -> void:
	Neon.style_button(back_btn)
	Neon.style_slider(slider)
	if music_slider:
		Neon.style_slider(music_slider)

	var labels: Array[Control] = [$Panel/VBoxContainer/VolumeLabel, fs_check]
	var music_label: Control = get_node_or_null("Panel/VBoxContainer/MusicLabel")
	if music_label:
		labels.append(music_label)

	for c in labels:
		c.add_theme_color_override("font_color", Neon.NEON)
		c.add_theme_color_override("font_focus_color", Color.WHITE)
		c.add_theme_font_size_override("font_size", 20)

	# Muat nilai tersimpan (kalau file belum ada, pakai nilai bawaan)
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	slider.value = cfg.get_value("audio", "master", 0.8)
	if music_slider:
		music_slider.value = cfg.get_value("audio", "music", 0.8)
	fs_check.button_pressed = cfg.get_value("video", "fullscreen", false)

	slider.value_changed.connect(_on_volume)
	if music_slider:
		music_slider.value_changed.connect(_on_music_volume)
	fs_check.toggled.connect(_on_fullscreen)
	back_btn.pressed.connect(_close)

	_on_volume(slider.value)
	if music_slider:
		_on_music_volume(music_slider.value)
	_on_fullscreen(fs_check.button_pressed)
	slider.grab_focus()

func _on_volume(v: float) -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(v))
	AudioServer.set_bus_mute(0, v <= 0.0)

func _on_music_volume(v: float) -> void:
	var music_bus := AudioServer.get_bus_index("Music")
	if music_bus != -1:
		AudioServer.set_bus_volume_db(music_bus, linear_to_db(v))
		AudioServer.set_bus_mute(music_bus, v <= 0.0)

func _on_fullscreen(on: bool) -> void:
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)

func _close() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", slider.value)
	if music_slider:
		cfg.set_value("audio", "music", music_slider.value)
	cfg.set_value("video", "fullscreen", fs_check.button_pressed)
	cfg.save(SAVE_PATH)
	closed.emit()
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_close()
		get_viewport().set_input_as_handled()
