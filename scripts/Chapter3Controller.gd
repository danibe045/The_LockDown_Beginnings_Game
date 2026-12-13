extends Node2D

# Isi dengan path scene berikutnya (misal "res://Chapter4.tscn") jika ingin menambah Chapter 4
@export_file("*.tscn") var next_chapter_scene: String = ""
@export var chapter_complete_title: String = "CHAPTER 3 - COMPLETED"
@export var overdrive_time_limit: float = 30.0

enum SeqState {
	SEQ_3_1_SECURITY_POST,
	SEQ_3_2_STEALTH_CORRIDOR,
	SEQ_3_3_DUAL_OVERDRIVE,
	SEQ_3_4_FINAL_ESCAPE
}

var current_state: SeqState = SeqState.SEQ_3_1_SECURITY_POST
var has_override_chip: bool = false
var lobby_gate_open: bool = false
var terminal_a_synced: bool = false
var terminal_b_synced: bool = false
var exit_unlocked: bool = false
var countdown_running: bool = false
var time_remaining: float = 30.0
var last_tick_sec: int = 30
var is_resetting_alert: bool = false

@onready var player: CharacterBody2D = $Player
@onready var lobby_gate: Sprite2D = $WorldMap/LobbyGate
@onready var lobby_gate_col: CollisionShape2D = $WorldMap/LobbyGate/StaticBody2D/CollisionShape2D
@onready var override_chip: AnimatedSprite2D = $WorldMap/OverrideChipPickup
@onready var term_a: Sprite2D = $WorldMap/OverdriveTerminalA
@onready var term_b: Sprite2D = $WorldMap/OverdriveTerminalB
@onready var main_exit: Sprite2D = $WorldMap/MainExitDoor
@onready var checkpoint_marker: Marker2D = $WorldMap/CheckpointMarker

@onready var patrol_cam: Node2D = $WorldMap/PatrolCamera1
@onready var patrol_drone: Node2D = $WorldMap/PatrolDrone1
@onready var beacon_1: Sprite2D = $WorldMap/AlarmBeacon1
@onready var beacon_2: Sprite2D = $WorldMap/AlarmBeacon2

@onready var objective_label: Label = $UI/HUD/ObjectivePanel/Label
@onready var timer_panel: NinePatchRect = $UI/HUD/TimerPanel
@onready var timer_label: Label = $UI/HUD/TimerPanel/Label
@onready var dialog_box: Control = $UI/HUD/DialogBox
@onready var dialog_speaker: Label = $UI/HUD/DialogBox/NameTag/Label
@onready var dialog_text: Label = $UI/HUD/DialogBox/TextLabel
@onready var alert_flash: TextureRect = $UI/HUD/AlertFlash
@onready var item_popup: Control = $UI/HUD/ItemPopup
@onready var chapter_banner: Control = $UI/HUD/ChapterCompleteBanner
@onready var banner_label: Label = $UI/HUD/ChapterCompleteBanner/Label
@onready var end_screen: Control = $UI/HUD/EndScreen
@onready var fade_rect: ColorRect = $UI/HUD/FadeRect

@onready var overdrive_ui: Control = $UI/OverdriveSyncUI

# Node Audio Chapter 3
@onready var ambient_admin: AudioStreamPlayer = $AmbientAdmin
@onready var sfx_item_pickup: AudioStreamPlayer = $SFXItemPickup
@onready var sfx_door_open: AudioStreamPlayer = $SFXDoorOpen
@onready var sfx_stealth_alarm: AudioStreamPlayer = $SFXStealthAlarm
@onready var sfx_overdrive_synced: AudioStreamPlayer = $SFXOverdriveSynced
@onready var sfx_timer_tick: AudioStreamPlayer = $SFXTimerTick
@onready var sfx_system_beep: AudioStreamPlayer = $SFXSystemBeep

var tex_gate_open := preload("res://art/chp3/admin_tiles/door_lobby_open.png")
var tex_exit_unlocked := preload("res://art/chp3/admin_tiles/door_exit_unlocked.png")
var tex_exit_open := preload("res://art/chp3/admin_tiles/door_exit_open.png")
var tex_term_a_off := preload("res://art/chp3/story_objects/terminal_node_a_off.png")
var tex_term_a_on := preload("res://art/chp3/story_objects/terminal_node_a_on.png")
var tex_term_b_on := preload("res://art/chp3/story_objects/terminal_node_b_on.png")
var tex_beacon_off := preload("res://art/chp3/story_objects/alarm_beacon_off.png")
var tex_beacon_on := preload("res://art/chp3/story_objects/alarm_beacon_on.png")

