extends Node2D

const DARK := Color(0.2, 0.22, 0.34)       # gelap saat blackout
const POWERED := Color(0.8, 0.86, 0.96)    # terang setelah listrik menyala

@onready var ambient: CanvasModulate = $CanvasModulate
@onready var emergency: Node2D = $Lights/EmergencyLights
@onready var monitors: Node2D = $Lights/MonitorLights
@onready var sfx_blackout: AudioStreamPlayer = $SFXBlackout
@onready var sfx_power_restored: AudioStreamPlayer = $SFXPowerRestored

var pulse: Tween

func _ready() -> void:
	GameState.reset()
	ambient.color = DARK
	emergency.visible = true
	monitors.visible = false
	sfx_blackout.play()
	_start_pulse()
	$FloorObjects/PressurePlate.pressed.connect($World/PowerPanel.activate)
	Events.power_restored.connect(_on_power_restored)
	Events.objective_changed.emit("Temukan cara keluar dari lab.")
	Events.power_restored.connect(func(): Events.objective_changed.emit("Cari perangkat akses untuk terminal."))
	Events.item_acquired.connect(func(_n, _i): Events.objective_changed.emit("Gunakan perangkat di terminal."))
	Events.door_unlocked.connect(func(): Events.objective_changed.emit("Keluar lewat pintu."))

func _start_pulse() -> void:
	pulse = create_tween().set_loops()
	pulse.tween_method(_set_emergency_energy, 0.4, 1.0, 0.8)
	pulse.tween_method(_set_emergency_energy, 1.0, 0.4, 0.8)

func _set_emergency_energy(value: float) -> void:
	for light in emergency.get_children():
		light.energy = value

func _on_power_restored() -> void:
	pulse.kill()
	sfx_power_restored.play()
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

func _process(_delta: float) -> void:
	pass
