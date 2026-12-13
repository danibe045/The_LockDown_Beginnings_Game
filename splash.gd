extends Control

const NEXT_SCENE = "res://main_menu.tscn"

# Area pintu dalam rasio gambar (0 sampai 1), sesuaikan kalau kurang pas
const DOOR_RECT = Rect2(0.28, 0.35, 0.44, 0.60)
const ZOOM_TARGET = Vector2(0.5, 0.52)  # titik tujuan zoom

@onready var bg: TextureRect = $Background
@onready var glow: TextureRect = $Background/Glow
@onready var prompt: Label = $PromptLabel
@onready var fade: ColorRect = $Fade

var started := false

func _ready():
	fade.color = Color(0, 0, 0, 0)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE

	await get_tree().process_frame
	bg.pivot_offset = bg.size * ZOOM_TARGET
	
	_setup_glow()
	# posisikan cahaya di area pintu
	glow.position = bg.size * DOOR_RECT.position
	glow.size = bg.size * DOOR_RECT.size
	glow.modulate.a = 0.0

	# teks berkedip
	var blink = create_tween().set_loops()
	blink.tween_property(prompt, "modulate:a", 0.2, 0.8)
	blink.tween_property(prompt, "modulate:a", 1.0, 0.8)
	AudioManager.play_music("menu", 2.0)

func _setup_glow():
	var g = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	g.colors = PackedColorArray([
		Color(0.75, 0.97, 1.0, 1.0),
		Color(0.30, 0.88, 0.94, 0.45),
		Color(0.30, 0.88, 0.94, 0.0)
	])

	var tex = GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 256
	tex.height = 256

	glow.texture = tex
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_SCALE

	var mat = CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = mat

func _unhandled_input(event):
	if started:
		return
	var pressed_key = event is InputEventKey and event.pressed and not event.echo
	var pressed_mouse = event is InputEventMouseButton and event.pressed
	if pressed_key or pressed_mouse:
		started = true
		_play_intro()

func _play_intro():
	prompt.hide()
	AudioManager.play_sfx("door")

	var t = create_tween().set_parallel(true)

	# 1. zoom ke pintu (0 - 3 detik)
	t.tween_property(bg, "scale", Vector2(3.5, 3.5), 3.0)\
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)

	# 2. cahaya muncul dari balik pintu (mulai detik 0.8)
	t.tween_property(glow, "modulate:a", 0.9, 1.5)\
		.set_delay(0.8).set_trans(Tween.TRANS_SINE)

	# 3. layar menggelap (mulai detik 2.2)
	t.tween_property(fade, "color:a", 1.0, 0.8).set_delay(2.2)

	await t.finished
	await get_tree().create_timer(0.4).timeout  # jeda gelap sebentar
	get_tree().change_scene_to_file(NEXT_SCENE)
