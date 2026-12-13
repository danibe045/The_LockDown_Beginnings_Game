extends StaticBody2D

@export_multiline var dialog_belum_ada_daya: String = "SERVER OFFLINE. SUPLAI LISTRIK UTAMA DARI POWER PANEL BELUM AKTIF."
@export_multiline var dialog_server_aktif: String = "SERVER UTAMA AKTIF. KONEKSI DATABASE KE TERMINAL BERHASIL DIPULIHKAN."
@export var sinkron_semua_rak: bool = true  # Jika ada 2 rak server berjejer, ikut menyala bersamaan

var has_main_power: bool = false
var is_server_on: bool = false

@onready var anim: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")
@onready var interactable: Area2D = get_node_or_null("Interactable")
@onready var sfx_player: AudioStreamPlayer2D = get_node_or_null("AudioStreamPlayer2D")

func _ready() -> void:
	# Hubungkan sinyal interaksi tombol E
	if interactable and not interactable.interacted.is_connected(interact):
		interactable.interacted.connect(interact)

	# Kondisi awal server mati
	_play_anim_aman("off")
	if anim:
		anim.modulate = Color(0.85, 0.88, 0.95, 1.0)
	
	# Dengarkan sinyal daya utama dari PowerPanel / PressurePlate
	if Events.has_signal("power_restored"):
		Events.power_restored.connect(_on_power_restored)
	
	# Cek langsung jika daya utama sudah aktif
	if GameState.power_on:
		_on_power_restored()
	
	# Sinkronkan jika ada rak server lain yang lebih dulu dinyalakan pemain
	if sinkron_semua_rak and Events.has_signal("server_activated"):
		Events.server_activated.connect(_on_server_synced)

func _on_power_restored() -> void:
	has_main_power = true
	if not is_server_on:
		if anim:
			anim.modulate = Color(1.0, 1.0, 1.0, 1.0)
		_play_anim_aman("standby")

func interact(_player: Node = null) -> void:
	if is_server_on:
		return
	
	if not (has_main_power or GameState.power_on):
		if Events.has_signal("dialog_requested"):
			Events.dialog_requested.emit("SISTEM", [dialog_belum_ada_daya])
		return
	
	nyalakan_server()

func nyalakan_server() -> void:
	if is_server_on:
		return
	
	is_server_on = true
	GameState.is_server_active = true
	_ubah_ke_status_aktif()
	
	if sfx_player and sfx_player.stream:
		sfx_player.play()
	
	if Events.has_signal("dialog_requested"):
		Events.dialog_requested.emit("SISTEM", [dialog_server_aktif])
	
	if Events.has_signal("server_activated"):
		Events.server_activated.emit()

func _on_server_synced() -> void:
	if is_server_on:
		return
	is_server_on = true
	GameState.is_server_active = true
	_ubah_ke_status_aktif()

func _ubah_ke_status_aktif() -> void:
	if anim:
		anim.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_play_anim_aman("on")
	_nonaktifkan_interaksi()

func _play_anim_aman(nama_anim: String) -> void:
	if anim and anim.sprite_frames and anim.sprite_frames.has_animation(nama_anim):
		anim.play(nama_anim)

func _nonaktifkan_interaksi() -> void:
	if not interactable:
		return
	for body in interactable.get_overlapping_bodies():
		if body.is_in_group("player") and "current_interactable" in body:
			body.current_interactable = null
	interactable.set_deferred("monitoring", false)
