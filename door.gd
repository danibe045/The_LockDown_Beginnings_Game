extends StaticBody2D

var is_open: bool = false

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var denied_audio: AudioStreamPlayer2D = get_node_or_null("DeniedAudio")
@onready var unlock_audio: AudioStreamPlayer2D = get_node_or_null("UnlockAudio")
@onready var open_audio: AudioStreamPlayer2D = get_node_or_null("OpenAudio")

func _ready() -> void:
	_play_anim("locked")
	$Interactable.interacted.connect(_on_interacted)

func _on_interacted(_player: Node) -> void:
	if is_open:
		return

	if not GameState.has_keycard:
		if denied_audio and denied_audio.stream:
			denied_audio.play()
		Events.dialog_requested.emit("SISTEM", ["PINTU TERKUNCI. BUTUH MAINTENANCE KEYCARD."])
		return

	_buka_pintu()

func _buka_pintu() -> void:
	is_open = true
	GameState.is_maintenance_open = true

	# Matikan kolisi pintu dan sensor interaksi lebih dulu
	$CollisionShape2D.set_deferred("disabled", true)
	for body in $Interactable.get_overlapping_bodies():
		if body.is_in_group("player"):
			body.current_interactable = null
	$Interactable.set_deferred("monitoring", false)

	Events.dialog_requested.emit("SISTEM", ["AKSES DITERIMA. PINTU MAINTENANCE TERBUKA."])
	Events.maintenance_door_opened.emit()

	# 1. Bunyi beep akses diterima + animasi unlocked
	if unlock_audio and unlock_audio.stream:
		unlock_audio.play()
	_play_anim("unlocked")
	await get_tree().create_timer(0.35).timeout

	# 2. Bunyi pintu geser terbuka + animasi opening
	if open_audio and open_audio.stream:
		open_audio.play()
	if anim and anim.sprite_frames and anim.sprite_frames.has_animation("opening"):
		anim.play("opening")
		await anim.animation_finished

	_play_anim("open")

func _play_anim(nama: String) -> void:
	if anim and anim.sprite_frames and anim.sprite_frames.has_animation(nama):
		anim.play(nama)
