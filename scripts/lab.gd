extends Node2D

const DARK := Color(0.2, 0.22, 0.34)       # gelap saat blackout
const POWERED := Color(0.8, 0.86, 0.96)    # terang setelah listrik menyala

@onready var ambient: CanvasModulate = $CanvasModulate
@onready var emergency: Node2D = $Lights/EmergencyLights
@onready var monitors: Node2D = $Lights/MonitorLights

@onready var rect: Rect2i = $WallLayer.get_used_rect()
@onready var cam: Camera2D = $World/Player/Camera2D

@onready var ambient_lab: AudioStreamPlayer = $AmbientLab
@onready var sfx_power_restored: AudioStreamPlayer = $SFXPowerRestored
@onready var sfx_item: AudioStreamPlayer = $SFXItem
@onready var sfx_mechanical: AudioStreamPlayer = $SFXMechanical
@onready var sfx_door: AudioStreamPlayer = $SFXDoor
@onready var sfx_server: AudioStreamPlayer = $SFXServer
@onready var ambient_server: AudioStreamPlayer2D = get_node_or_null("World/ServerRack/AmbientServer")

var pulse: Tween

func _ready() -> void:
	AudioManager.stop_music(1.0)
	GameState.reset()
	ambient.color = DARK
	emergency.visible = true
	monitors.visible = false
	_start_pulse()
	_play_ambient_lab()

	# Hubungkan pelat tekan gudang ke PowerPanel (aman untuk nama PressurePlate / PressurePlateGudang)
	var plate := get_node_or_null("FloorObjects/PressurePlateGudang")
	if not plate:
		plate = get_node_or_null("FloorObjects/PressurePlate")
	if plate and has_node("World/PowerPanel"):
		plate.pressed.connect($World/PowerPanel.activate)

	# Efek pencahayaan saat listrik utama pulih
	Events.power_restored.connect(_on_power_restored)

	# --- ALUR PETUNJUK OBJECTIVE HUD (KIRI ATAS) ---
	Events.objective_changed.emit("Jelajahi lab dan cari cara memulihkan daya listrik.")
	Events.item_acquired.connect(_on_item_acquired)

	Events.maintenance_door_opened.connect(func():
		_play_sfx(sfx_door)
		Events.objective_changed.emit("Cari peralatan di dalam ruang maintenance."))

	Events.wrench_collected.connect(func():
		Events.objective_changed.emit("Bongkar ventilasi lantai di ruang maintenance."))

	Events.fuse_collected.connect(func():
		Events.objective_changed.emit("Pasang sekering ke kotak sekering (Fuse Box)."))

	Events.fuse_installed.connect(func():
		_play_sfx(sfx_mechanical)
		Events.objective_changed.emit("Putar katup pipa dan nyalakan generator."))

	Events.valve_turned.connect(func():
		_play_sfx(sfx_mechanical))

	Events.generator_started.connect(func():
		_play_sfx(sfx_mechanical)
		Events.objective_changed.emit("Dorong peti ke atas pelat tekan di gudang."))

	Events.power_restored.connect(func():
		Events.objective_changed.emit("Aktifkan server utama, baca kode PIN, dan ambil access disk."))

	if Events.has_signal("server_activated"):
		Events.server_activated.connect(func():
			_play_sfx(sfx_server)
			if ambient_server and not ambient_server.playing:
				ambient_server.play()
			Events.objective_changed.emit("Masukkan access disk dan PIN di terminal."))

	Events.door_unlocked.connect(func():
		_play_sfx(sfx_door)
		Events.objective_changed.emit("Keluar melalui pintu airlock."))

	Events.fuse_installed.connect(_cek_siap_nyalakan_generator)
	Events.valve_turned.connect(_cek_siap_nyalakan_generator)

	# Batas kamera mengikuti ukuran TileMap WallLayer
	cam.limit_left = rect.position.x * 32
	cam.limit_top = rect.position.y * 32
	cam.limit_right = (rect.position.x + rect.size.x) * 32
	cam.limit_bottom = (rect.position.y + rect.size.y) * 32
	cam.limit_smoothed = true

func _play_ambient_lab() -> void:
	if not ambient_lab:
		return
	ambient_lab.volume_db = -24.0
	if not ambient_lab.playing:
		ambient_lab.play()
	var fade_in := create_tween()
	fade_in.tween_property(ambient_lab, "volume_db", 0.0, 1.0)

func _play_sfx(player: AudioStreamPlayer) -> void:
	if player and player.stream:
		player.play()

func _on_item_acquired(item_name: String, _icon: Texture2D) -> void:
	_play_sfx(sfx_item)
	match item_name:
		"Maintenance Keycard":
			Events.objective_changed.emit("Buka pintu ruang maintenance dengan keycard.")
		"Wrench":
			Events.objective_changed.emit("Bongkar ventilasi lantai di ruang maintenance.")
		"Industrial Fuse":
			Events.objective_changed.emit("Pasang sekering ke kotak sekering (Fuse Box).")
		"Security Access Disk":
			if GameState.is_server_active:
				Events.objective_changed.emit("Masukkan access disk dan PIN di terminal.")
			else:
				Events.objective_changed.emit("Aktifkan server utama dan baca kode PIN.")

func _start_pulse() -> void:
	pulse = create_tween().set_loops()
	pulse.tween_method(_set_emergency_energy, 0.4, 1.0, 0.8)
	pulse.tween_method(_set_emergency_energy, 1.0, 0.4, 0.8)

func _set_emergency_energy(value: float) -> void:
	for light in emergency.get_children():
		light.energy = value

func _on_power_restored() -> void:
	if pulse:
		pulse.kill()
	_play_sfx(sfx_power_restored)
	# lampu berkedip beberapa kali, lalu menyala
	var t := create_tween()
	for c in [0.3, 0.9, 0.25, 0.8, 0.2, 1.0]:
		t.tween_property(ambient, "color", DARK.lerp(POWERED, c), 0.09)
	t.tween_callback(_finish_power_on)

func _finish_power_on() -> void:
	emergency.visible = false
	monitors.visible = true
	get_tree().call_group("powered", "set_powered", true)
	for lamp in get_tree().get_nodes_in_group("emergency_lamp"):
		lamp.texture = preload("res://art/chp1/extras_ch1/wall_face_emergency_off.png")

func _cek_siap_nyalakan_generator() -> void:
	if GameState.is_fuse_installed and GameState.is_valve_turned:
		Events.objective_changed.emit("Nyalakan generator utama.")
	elif GameState.is_fuse_installed:
		Events.objective_changed.emit("Putar katup pipa bahan bakar.")
	elif GameState.is_valve_turned:
		Events.objective_changed.emit("Pasang sekering ke kotak sekering (Fuse Box).")
