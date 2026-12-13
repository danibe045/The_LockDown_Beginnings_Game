extends Sprite2D

@export_enum("h", "v", "corner") var orientation: String = "h"
@export var start_error_red: bool = false

var tex_off: Texture2D
var tex_on: Texture2D

func _ready() -> void:
	match orientation:
		"h":
			tex_off = preload("res://art/chp2/puzzle_objects/floor_cable_h_red.png") if start_error_red else preload("res://art/chp2/puzzle_objects/floor_cable_h_off.png")
			tex_on = preload("res://art/chp2/puzzle_objects/floor_cable_h_cyan.png")
		"v":
			tex_off = preload("res://art/chp2/puzzle_objects/floor_cable_v_off.png")
			tex_on = preload("res://art/chp2/puzzle_objects/floor_cable_v_cyan.png")
		"corner":
			tex_off = preload("res://art/chp2/puzzle_objects/floor_cable_corner_off.png")
			tex_on = preload("res://art/chp2/puzzle_objects/floor_cable_corner_cyan.png")
	set_powered(false)

func set_powered(active: bool) -> void:
	texture = tex_on if active else tex_off
