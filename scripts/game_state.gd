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
