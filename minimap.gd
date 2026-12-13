extends CanvasLayer
# Mini map: tata letak lab + nama ruangan. Tekan M untuk menyembunyikan / menampilkan.
# Dibuat dari TileMap FloorLayer & WallLayer, jadi otomatis mengikuti perubahan denah.

const CELL := 32.0                 # ukuran 1 tile di dunia game (piksel)
const S := 8.0                     # ukuran 1 tile di mini map (piksel layar)
const PAD := 6.0
const ORIGIN := Vector2(12, 88)    # pojok kiri-atas mini map (tepat di bawah panel objective)
const FONT_SIZE := 6

const COL_BG := Color(0.0, 0.0, 0.0, 0.65)
const COL_BORDER := Color(0.45, 0.55, 0.7, 0.9)
const COL_FLOOR := Color(0.12, 0.16, 0.22, 0.95)
const COL_WALL := Color(0.38, 0.45, 0.58, 1.0)
const COL_TEXT := Color(0.85, 0.92, 1.0)
const COL_TEXT_HERE := Color(1.0, 0.88, 0.4)
const COL_PLAYER := Color(0.3, 1.0, 0.4)

# Ruangan: nama + area (x, y, lebar, tinggi) dalam satuan tile.
# Urutan = prioritas deteksi. Tile lantai di luar semua area dianggap "LAB UTAMA".
var rooms := [
	{"name": "MAINTENANCE", "rect": Rect2i(1, 2, 6, 4)},
	{"name": "GENERATOR", "rect": Rect2i(6, 8, 6, 3)},
	{"name": "GUDANG", "rect": Rect2i(25, 6, 4, 4)},
	{"name": "AIRLOCK", "rect": Rect2i(21, -5, 3, 7)},
	{"name": "KONTROL", "rect": Rect2i(20, 2, 6, 3)},
	{"name": "LAB UTAMA", "rect": Rect2i(8, 2, 12, 6)},
]

var floor_layer: TileMapLayer
var wall_layer: TileMapLayer
var player: Node2D

var _canvas: Control
var _font: Font
var _bounds: Rect2i
var _floor_cells: Array[Vector2i]
var _wall_cells: Array[Vector2i]

func _ready() -> void:
	layer = 1
	_font = load("res://fonts/Silkscreen/Silkscreen-Regular.ttf")
	_floor_cells = floor_layer.get_used_cells()
	_wall_cells = wall_layer.get_used_cells()
	_bounds = floor_layer.get_used_rect().merge(wall_layer.get_used_rect())

	_canvas = Control.new()
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.size = Vector2(_bounds.size) * S + Vector2(PAD, PAD) * 2.0
	var margin := 12.0
	_canvas.position = Vector2(get_viewport().get_visible_rect().size.x - _canvas.size.x - margin, margin)
	_canvas.size = Vector2(_bounds.size) * S + Vector2(PAD, PAD) * 2.0
	_canvas.draw.connect(_draw_map)
	add_child(_canvas)

func _process(_delta: float) -> void:
	if _canvas.visible:
		_canvas.queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		_canvas.visible = not _canvas.visible

func _cell_pos(cell: Vector2) -> Vector2:
	return (cell - Vector2(_bounds.position)) * S + Vector2(PAD, PAD)

func _room_name_at(world_pos: Vector2) -> String:
	var cell := Vector2i((world_pos / CELL).floor())
	for room in rooms:
		if room["rect"].has_point(cell):
			return room["name"]
	return "LAB UTAMA"

func _draw_map() -> void:
	var full := Rect2(Vector2.ZERO, _canvas.size)
	_canvas.draw_rect(full, COL_BG)
	_canvas.draw_rect(full, COL_BORDER, false, 1.0)

	for c in _floor_cells:
		_canvas.draw_rect(Rect2(_cell_pos(Vector2(c)), Vector2(S, S)), COL_FLOOR)
	for c in _wall_cells:
		_canvas.draw_rect(Rect2(_cell_pos(Vector2(c)), Vector2(S, S)), COL_WALL)

	var here := ""
	if is_instance_valid(player):
		here = _room_name_at(player.global_position)

	# Nama ruangan (ruangan tempat pemain berada berwarna kuning)
	for room in rooms:
		var r: Rect2i = room["rect"]
		var center := _cell_pos(Vector2(r.position) + Vector2(r.size) * 0.5)
		var col := COL_TEXT_HERE if room["name"] == here else COL_TEXT
		_canvas.draw_string(_font, center + Vector2(-60.0, FONT_SIZE * 0.4), room["name"],
				HORIZONTAL_ALIGNMENT_CENTER, 120.0, FONT_SIZE, col)

	# Posisi pemain (berkedip)
	if is_instance_valid(player):
		var p := _cell_pos(player.global_position / CELL)
		var blink := 0.6 + 0.4 * sin(Time.get_ticks_msec() / 150.0)
		_canvas.draw_circle(p, 3.0, Color(0, 0, 0, 0.8))
		_canvas.draw_circle(p, 2.0, Color(COL_PLAYER, blink))
