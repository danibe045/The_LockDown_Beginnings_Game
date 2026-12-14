extends Node2D

var is_turned: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var turn_audio: AudioStreamPlayer2D = $TurnAudio
@onready var flow_audio: AudioStreamPlayer2D = $FlowAudio

func _ready() -> void:
	$Interactable.interacted.connect(_on_interacted)

func _on_interacted(_player: Node) -> void:
	if is_turned:
		return
	
	is_turned = true
	GameState.is_valve_turned = true
	turn_audio.play()
	await get_tree().create_timer(0.5).timeout # jeda
	flow_audio.play()
	
	# Animasi katup dikencangkan (pantulan skala + terang sesaat) tanpa memutar batang pipanya
	if sprite:
		var tween := create_tween()
		tween.tween_property(sprite, "scale", Vector2(1.15, 0.88), 0.12).set_trans(Tween.TRANS_SINE)
		tween.tween_property(sprite, "scale", Vector2(0.92, 1.1), 0.12).set_trans(Tween.TRANS_SINE)
		tween.tween_property(sprite, "scale", Vector2(1.0, 1.0), 0.12).set_trans(Tween.TRANS_BACK)
		sprite.modulate = Color(1.15, 1.35, 1.15, 1.0)
	
	Events.dialog_requested.emit("SISTEM", ["KATUP PIPA DIPUTAR. TEKANAN BAHAN BAKAR MENGALIR KE GENERATOR."])
	
	if Events.has_signal("valve_turned"):
		Events.valve_turned.emit()
	
	for body in $Interactable.get_overlapping_bodies():
		if body.is_in_group("player"):
			body.current_interactable = null
	$Interactable.set_deferred("monitoring", false)
