extends Node2D

enum State { MISSING_FUSE, INSTALLED }
var state: State = State.MISSING_FUSE
var has_fuse: bool = false

@export var texture_missing: Texture2D
@export var texture_full: Texture2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var insert_audio: AudioStreamPlayer2D = $InsertAudio
@onready var denied_audio: AudioStreamPlayer2D = $DeniedAudio

func _ready() -> void:
	if texture_missing:
		sprite.texture = texture_missing
	$Interactable.interacted.connect(_on_interacted)
	
	# Dengarkan signal saat Sekering (Fuse) diambil dari FloorVentMaintenance (2B)
	if Events.has_signal("fuse_collected"):
		Events.fuse_collected.connect(_on_fuse_collected)

func _on_fuse_collected() -> void:
	has_fuse = true

func _on_interacted(player: Node) -> void:
	if state != State.MISSING_FUSE:
		return
	
	if _cek_punya_fuse(player):
		pasang_fuse()
	else:
		denied_audio.play()
		Events.dialog_requested.emit("SISTEM", ["KOTAK SEKERING KOSONG. BUTUH SEKERING (FUSE)."])

func _cek_punya_fuse(player: Node) -> bool:
	if has_fuse or GameState.has_fuse:
		return true
	if "has_fuse" in player and player.has_fuse:
		return true
	if "has_fuse" in Events and Events.has_fuse:
		return true
	return false

func pasang_fuse() -> void:
	state = State.INSTALLED
	GameState.is_fuse_installed = true
	if texture_full:
		sprite.texture = texture_full
	
	insert_audio.play()
	Events.dialog_requested.emit("SISTEM", ["SEKERING TERPASANG. SIRKUIT GENERATOR TERSAMBUNG."])
	if Events.has_signal("fuse_installed"):
		Events.fuse_installed.emit()
	
	# Matikan Interactable setelah sekering terpasang agar prompt hilang
	for body in $Interactable.get_overlapping_bodies():
		if body.is_in_group("player"):
			body.current_interactable = null
	$Interactable.set_deferred("monitoring", false)
