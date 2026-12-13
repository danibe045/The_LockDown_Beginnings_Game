extends Node2D

enum SeqState {
	SEQ_1_13_TRANSITION,
	SEQ_2_1_CORRIDOR,
	SEQ_2_2_LOCKOUT,
	SEQ_2_2B_INVESTIGATE_CLUE,
	SEQ_2_2C_RESET_SWITCH,
	SEQ_2_3_ROUTING_PUZZLE,
	SEQ_2_4_SERVER_OVERHEAT,
	SEQ_2_4B_COOLING_AND_RACKS,
	SEQ_2_5_CCTV_GLITCH,
	SEQ_2_6_KEYCARD_PICKUP,
	SEQ_2_6B_REGISTER_KEYCARD,
	SEQ_2_7_ADMIN_EXIT
}

var current_state: SeqState = SeqState.SEQ_1_13_TRANSITION

# Progression Flags
var checked_dist_box_locked: bool = false
var notice_board_read: bool = false
var switch_panel_on: bool = false
var server_door_unlocked: bool = false
var core_boot_attempted: bool = false
var fan_activated: bool = false
var rack_left_checked: bool = false
var rack_right_checked: bool = false
var core_server_online: bool = false
var cctv_viewed: bool = false
var has_master_keycard: bool = false
var keycard_registered: bool = false

@onready var player: CharacterBody2D = $Player
@onready var flicker_light: Sprite2D = $WorldMap/FlickerLight
@onready var switch_panel: Sprite2D = $WorldMap/Props/SwitchPanel
@onready var server_door: AnimatedSprite2D = $WorldMap/ServerDoor
@onready var admin_door: AnimatedSprite2D = $WorldMap/AdminDoor
@onready var dist_box: Sprite2D = $WorldMap/NetworkDistBox
@onready var core_server: AnimatedSprite2D = $WorldMap/CoreServer
@onready var server_fan: AnimatedSprite2D = $WorldMap/ServerFan
@onready var core_terminal: Sprite2D = $WorldMap/CoreTerminal
@onready var security_console: Sprite2D = $WorldMap/SecurityConsole
@onready var keycard_pickup: AnimatedSprite2D = $WorldMap/MasterKeycardPickup

@onready var objective_label: Label = $UI/HUD/ObjectivePanel/Label
@onready var dialog_box: Control = $UI/HUD/DialogBox
@onready var dialog_speaker: Label = $UI/HUD/DialogBox/NameTag/Label
@onready var dialog_text: Label = $UI/HUD/DialogBox/TextLabel
@onready var error_flash: TextureRect = $UI/HUD/ErrorFlash
@onready var item_popup: Control = $UI/HUD/ItemPopup
@onready var chapter_banner: Control = $UI/HUD/ChapterCompleteBanner
@onready var fade_rect: ColorRect = $UI/HUD/FadeRect

@onready var routing_ui: Control = $UI/NetworkPuzzleUI
@onready var cctv_ui: Control = $UI/CCTVMonitorUI

# Referensi Node Audio Chapter 2
@onready var sfx_flicker_spark: AudioStreamPlayer = $SFXFlickerSpark
@onready var sfx_server_boot: AudioStreamPlayer = $SFXServerBoot
@onready var sfx_cctv_static: AudioStreamPlayer = $SFXCCTVStatic
@onready var sfx_keycard_beep: AudioStreamPlayer = $SFXKeycardBeep
@onready var sfx_door_locked: AudioStreamPlayer = $SFXDoorLocked
@onready var sfx_door_open: AudioStreamPlayer = $SFXDoorOpen
@onready var sfx_item_pickup: AudioStreamPlayer = $SFXItemPickup
@onready var sfx_system_beep: AudioStreamPlayer = $SFXSystemBeep

var tex_light_off := preload("res://art/chp2/corridor_props/corridor_light_flicker_off.png")
var tex_light_on := preload("res://art/chp2/corridor_props/corridor_light_flicker_on.png")
var tex_switch_on := preload("res://art/chp2/puzzle_objects/network_switch_panel_on.png")
var tex_box_open := preload("res://art/chp2/puzzle_objects/network_dist_box_open.png")
var tex_term_reboot := preload("res://art/chp2/story_objects/core_terminal_rebooting.png")
var tex_term_online := preload("res://art/chp2/story_objects/core_terminal_online.png")
var tex_console_cctv := preload("res://art/chp2/story_objects/security_console_cctv.png")
var tex_console_glitch := preload("res://art/chp2/story_objects/security_console_glitch.png")

