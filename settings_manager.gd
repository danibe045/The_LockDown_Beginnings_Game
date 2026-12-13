extends Node

const SAVE_PATH = "user://settings.cfg"

var volume: float = 0.8
var fullscreen: bool = false

func _ready():
	load_settings()
	apply()

func load_settings():
	var cfg = ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return  # file belum ada, pakai nilai bawaan
	volume = cfg.get_value("audio", "master", 0.8)
	fullscreen = cfg.get_value("video", "fullscreen", false)

func save_settings():
	var cfg = ConfigFile.new()
	cfg.set_value("audio", "master", volume)
	cfg.set_value("video", "fullscreen", fullscreen)
	cfg.save(SAVE_PATH)

func apply():
	set_volume(volume)
	set_fullscreen(fullscreen)

func set_volume(v: float):
	volume = v
	AudioServer.set_bus_volume_db(0, linear_to_db(v))
	AudioServer.set_bus_mute(0, v <= 0.0)

func set_fullscreen(on: bool):
	fullscreen = on
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)
