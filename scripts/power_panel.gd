extends Node2D

@export var tex_on: Texture2D
@onready var sprite: Sprite2D = $Sprite2D
@onready var switch_audio: AudioStreamPlayer2D = $SwitchAudio
@onready var panel_audio: AudioStreamPlayer2D = $PanelAudio
var active: bool = false

func activate() -> void:
	if active:
		return
	active = true
	if tex_on:
		sprite.texture = tex_on
	switch_audio.play()
	await get_tree().create_timer(0.15).timeout
	panel_audio.play()
	GameState.power_on = true
	Events.dialog_requested.emit("SISTEM", ["PANEL DAYA AKTIF! LISTRIK UTAMA LAB KEMBALI MENYALA."])
	Events.power_restored.emit()

func set_powered(val: bool) -> void:
	if val:
		activate()
