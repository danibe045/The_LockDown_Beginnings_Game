extends Control

signal cctv_sequence_finished

@onready var feed_rect: TextureRect = $Frame/FeedScreen
@onready var rec_dot: TextureRect = $Frame/RecDot
@onready var cam_label: Label = $Frame/CamLabel

var feed_clean := preload("res://art/chp2/ui_assets/cctv_feed_admin_clean.png")
var feed_shadow := preload("res://art/chp2/ui_assets/cctv_feed_admin_shadow.png")
var feed_glitch_1 := preload("res://art/chp2/ui_assets/cctv_feed_glitch_1.png")
var feed_glitch_2 := preload("res://art/chp2/ui_assets/cctv_feed_glitch_2.png")
var dot_on := preload("res://art/chp2/ui_assets/cctv_rec_dot_1.png")
var dot_off := preload("res://art/chp2/ui_assets/cctv_rec_dot_2.png")

func _ready() -> void:
	visible = false

func start_cctv_sequence() -> void:
	visible = true
	cam_label.text = "CAM-04 // ADMIN BUILDING CORRIDOR"
	rec_dot.texture = dot_on

	# 1. Tayangan lorong Gedung Administrasi bersih
	feed_rect.texture = feed_clean
	await get_tree().create_timer(1.4).timeout

	# 2. Siluet patroli misterius muncul (teaser Chapter 3)
	rec_dot.texture = dot_off
	feed_rect.texture = feed_shadow
	cam_label.text = "CAM-04 // MOTION DETECTED [!] "
	await get_tree().create_timer(1.6).timeout

	# 3. Efek glitch & statis sebelum sinyal putus
	for i in range(6):
		feed_rect.texture = feed_glitch_1 if i % 2 == 0 else feed_glitch_2
		rec_dot.texture = dot_on if i % 2 == 0 else dot_off
		cam_label.text = "ERR#0x9F // SIGNAL INTERCEPTED"
		await get_tree().create_timer(0.14).timeout

	visible = false
	cctv_sequence_finished.emit()
