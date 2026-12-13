extends Control

signal puzzle_solved
signal puzzle_closed

# Arah bitmask: UP=1, RIGHT=2, DOWN=4, LEFT=8
const UP := 1
const RIGHT := 2
const DOWN := 4
const LEFT := 8

# Tipe tile & koneksi dasar (rotasi 0 derajat)
const BASE_CONNECTIONS := {
	"straight": LEFT | RIGHT,
	"corner": UP | RIGHT,
	"tjunction": LEFT | RIGHT | DOWN,
	"cross": UP | RIGHT | DOWN | LEFT,
	"source": RIGHT,
	"target": LEFT
}

# Definisi grid 4x5 (baris 0..3, kolom 0..4)
var grid_types := [
	["source",   "corner",    "straight",  "corner",   "empty"],
	["empty",    "straight",  "corner",    "tjunction","corner"],
	["corner",   "tjunction", "cross",     "straight", "straight"],
	["straight", "corner",    "straight",  "corner",   "target"]
]

var rotations: Array = []   # 0, 1, 2, 3 (x 90 derajat)
var powered: Array = []
var buttons: Array = []
var is_solving: bool = false

@onready var grid_container: GridContainer = $Board/GridContainer
@onready var status_label: Label = $Board/StatusLabel
@onready var sfx_rotate: AudioStreamPlayer = $SFXRotate

var textures := {
	"straight_off": preload("res://art/chp2/puzzle_objects/route_pipe_straight_off.png"),
	"straight_on":  preload("res://art/chp2/puzzle_objects/route_pipe_straight_on.png"),
	"corner_off":   preload("res://art/chp2/puzzle_objects/route_pipe_corner_off.png"),
	"corner_on":    preload("res://art/chp2/puzzle_objects/route_pipe_corner_on.png"),
	"tjunction_off":preload("res://art/chp2/puzzle_objects/route_pipe_tjunction_off.png"),
	"tjunction_on": preload("res://art/chp2/puzzle_objects/route_pipe_tjunction_on.png"),
	"cross_off":    preload("res://art/chp2/puzzle_objects/route_pipe_cross_off.png"),
	"cross_on":     preload("res://art/chp2/puzzle_objects/route_pipe_cross_on.png"),
	"source_on":    preload("res://art/chp2/puzzle_objects/route_node_source.png"),
	"target_off":   preload("res://art/chp2/puzzle_objects/route_node_target_off.png"),
	"target_on":    preload("res://art/chp2/puzzle_objects/route_node_target_on.png")
}

func _ready() -> void:
	visible = false
	_build_grid()

func open_puzzle() -> void:
	is_solving = false
	visible = true
	await get_tree().process_frame
	_randomize_rotations()
	_evaluate_network()

func _unhandled_input(event: InputEvent) -> void:
	if visible and not is_solving and event.is_action_pressed("ui_cancel"):
		visible = false
		puzzle_closed.emit()

func _build_grid() -> void:
	grid_container.columns = 5
	for r in range(4):
		rotations.append([])
		powered.append([])
		buttons.append([])
		for c in range(5):
			rotations[r].append(0)
			powered[r].append(false)
			var btn := TextureButton.new()
			btn.custom_minimum_size = Vector2(64, 64)
			btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
			btn.pivot_offset = Vector2(32, 32)
			btn.focus_mode = Control.FOCUS_NONE
			btn.pressed.connect(_on_tile_clicked.bind(r, c))
			grid_container.add_child(btn)
			buttons[r].append(btn)

func _randomize_rotations() -> void:
	var attempts := 0
	while attempts < 20:
		attempts += 1
		for r in range(4):
			for c in range(5):
				var t: String = grid_types[r][c]
				if t in ["source", "target", "empty"]:
					rotations[r][c] = 0
				else:
					rotations[r][c] = randi() % 4
		_compute_power()
		if not powered[3][4]:
			break

func _on_tile_clicked(r: int, c: int) -> void:
	if is_solving:
		return
	var t: String = grid_types[r][c]
	if t in ["source", "target", "empty"]:
		return
	sfx_rotate.play()
	rotations[r][c] = (rotations[r][c] + 1) % 4
	_evaluate_network()

func _get_rotated_mask(r: int, c: int) -> int:
	var t: String = grid_types[r][c]
	if t == "empty":
		return 0
	var mask: int = BASE_CONNECTIONS[t]
	for _i in range(rotations[r][c]):
		var next_mask := 0
		if mask & UP: next_mask |= RIGHT
		if mask & RIGHT: next_mask |= DOWN
		if mask & DOWN: next_mask |= LEFT
		if mask & LEFT: next_mask |= UP
		mask = next_mask
	return mask

func _compute_power() -> void:
	for r in range(4):
		for c in range(5):
			powered[r][c] = false

	var queue: Array[Vector2i] = [Vector2i(0, 0)]
	powered[0][0] = true

	var dirs := [
		[Vector2i(-1, 0), UP, DOWN],
		[Vector2i(0, 1),  RIGHT, LEFT],
		[Vector2i(1, 0),  DOWN, UP],
		[Vector2i(0, -1), LEFT, RIGHT]
	]

	while queue.size() > 0:
		var curr: Vector2i = queue.pop_front()
		var curr_mask := _get_rotated_mask(curr.x, curr.y)
		for d in dirs:
			var nxt: Vector2i = curr + d[0]
			if nxt.x < 0 or nxt.x >= 4 or nxt.y < 0 or nxt.y >= 5:
				continue
			if powered[nxt.x][nxt.y]:
				continue
			var nxt_mask := _get_rotated_mask(nxt.x, nxt.y)
			if (curr_mask & d[1]) != 0 and (nxt_mask & d[2]) != 0:
				powered[nxt.x][nxt.y] = true
				queue.append(nxt)

func _evaluate_network() -> void:
	_compute_power()
	_refresh_visuals()

	if powered[3][4]:
		is_solving = true
		status_label.text = "SIGNAL ROUTE: 100% CONNECTED"
		await get_tree().create_timer(0.8).timeout
		visible = false
		is_solving = false
		puzzle_solved.emit()
	else:
		status_label.text = "ROUTING INCOMPLETE - CLICK NODES TO ALIGN"

func _refresh_visuals() -> void:
	for r in range(4):
		for c in range(5):
			var t: String = grid_types[r][c]
			var btn: TextureButton = buttons[r][c]
			if t == "empty":
				btn.texture_normal = null
				continue
			btn.pivot_offset = btn.size * 0.5
			var state_suffix := "_on" if powered[r][c] else "_off"
			if t == "source":
				state_suffix = "_on"
			btn.texture_normal = textures[t + state_suffix]
			btn.rotation_degrees = rotations[r][c] * 90.0
