extends CanvasLayer
# Tanda tanya merah yang menunjuk target objective saat ini.
# Ditaruh di CanvasLayer supaya tidak ikut gelap oleh CanvasModulate.
# Kalau target di luar layar, tanda menempel di tepi layar sebagai penunjuk arah.

const OFFSET := Vector2(0, -44)   # jarak tanda di atas target (piksel layar)
const EDGE_MARGIN := 14.0
const BOB := 3.0
const SHOW_DELAY := 10.0   # detik tanpa kemajuan sebelum tanda muncul

var target: CanvasItem = null

var _label: Label
var _time := 0.0
var _idle := 0.0
var _last_target: CanvasItem = null

func _ready() -> void:
	layer = 1
	_label = Label.new()
	_label.text = "?"
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 18)
	_label.add_theme_color_override("font_color", Color(1.0, 0.1, 0.1))
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 5)
	_label.visible = false
	add_child(_label)

func _process(delta: float) -> void:
	if not is_instance_valid(target):
		_label.visible = false
		return
	if target != _last_target:   # objective berganti -> hitung ulang dari nol
		_last_target = target
		_idle = 0.0
	_idle += delta
	if _idle < SHOW_DELAY:
		_label.visible = false
		return
	_time += delta
	var screen := get_viewport().get_visible_rect().size
	var pos := target.get_global_transform_with_canvas().origin + OFFSET
	pos.y += sin(_time * 5.0) * BOB
	pos.x = clampf(pos.x, EDGE_MARGIN, screen.x - EDGE_MARGIN)
	pos.y = clampf(pos.y, EDGE_MARGIN, screen.y - EDGE_MARGIN)
	_label.visible = true
	_label.position = pos - _label.size * 0.5
