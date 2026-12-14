extends Node

# Status Item
var has_keycard: bool = false
var has_wrench: bool = false
var has_fuse: bool = false
var has_access_disk: bool = false

# Status Progres Mesin
var is_maintenance_open: bool = false
var is_fuse_installed: bool = false
var is_valve_turned: bool = false
var is_generator_started: bool = false
var is_power_restored: bool = false
var is_server_active: bool = false

var power_on: bool = false
var airlock_pin: String = "1247"


func _ready() -> void:
	acak_pin()
	_muat_pengaturan()


func _muat_pengaturan() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://settings.cfg") == OK:
		var master_vol: float = cfg.get_value("audio", "master", 0.8)
		AudioServer.set_bus_volume_db(0, linear_to_db(master_vol))
		AudioServer.set_bus_mute(0, master_vol <= 0.0)

		var music_vol: float = cfg.get_value("audio", "music", 0.8)
		var music_bus := AudioServer.get_bus_index("Music")
		if music_bus != -1:
			AudioServer.set_bus_volume_db(music_bus, linear_to_db(music_vol))
			AudioServer.set_bus_mute(music_bus, music_vol <= 0.0)

		var is_fs: bool = cfg.get_value("video", "fullscreen", false)
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_FULLSCREEN if is_fs else DisplayServer.WINDOW_MODE_WINDOWED)


func acak_pin() -> void:
	airlock_pin = "%04d" % randi_range(0, 9999)


func reset() -> void:
	has_keycard = false
	has_wrench = false
	has_fuse = false
	has_access_disk = false
	is_maintenance_open = false
	is_fuse_installed = false
	is_valve_turned = false
	is_generator_started = false
	is_power_restored = false
	is_server_active = false
	power_on = false
	acak_pin()
