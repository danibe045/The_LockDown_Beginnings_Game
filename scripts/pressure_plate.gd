extends Area2D

signal pressed
signal released

@export var tex_off: Texture2D
@export var tex_on: Texture2D

@onready var sprite: Sprite2D = $Sprite2D
var boxes_on_plate: int = 0

func _ready() -> void:
	sprite.texture = tex_off
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	# Jika pemain mendorong peti lebih dulu sebelum menyalakan generator
	if Events.has_signal("generator_started"):
		Events.generator_started.connect(_on_generator_started)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("box"):
		body.snap_to(global_position)
		body.locked = true
		boxes_on_plate += 1
		if boxes_on_plate == 1:
			sprite.texture = tex_on
			_cek_dan_alirkan_daya()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("box"):
		boxes_on_plate -= 1
		if boxes_on_plate == 0:
			sprite.texture = tex_off
			released.emit()

func _on_generator_started() -> void:
	if boxes_on_plate >= 1 and not GameState.is_power_restored:
		_cek_dan_alirkan_daya()

func _cek_dan_alirkan_daya() -> void:
	if not GameState.is_generator_started:
		Events.dialog_requested.emit("SISTEM", ["PELAT TEKAN AKTIF, TAPI GENERATOR BELUM MENYALA."])
		return
	
	if GameState.is_power_restored:
		return
	
	pressed.emit()
	GameState.is_power_restored = true
	pressed.emit()
	Events.dialog_requested.emit("SISTEM", ["SIRKUIT TERSAMBUNG! LISTRIK UTAMA LAB KEMBALI MENYALA."])
	Events.power_restored.emit()