func _ready() -> void:
	player.interacted_with.connect(_on_player_interact)
	routing_ui.puzzle_solved.connect(_on_routing_puzzle_solved)
	routing_ui.puzzle_closed.connect(func(): player.can_move = true)
	cctv_ui.cctv_sequence_finished.connect(_on_cctv_finished)

	keycard_pickup.visible = false
	chapter_banner.visible = false
	error_flash.visible = false
	item_popup.visible = false

	_start_flicker_loop()
	_run_seq_1_13()

# --- Seq 1.13: Transisi ke Chapter 2 ---
func _run_seq_1_13() -> void:
	current_state = SeqState.SEQ_1_13_TRANSITION
	player.can_move = false
	fade_rect.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_property(fade_rect, "modulate:a", 0.0, 1.2)
	await tw.finished

	sfx_system_beep.play()
	await _show_dialogue("SYSTEM", "BEEP... CORE SERVER OFFLINE.")
	await _show_dialogue("PLAYER", "Cahaya biru itu dari ruang server di ujung koridor...")

	current_state = SeqState.SEQ_2_1_CORRIDOR
	objective_label.text = "Periksa pintu Ruang Server di ujung koridor."
	player.can_move = true

# --- Router Interaksi Objek Dunia ---
func _on_player_interact(target: Node) -> void:
	match target.name:
		"ServerDoor":
			_interact_server_door()
		"NetworkDistBox":
			_interact_network_box()
		"C_Wall_6":
			_interact_notice_board()
		"VendingMachine":
			_interact_vending_machine()
		"SwitchPanel":
			_interact_switch_panel()
		"CoreTerminal":
			_interact_core_terminal()
		"ServerFan":
			_interact_server_fan()
		"ServerRackLeft":
			_interact_server_rack("LEFT")
		"ServerRackRight":
			_interact_server_rack("RIGHT")
		"SecurityConsole":
			_interact_security_console()
		"MasterKeycardPickup":
			_pickup_master_keycard()
		"AdminDoor":
			_interact_admin_door()

# ==============================================================================
# FASE 1: KORIDOR & INVESTIGASI DAYA
# ==============================================================================

func _interact_server_door() -> void:
	if not server_door_unlocked:
		current_state = SeqState.SEQ_2_2_LOCKOUT
		sfx_door_locked.play()
		_trigger_error_flash()
		await _show_dialogue("SECURITY SYSTEM", "ACCESS DENIED. NETWORK SIGNAL OFFLINE.")
		objective_label.text = "Periksa Kotak Distribusi Jaringan di dinding koridor."
	else:
		sfx_door_open.play()
		server_door.play("opening")
		await server_door.animation_finished
		server_door.play("open")
		server_door.get_node("CollisionShape2D").disabled = true

func _interact_network_box() -> void:
	if server_door_unlocked:
		sfx_system_beep.play()
		await _show_dialogue("SYSTEM", "NETWORK ROUTING: 100% STABLE.")
		return

	if not switch_panel_on:
		checked_dist_box_locked = true
		current_state = SeqState.SEQ_2_2B_INVESTIGATE_CLUE
		sfx_door_locked.play()
		_trigger_error_flash()
		await _show_dialogue("DISTRIBUTOR", "NO BREAKER POWER. CEK PROSEDUR RESET DI PAPAN PENGUMUMAN.")
		objective_label.text = "Baca Papan Pengumuman di dinding koridor untuk petunjuk reset."
		return

	current_state = SeqState.SEQ_2_3_ROUTING_PUZZLE
	sfx_system_beep.play()
	dist_box.texture = tex_box_open
	player.can_move = false
	routing_ui.open_puzzle()

func _interact_notice_board() -> void:
	notice_board_read = true
	sfx_system_beep.play()
	await _show_dialogue("CATATAN TEKNISI", "[SOP DARURAT]: Jika kotak distribusi mati, aktifkan Switch Panel di sebelah kanan mesin minuman.")
	if not switch_panel_on:
		current_state = SeqState.SEQ_2_2C_RESET_SWITCH
		objective_label.text = "Nyalakan Switch Panel di dinding koridor (dekat pintu server)."

func _interact_vending_machine() -> void:
	sfx_flicker_spark.play()
	await _show_dialogue("PLAYER", "Mesin minumannya korslet dan airnya bocor ke lantai. Kabel menuju Switch Panel masih menyala redup.")

func _interact_switch_panel() -> void:
	if switch_panel_on:
		sfx_system_beep.play()
		await _show_dialogue("SWITCH PANEL", "BREAKER STATUS: ACTIVE [ON].")
		return

	if not notice_board_read and not checked_dist_box_locked:
		sfx_system_beep.play()
		await _show_dialogue("PLAYER", "Panel saklar daya koridor. Sebaiknya cek pintu server dan kotak distribusi dulu.")
		return

	switch_panel_on = true
	switch_panel.texture = tex_switch_on
	sfx_server_boot.play()
	await _show_dialogue("SWITCH PANEL", "BREAKER ENGAGED. DAYA DIALIRKAN KE KOTAK DISTRIBUSI.")
	objective_label.text = "Buka Kotak Distribusi Jaringan & hubungkan jalur sinyal."

