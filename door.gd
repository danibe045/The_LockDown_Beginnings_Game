extends StaticBody2D

var is_open: bool = false

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	_play_anim("locked")
	$Interactable.interacted.connect(_on_interacted)

func _on_interacted(_player: Node) -> void:
	if is_open:
		return

	if not GameState.has_keycard:
		Events.dialog_requested.emit("SISTEM", ["PINTU TERKUNCI. BUTUH MAINTENANCE KEYCARD."])
		return
	is_open = true

	# Urutan 4 animasi: locked -> unlocked -> opening -> open
	_play_anim("unlocked")
	await get_tree().create_timer(0.35).timeout

	if anim and anim.sprite_frames and anim.sprite_frames.has_animation("opening"):
		AudioManager.play_sfx("door")
		anim.play("opening")
		await anim.animation_finished

	_play_anim("open")

	shape.set_deferred("disabled", true)
	for body in $Interactable.get_overlapping_bodies():
		if body.is_in_group("player"):
			body.current_interactable = null
	$Interactable.set_deferred("monitoring", false)

	Events.dialog_requested.emit("SISTEM", ["AKSES DITERIMA. PINTU MAINTENANCE TERBUKA."])
	Events.maintenance_door_opened.emit()
func _play_anim(nama: String) -> void:
	if anim and anim.sprite_frames and anim.sprite_frames.has_animation(nama):
		anim.play(nama)