func _ready() -> void:
	player.interacted_with.connect(_on_player_interact)
	patrol_cam.player_spotted.connect(_on_player_spotted)
	patrol_drone.player_spotted.connect(_on_player_spotted)
	overdrive_ui.puzzle_solved.connect(_on_overdrive_solved)
	overdrive_ui.puzzle_closed.connect(_on_overdrive_closed)

	timer_panel.visible = false
	alert_flash.visible = false
	item_popup.visible = false
	chapter_banner.visible = false
	end_screen.visible = false
	override_chip.play("float")

	_start_seq_3_1()

func _process(delta: float) -> void:
	if countdown_running and not overdrive_ui.visible:
		time_remaining -= delta
		timer_label.text = "OVERRIDE SYNC: %.1fs" % maxf(time_remaining, 0.0)
		var current_sec := int(ceil(time_remaining))
		if current_sec < last_tick_sec and current_sec > 0:
			last_tick_sec = current_sec
			sfx_timer_tick.pitch_scale = 1.25 if current_sec <= 10 else 1.0
			sfx_timer_tick.play()
		if time_remaining <= 0.0:
			_on_overdrive_timeout()

# --- Seq 3.1: Pos Keamanan Gedung Administrasi ---
func _start_seq_3_1() -> void:
	current_state = SeqState.SEQ_3_1_SECURITY_POST
	player.can_move = false
	fade_rect.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_property(fade_rect, "modulate:a", 0.0, 1.0)
	await tw.finished

	await _show_dialogue("PLAYER", "Ini Pos Keamanan Gedung Administrasi. Pintu keluar utama terkunci rapat.")
	objective_label.text = "Ambil Security Override Chip di meja pos keamanan."
	player.can_move = true

func _on_player_interact(target: Node) -> void:
	match target.name:
		"SecurityDesk":
			await _show_dialogue("LOG TERMINAL", "WARNING: PATROL CAMERAS & DRONE ACTIVE. SYNC NODE A & B TO UNLOCK EXIT.")
		"OverrideChipPickup":
			_pickup_override_chip()
		"LobbyGate":
			_interact_lobby_gate()
		"OverdriveTerminalA":
			_interact_terminal_a()
		"OverdriveTerminalB":
			_interact_terminal_b()
		"MainExitDoor":
			_interact_main_exit()

func _pickup_override_chip() -> void:
	if has_override_chip:
		return
	has_override_chip = true
	sfx_item_pickup.play()
	override_chip.visible = false
	lobby_gate_open = true
	lobby_gate.texture = tex_gate_open
	lobby_gate_col.set_deferred("disabled", true)
	sfx_door_open.play()

	current_state = SeqState.SEQ_3_2_STEALTH_CORRIDOR
	objective_label.text = "Lewati koridor pengawasan menuju Terminal Overdrive A (hindari sorot merah!)."

	item_popup.visible = true
	await get_tree().create_timer(2.0).timeout
	item_popup.visible = false

func _interact_lobby_gate() -> void:
	if not lobby_gate_open:
		_trigger_alert_flash()
		await _show_dialogue("SECURITY GATE", "ACCESS DENIED. SECURITY OVERRIDE CHIP REQUIRED.")

# --- Seq 3.2: Stealth Zone (Deteksi Kamera & Drone) ---
func _on_player_spotted() -> void:
	if exit_unlocked or is_resetting_alert:
		return
	is_resetting_alert = true
	player.can_move = false
	sfx_stealth_alarm.play()
	beacon_1.texture = tex_beacon_on
	beacon_2.texture = tex_beacon_on
	_trigger_alert_flash()
	await _show_dialogue("SURVEILLANCE", "ALERT! INTRUDER DETECTED! LOCKING SECTOR.")

	player.global_position = checkpoint_marker.global_position
	beacon_1.texture = tex_beacon_off
	beacon_2.texture = tex_beacon_off
	player.can_move = true
	is_resetting_alert = false