func _on_routing_puzzle_solved() -> void:
	server_door_unlocked = true
	player.can_move = true
	sfx_server_boot.play()
	_activate_floor_cables()

	sfx_door_open.play()
	server_door.play("opening")
	await server_door.animation_finished
	server_door.play("open")
	server_door.get_node("CollisionShape2D").disabled = true

	core_server.play("boot")
	core_terminal.texture = tex_term_reboot
	current_state = SeqState.SEQ_2_4_SERVER_OVERHEAT
	objective_label.text = "Masuk Ruang Server & periksa Core Terminal."
	await _show_dialogue("SYSTEM", "NETWORK LINK RESTORED. SERVER ROOM DOOR UNLOCKED.")

# ==============================================================================
# FASE 2: RUANG SERVER, PENDINGIN & DIAGNOSTIK RAK
# ==============================================================================

func _interact_core_terminal() -> void:
	if not server_door_unlocked:
		return

	# Tahap 1: Percobaan booting pertama gagal (Overheat & Unsynced)
	if not core_boot_attempted:
		core_boot_attempted = true
		current_state = SeqState.SEQ_2_4B_COOLING_AND_RACKS
		sfx_door_locked.play()
		_trigger_error_flash()
		await _show_dialogue("TERMINAL ERROR", "BOOT ABORTED [0x02]: SUHU TINGGI & NODE RAK BELUM TERSINKRON.")
		await _show_dialogue("PETUNJUK SISTEM", "1. Nyalakan Server Fan. 2. Verifikasi Rak Server Kiri & Kanan.")
		objective_label.text = "Nyalakan Server Fan dan periksa kedua Rak Server."
		return

	# Tahap 2: Mengecek kesiapan kipas & kedua rak
	if not fan_activated or not rack_left_checked or not rack_right_checked:
		sfx_system_beep.play()
		var missing := []
		if not fan_activated:
			missing.append("Server Fan")
		if not rack_left_checked:
			missing.append("Rak Kiri")
		if not rack_right_checked:
			missing.append("Rak Kanan")
		await _show_dialogue("TERMINAL", "DIAGNOSTIK BELUM LENGKAP. PERIKSA: " + ", ".join(missing) + ".")
		return

	# Tahap 3: Booting Core Server berhasil
	if not core_server_online:
		core_server_online = true
		sfx_server_boot.play()
		core_server.play("online")
		core_terminal.texture = tex_term_online
		security_console.texture = tex_console_cctv

		current_state = SeqState.SEQ_2_5_CCTV_GLITCH
		objective_label.text = "Periksa Konsol Keamanan (CCTV) untuk melacak jejak petugas."
		await _show_dialogue("SYSTEM", "CORE SERVER ONLINE. REKAMAN CCTV SIAP DIAKSES.")
		return

	# Tahap 4: Registrasi Master Keycard sebelum membuka AdminDoor
	if has_master_keycard and not keycard_registered:
		keycard_registered = true
		sfx_keycard_beep.play()
		current_state = SeqState.SEQ_2_7_ADMIN_EXIT
		await _show_dialogue("TERMINAL", "MASTER KEYCARD TERDAFTAR PADA SESI AKTIF. AKSES ADMIN DIBUKA.")
		objective_label.text = "Buka pintu keluar menuju Gedung Administrasi Utama."
		return

	sfx_system_beep.play()
	await _show_dialogue("TERMINAL", "CORE SERVER STATUS: ONLINE [NORMAL].")

func _interact_server_fan() -> void:
	if not core_boot_attempted:
		sfx_system_beep.play()
		await _show_dialogue("PLAYER", "Kipas pendingin server dalam keadaan mati.")
		return

	if not fan_activated:
		fan_activated = true
		server_fan.play("spin")
		sfx_server_boot.play()
		await _show_dialogue("COOLING UNIT", "EXHAUST FAN ACTIVE. SUHU RUANG SERVER STABIL.")
		_update_server_diagnostic_objective()
	else:
		sfx_system_beep.play()
		await _show_dialogue("COOLING UNIT", "RPM OPTIMAL.")

