extends Node2D

@export var tex_on: Texture2D
@onready var sprite: Sprite2D = $Sprite2D
var active: bool = false

func activate() -> void:
	if active:
		return
	active = true
	if tex_on:
		sprite.texture = tex_on
	GameState.power_on = true
	Events.dialog_requested.emit("SISTEM", ["PANEL DAYA AKTIF! LISTRIK UTAMA LAB KEMBALI MENYALA."])
	Events.power_restored.emit()

func set_powered(val: bool) -> void:
	if val:
		activate()
