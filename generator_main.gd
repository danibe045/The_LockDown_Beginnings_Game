extends StaticBody2D

var has_fuse_installed: bool = false
var is_valve_turned: bool = false
var is_running: bool = false

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var start_audio: AudioStreamPlayer2D = $StartAudio
@onready var hum_loop_audio: AudioStreamPlayer2D = $HumLoopAudio

func _ready() -> void:
	if anim and anim.sprite_frames and anim.sprite_frames.has_animation("off"):
		anim.play("off")
	
	$Interactable.interacted.connect(_on_interacted)
	
	if Events.has_signal("fuse_installed"):
		Events.fuse_installed.connect(_on_fuse_installed)
	if Events.has_signal("valve_turned"):
		Events.valve_turned.connect(_on_valve_turned)
	if not start_audio.finished.is_connected(_on_start_audio_finished):
		start_audio.finished.connect(_on_start_audio_finished)

func _on_fuse_installed() -> void:
	has_fuse_installed = true

func _on_valve_turned() -> void:
	is_valve_turned = true

func _on_interacted(_player: Node) -> void:
	if is_running:
		return
	
	var fuse_ok := has_fuse_installed or GameState.is_fuse_installed
	var valve_ok := is_valve_turned or GameState.is_valve_turned
	
	if not fuse_ok and not valve_ok:
		Events.dialog_requested.emit("SISTEM", ["GENERATOR MATI. SEKERING BELUM TERPASANG DAN KATUP PIPA MASIH TERTUTUP."])
		return
	elif not fuse_ok:
		Events.dialog_requested.emit("SISTEM", ["ARUS TERPUTUS. PASANG SEKERING DI RUANG MAINTENANCE TERLEBIH DAHULU."])
		return
	elif not valve_ok:
		Events.dialog_requested.emit("SISTEM", ["TEKANAN BAHAN BAKAR KOSONG. PUTAR KATUP PIPA DI DINDING TERLEBIH DAHULU."])
		return
	
	nyalakan_generator()

func nyalakan_generator() -> void:
	is_running = true
	GameState.is_generator_started = true
	
	if anim and anim.sprite_frames and anim.sprite_frames.has_animation("on"):
		anim.play("on")
	
	start_audio.play()
	
	# Nyalakan kabel lantai jika node kabel dimasukkan ke grup "generator_cables"
	get_tree().call_group("generator_cables", "set_powered", true)
	
	Events.dialog_requested.emit("SISTEM", ["GENERATOR MENYALA! ALIRAN LISTRIK MENGALIR KE RUANG KONTROL UTAMA."])
	if Events.has_signal("generator_started"):
		Events.generator_started.emit()
	
	for body in $Interactable.get_overlapping_bodies():
		if body.is_in_group("player"):
			body.current_interactable = null
	$Interactable.set_deferred("monitoring", false)

func _on_start_audio_finished() -> void:
	if is_running:
		hum_loop_audio.play()