func _interact_server_rack(side: String) -> void:
	if not core_boot_attempted:
		sfx_system_beep.play()
		await _show_dialogue("PLAYER", "Rak server penuh kabel. Sebaiknya cek Core Terminal terlebih dahulu.")
		return

	sfx_system_beep.play()
	if side == "LEFT":
		rack_left_checked = true
		await _show_dialogue("LOG RAK BARAT", "NODE-A SYNCED. Status: Koneksi ke Konsol CCTV terdeteksi.")
	else:
		rack_right_checked = true
		await _show_dialogue("LOG RAK TIMUR", "NODE-B SYNCED. Catatan: Petugas terakhir menjatuhkan kartu akses di dekat terminal utama.")
	_update_server_diagnostic_objective()

func _update_server_diagnostic_objective() -> void:
	if fan_activated and rack_left_checked and rack_right_checked:
		objective_label.text = "Semua sistem siap! Kembali ke Core Terminal untuk booting server."

# ==============================================================================
# FASE 3: CCTV, KEYCARD & PINTU ADMIN
# ==============================================================================

func _interact_security_console() -> void:
	if not core_server_online:
		sfx_door_locked.play()
		await _show_dialogue("CONSOLE", "NO SIGNAL. NYALAKAN CORE SERVER TERLEBIH DAHULU.")
		return
	if not cctv_viewed:
		sfx_system_beep.play()
		player.can_move = false
		cctv_ui.start_cctv_sequence()
	else:
		sfx_cctv_static.play()
		await _show_dialogue("CONSOLE", "ERROR // CAMERA FEED CORRUPTED.")

func _on_cctv_finished() -> void:
	cctv_viewed = true
	security_console.texture = tex_console_glitch
	sfx_cctv_static.play()
	_trigger_error_flash()
	await _show_dialogue("PLAYER", "Bayangan apa tadi di koridor Gedung Administrasi?!")
	await _show_dialogue("PLAYER", "Dan lihat—ada kilauan kartu akses terjatuh di dekat Core Terminal!")

	sfx_system_beep.play()
	keycard_pickup.visible = true
	keycard_pickup.play("sparkle")
	current_state = SeqState.SEQ_2_6_KEYCARD_PICKUP
	objective_label.text = "Ambil Master Keycard yang terjatuh di dekat Core Terminal."
	player.can_move = true

func _pickup_master_keycard() -> void:
	if not keycard_pickup.visible or has_master_keycard:
		return
	has_master_keycard = true
	current_state = SeqState.SEQ_2_6B_REGISTER_KEYCARD
	sfx_item_pickup.play()
	keycard_pickup.visible = false
	item_popup.visible = true
	objective_label.text = "Daftarkan Master Keycard di Core Terminal sebelum membuka pintu Admin."
	await get_tree().create_timer(2.0).timeout
	item_popup.visible = false

func _interact_admin_door() -> void:
	if not has_master_keycard:
		sfx_door_locked.play()
		_trigger_error_flash()
		await _show_dialogue("SECURITY SYSTEM", "MASTER KEYCARD REQUIRED.")
		return

	if not keycard_registered:
		sfx_door_locked.play()
		_trigger_error_flash()
		await _show_dialogue("SECURITY SYSTEM", "KEYCARD UNREGISTERED. OTORISASI KARTU DI CORE TERMINAL TERLEBIH DAHULU.")
		objective_label.text = "Kembali ke Core Terminal untuk mendaftarkan Master Keycard."
		return

	sfx_keycard_beep.play()
	await get_tree().create_timer(0.3).timeout
	sfx_door_open.play()
	admin_door.play("open")
	player.can_move = false
	chapter_banner.visible = true
	await get_tree().create_timer(2.2).timeout

	var tw := create_tween()
	tw.tween_property(fade_rect, "modulate:a", 1.0, 1.2)
	await tw.finished
	get_tree().change_scene_to_file("res://Chapter3.tscn")

# --- Utilitas Visual & Dialog ---
func _activate_floor_cables() -> void:
	for cable in $WorldMap/FloorCables.get_children():
		if cable.has_method("set_powered"):
			cable.set_powered(true)

func _trigger_error_flash() -> void:
	error_flash.visible = true
	error_flash.modulate.a = 0.85
	var tw := create_tween()
	tw.tween_property(error_flash, "modulate:a", 0.0, 0.35)
	await tw.finished
	error_flash.visible = false

func _start_flicker_loop() -> void:
	while is_inside_tree():
		var is_on := randf() > 0.25
		flicker_light.texture = tex_light_on if is_on else tex_light_off
		if not is_on and not server_door_unlocked and randf() > 0.65 and not sfx_flicker_spark.playing:
			sfx_flicker_spark.play()
		await get_tree().create_timer(randf_range(0.08, 0.45)).timeout

func _show_dialogue(speaker: String, text: String) -> void:
	dialog_speaker.text = speaker
	dialog_text.text = text
	dialog_box.visible = true
	await get_tree().create_timer(2.4).timeout
	dialog_box.visible = false