# --- Seq 3.3: Dual Overdrive Terminals ---
func _interact_terminal_a() -> void:
	if terminal_a_synced:
		await _show_dialogue("NODE A", "STATUS: SYNCED. HURRY TO NODE B!")
		return
	current_state = SeqState.SEQ_3_3_DUAL_OVERDRIVE
	player.can_move = false
	sfx_system_beep.play()
	overdrive_ui.open_puzzle("A")

func _interact_terminal_b() -> void:
	if exit_unlocked:
		await _show_dialogue("NODE B", "ALL SECURITY SYSTEMS OFFLINE.")
		return
	if not terminal_a_synced:
		_trigger_alert_flash()
		await _show_dialogue("NODE B", "ERROR: SYNC OVERDRIVE NODE A FIRST.")
		return
	player.can_move = false
	sfx_system_beep.play()
	overdrive_ui.open_puzzle("B")

func _on_overdrive_closed() -> void:
	player.can_move = true

func _on_overdrive_solved(terminal_id: String) -> void:
	player.can_move = true
	sfx_overdrive_synced.play()
	if terminal_id == "A":
		terminal_a_synced = true
		term_a.texture = tex_term_a_on
		time_remaining = overdrive_time_limit
		last_tick_sec = int(ceil(overdrive_time_limit))
		countdown_running = true
		timer_panel.visible = true
		objective_label.text = "CEPAT! Aktifkan Terminal Overdrive B sebelum waktu habis!"
		await _show_dialogue("SYSTEM", "NODE A SYNCED! 30 SECONDS TO SYNC NODE B.")
	elif terminal_id == "B":
		terminal_b_synced = true
		countdown_running = false
		timer_panel.visible = false
		term_b.texture = tex_term_b_on
		_complete_override_sequence()

func _on_overdrive_timeout() -> void:
	countdown_running = false
	timer_panel.visible = false
	terminal_a_synced = false
	term_a.texture = tex_term_a_off
	sfx_stealth_alarm.play()
	_trigger_alert_flash()
	objective_label.text = "Waktu habis! Aktifkan ulang Terminal Overdrive A."
	await _show_dialogue("SYSTEM", "SYNC TIMEOUT! NODE A CONNECTION RESET.")

func _complete_override_sequence() -> void:
	exit_unlocked = true
	patrol_cam.set_active(false)
	patrol_drone.set_active(false)
	main_exit.texture = tex_exit_unlocked
	sfx_door_open.play()
	current_state = SeqState.SEQ_3_4_FINAL_ESCAPE
	objective_label.text = "Sistem keamanan mati! Keluar melalui Pintu Utama Gedung Administrasi."
	await _show_dialogue("SYSTEM", "OVERRIDE COMPLETE. ALL SURVEILLANCE OFFLINE. MAIN EXIT UNLOCKED.")

# --- Seq 3.4: Final Escape & Transisi Modular ke Chapter 4+ ---
func _interact_main_exit() -> void:
	if not exit_unlocked:
		_trigger_alert_flash()
		await _show_dialogue("MAIN EXIT", "DOOR SEALED. OVERRIDE BOTH TERMINALS FIRST.")
		return

	main_exit.texture = tex_exit_open
	sfx_door_open.play()
	player.can_move = false
	banner_label.text = chapter_complete_title
	chapter_banner.visible = true
	await get_tree().create_timer(2.2).timeout

	var tw := create_tween()
	tw.tween_property(fade_rect, "modulate:a", 1.0, 1.2)
	await tw.finished

	if next_chapter_scene != "" and ResourceLoader.exists(next_chapter_scene):
		get_tree().change_scene_to_file(next_chapter_scene)
	else:
		chapter_banner.visible = false
		end_screen.visible = true

# --- Utilitas Visual & Dialog ---
func _trigger_alert_flash() -> void:
	alert_flash.visible = true
	alert_flash.modulate.a = 0.9
	var tw := create_tween()
	tw.tween_property(alert_flash, "modulate:a", 0.0, 0.45)
	await tw.finished
	alert_flash.visible = false

func _show_dialogue(speaker: String, text: String) -> void:
	sfx_system_beep.play()
	dialog_speaker.text = speaker
	dialog_text.text = text
	dialog_box.visible = true
	await get_tree().create_timer(1.8).timeout
	dialog_box.visible = false
