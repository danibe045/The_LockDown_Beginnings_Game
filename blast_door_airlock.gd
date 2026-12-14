extends StaticBody2D

enum DoorState { LOCKED, UNLOCKED, OPENING, OPEN }

@export var door_id: String = "airlock"
@export_file("*.tscn") var next_scene_path: String = ""

var state: DoorState = DoorState.LOCKED
var _is_transitioning: bool = false

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var door_col: CollisionShape2D = $CollisionShape2D
@onready var exit_area: Area2D = $ExitArea
@onready var unlock_audio: AudioStreamPlayer2D = $UnlockAudio
@onready var denied_audio: AudioStreamPlayer2D = $DeniedAudio
@onready var open_audio: AudioStreamPlayer2D = $OpenAudio

func _ready() -> void:
	state = DoorState.LOCKED
	_is_transitioning = false

	# Pastikan animasi transisi pintu tidak berputar terus (loop mati otomatis)
	if anim and anim.sprite_frames:
		for anim_name in ["unlocked", "opening", "open"]:
			if anim.sprite_frames.has_animation(anim_name):
				anim.sprite_frames.set_animation_loop(anim_name, false)

	_play_anim("locked")
	if door_col:
		door_col.disabled = false
	if exit_area:
		exit_area.monitoring = false
		if not exit_area.body_entered.is_connected(_on_exit_area_body_entered):
			exit_area.body_entered.connect(_on_exit_area_body_entered)

	if has_node("Interactable"):
		$Interactable.interacted.connect(interact)

	if Events.has_signal("door_unlocked"):
		Events.door_unlocked.connect(_on_door_unlocked)

func _on_door_unlocked(target_id: String = "airlock") -> void:
	if target_id == "" or target_id == door_id:
		unlock_and_open()

func unlock_and_open() -> void:
	if state != DoorState.LOCKED:
		return

	# Matikan sensor interaksi pintu karena sudah dibuka lewat terminal
	if has_node("Interactable"):
		for body in $Interactable.get_overlapping_bodies():
			if body.is_in_group("player"):
				body.current_interactable = null
		$Interactable.set_deferred("monitoring", false)
	
	# 1. Indikator berubah kuning/hijau (unlocked)
	state = DoorState.UNLOCKED
	_play_anim("unlocked")
	unlock_audio.play()
	await get_tree().create_timer(0.4).timeout
	
	# 2. Pintu bergeser membuka (opening)
	state = DoorState.OPENING
	open_audio.play()
	if anim and anim.sprite_frames and anim.sprite_frames.has_animation("opening"):
		anim.play("opening")
		await anim.animation_finished
	
	# 3. Pintu terbuka penuh (open) & jalur bisa dilewati
	state = DoorState.OPEN
	_play_anim("open")
	if door_col:
		door_col.set_deferred("disabled", true)
	if exit_area:
		exit_area.set_deferred("monitoring", true)

func interact(_player: Node = null) -> void:
	if state == DoorState.LOCKED:
		denied_audio.play()
		if Events.has_signal("dialog_requested"):
			Events.dialog_requested.emit("AIRLOCK", ["PINTU KELUAR TERKUNCI. OTORISASI MELALUI TERMINAL UTAMA."])

func _on_exit_area_body_entered(body: Node2D) -> void:
	if state != DoorState.OPEN or _is_transitioning:
		return
	if body.name == "Player" or body.is_in_group("player"):
		_is_transitioning = true
		if next_scene_path != "" and ResourceLoader.exists(next_scene_path):
			get_tree().call_deferred("change_scene_to_file", next_scene_path)
		elif Events.has_signal("dialog_requested"):
			Events.dialog_requested.emit("CHAPTER 1 SELESAI", ["AKSES AIRLOCK TERBUKA. BERSIAP MEMASUKI ZONA BERIKUTNYA..."])

func _play_anim(nama: String) -> void:
	if anim and anim.sprite_frames and anim.sprite_frames.has_animation(nama):
		anim.play(nama)
