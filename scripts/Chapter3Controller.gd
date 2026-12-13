extends Node2D

enum SeqState {
	CH3_INTRO,
	CH3_FIND_CHIP,
	CH3_UNLOCK_GATE,
	CH3_STEALTH_SYNC,
	CH3_EXIT_OPEN,
	CH3_COMPLETE
}

var current_state: SeqState = SeqState.CH3_INTRO
var has_override_chip: bool = false
var node_a_synced: bool = false
var node_b_synced: bool = false
var sync_timer: float = 35.0
var is_timer_running: bool = false
var alarm_triggered: bool = false

# Variabel PIN Acak & Status Petunjuk
var pin_node_a: Array[int] = [4, 7, 2, 9]
var pin_node_b: Array[int] = [8, 3, 5, 1]
var found_pin_a: bool = false
var found_pin_b: bool = false
var locker_list: Array[Node] = []

# Referensi Node WorldMap
@onready var player: CharacterBody2D = $Player
@onready var checkpoint_marker: Marker2D = $WorldMap/CheckpointMarker
@onready var security_desk: Sprite2D = $WorldMap/SecurityDesk
@onready var override_chip: AnimatedSprite2D = $WorldMap/OverrideChipPickup
@onready var lobby_gate: Sprite2D = $WorldMap/LobbyGate
@onready var lobby_gate_col: CollisionShape2D = $WorldMap/LobbyGate/StaticBody2D/CollisionShape2D
@onready var patrol_cam_1: Node2D = $WorldMap/PatrolCamera1
@onready var patrol_cam_2: Node2D = get_node_or_null("WorldMap/PatrolCamera2")
@onready var patrol_drone: Node2D = $WorldMap/PatrolDrone1
@onready var terminal_a: Sprite2D = $WorldMap/OverdriveTerminalA
@onready var terminal_b: Sprite2D = $WorldMap/OverdriveTerminalB
@onready var exit_door: Sprite2D = $WorldMap/MainExitDoor

# Referensi Node UI
@onready var objective_label: Label = $UI/HUD/ObjectivePanel/Label
@onready var timer_panel: NinePatchRect = $UI/HUD/TimerPanel
@onready var timer_label: Label = $UI/HUD/TimerPanel/Label
@onready var dialog_box: NinePatchRect = $UI/HUD/DialogBox
@onready var dialog_name: Label = $UI/HUD/DialogBox/NameTag/Label
@onready var dialog_text: Label = $UI/HUD/DialogBox/TextLabel
@onready var alert_flash: TextureRect = $UI/HUD/AlertFlash
@onready var item_popup: NinePatchRect = $UI/HUD/ItemPopup
@onready var complete_banner: NinePatchRect = $UI/HUD/ChapterCompleteBanner
@onready var fade_rect: ColorRect = $UI/HUD/FadeRect
@onready var end_screen: Control = $UI/HUD/EndScreen
@onready var overdrive_ui: Control = $UI/OverdriveSyncUI

# Referensi Audio
@onready var sfx_pickup: AudioStreamPlayer = $SFXItemPickup
@onready var sfx_door: AudioStreamPlayer = $SFXDoorOpen
@onready var sfx_alarm: AudioStreamPlayer = $SFXStealthAlarm
@onready var sfx_synced: AudioStreamPlayer = $SFXOverdriveSynced
@onready var sfx_tick: AudioStreamPlayer = $SFXTimerTick
@onready var sfx_beep: AudioStreamPlayer = $SFXSystemBeep

# Preload Textures Chapter 3
var tex_gate_open := preload("res://art/chp3/admin_tiles/door_lobby_open.png")
var tex_exit_open := preload("res://art/chp3/admin_tiles/door_exit_open.png")
var tex_term_a_on := preload("res://art/chp3/story_objects/terminal_node_a_on.png")
var tex_term_b_on := preload("res://art/chp3/story_objects/terminal_node_b_on.png")



func _ready() -> void:
	dialog_box.visible = false
	timer_panel.visible = false
	alert_flash.visible = false
	item_popup.visible = false
	complete_banner.visible = false
	end_screen.visible = false
	overdrive_ui.visible = false

	_generate_random_pins()
	_setup_clue_lockers()
	_setup_terminal_collisions()

	player.can_move = true
	player.interacted_with.connect(_on_player_interact)

	overdrive_ui.puzzle_solved.connect(_on_overdrive_solved)
	overdrive_ui.puzzle_closed.connect(func():
		player.can_move = true
	)

	_connect_vision_area(patrol_cam_1)
	_connect_vision_area(patrol_cam_2)
	_connect_vision_area(patrol_drone)

	_run_intro_sequence()



func _setup_terminal_collisions() -> void:
	for term in [terminal_a, terminal_b]:
		if term == null:
			continue

		if not term.has_node("SolidBody"):
			var body := StaticBody2D.new()
			body.name = "SolidBody"

			var col := CollisionShape2D.new()
			var rect := RectangleShape2D.new()

			rect.size = Vector2(26, 16)
			col.shape = rect
			col.position = Vector2(0, 10)

			body.add_child(col)
			term.add_child(body)

func _generate_random_pins() -> void:
	randomize()
	pin_node_a = [randi() % 10, randi() % 10, randi() % 10, randi() % 10]
	pin_node_b = [randi() % 10, randi() % 10, randi() % 10, randi() % 10]


func _setup_clue_lockers() -> void:
	locker_list.clear()
	var props_node := get_node_or_null("WorldMap/Props")
	if not props_node:
		return
	for child in props_node.get_children():
		if "locker" in child.name.to_lower():
			locker_list.append(child)
			child.add_to_group("interactable")

			# 1. Tambahkan Zona Interaksi (Area2D)
			if not child.has_node("InteractZone"):
				var area := Area2D.new()
				area.name = "InteractZone"
				var col := CollisionShape2D.new()
				var circle := CircleShape2D.new()
				circle.radius = 28.0
				col.shape = circle
				area.add_child(col)
				child.add_child(area)

			# 2. Tambahkan Penahan Fisik (StaticBody2D) agar lemari tidak tembus
			if not child.has_node("SolidBody"):
				var body := StaticBody2D.new()
				body.name = "SolidBody"
				var box_col := CollisionShape2D.new()
				var rect := RectangleShape2D.new()
				rect.size = Vector2(28, 18)
				box_col.shape = rect
				box_col.position = Vector2(0, 12)
				body.add_child(box_col)
				child.add_child(body)


func _connect_vision_area(unit: Node2D) -> void:
	if not unit:
		return
	var vision_area := unit.get_node_or_null("ConePivot/VisionArea")
	if vision_area:
		vision_area.body_entered.connect(_on_vision_body_entered)


func _process(delta: float) -> void:
	if is_timer_running and not (node_a_synced and node_b_synced):
		var prev_sec := int(ceil(sync_timer))
		sync_timer -= delta
		var cur_sec := int(ceil(sync_timer))

		if cur_sec < prev_sec and cur_sec > 0:
			sfx_tick.play()

		timer_label.text = "OVERRIDE SYNC: %.1fs" % maxf(sync_timer, 0.0)

		if sync_timer <= 0.0:
			is_timer_running = false
			_trigger_stealth_reset("Waktu sinkronisasi habis! Sistem kembali terkunci.")


func _run_intro_sequence() -> void:
	current_state = SeqState.CH3_INTRO
	player.can_move = false
	fade_rect.color = Color(0, 0, 0, 1)
	var tw := create_tween()
	tw.tween_property(fade_rect, "color:a", 0.0, 1.0)
	await tw.finished

	sfx_beep.play()
	await _show_dialog("SYSTEM", "CHAPTER 3: ADMIN LOBBY // PERIMETER LOCKDOWN")
	await _show_dialog("PLAYER", "Area lobi utama dijaga kamera dan drone patroli. Aku butuh Override Chip untuk membuka gerbang.")
	current_state = SeqState.CH3_FIND_CHIP
	objective_label.text = "Ambil Security Override Chip di area pos keamanan."
	player.can_move = true


func _on_player_interact(target: Node) -> void:
	if target == security_desk:
		sfx_beep.play()
		await _show_dialog("LOG POS KEAMANAN", "Catatan: Override Chip tertinggal di pos keamanan. Kode PIN terminal disimpan terpisah di loker-loker aula.")

	elif target == override_chip and not has_override_chip:
		has_override_chip = true
		override_chip.visible = false
		override_chip.remove_from_group("interactable")
		sfx_pickup.play()
		_show_item_popup()
		current_state = SeqState.CH3_UNLOCK_GATE
		objective_label.text = "Gunakan Override Chip pada Lobby Gate."

	elif target == lobby_gate:
		if not has_override_chip:
			sfx_beep.play()
			await _show_dialog("LOBBY GATE", "AKSES DITOLAK. Dibutuhkan Security Override Chip.")
		elif current_state == SeqState.CH3_UNLOCK_GATE:
			sfx_door.play()
			lobby_gate.texture = tex_gate_open
			lobby_gate_col.set_deferred("disabled", true)
			lobby_gate.remove_from_group("interactable")
			current_state = SeqState.CH3_STEALTH_SYNC
			objective_label.text = "Periksa loker aula untuk mencari PIN, lalu sinkronkan Node A & B!"
			await _show_dialog("SYSTEM", "Gerbang terbuka. Cari catatan PIN pada loker di aula dan aktifkan kedua Overdrive Node!")

	elif target in locker_list:
		var idx := locker_list.find(target)
		sfx_beep.play()
		if idx % 2 == 0:
			found_pin_a = true
			var code_a_str := "%02d - %02d - %02d - %02d" % [pin_node_a[0], pin_node_a[1], pin_node_a[2], pin_node_a[3]]
			await _show_dialog("MEMO TEKNISI (NODE A)", "Kertas catatan ditemukan: PIN Overdrive Node A = [ %s ]." % code_a_str)
		else:
			found_pin_b = true
			var code_b_str := "%02d - %02d - %02d - %02d" % [pin_node_b[0], pin_node_b[1], pin_node_b[2], pin_node_b[3]]
			await _show_dialog("LOG KEAMANAN (NODE B)", "Arsip loker mencatat: PIN Overdrive Node B = [ %s ]." % code_b_str)
		_update_sync_objective()

	elif target == terminal_a and current_state == SeqState.CH3_STEALTH_SYNC:
		if node_a_synced:
			await _show_dialog("NODE A", "Overdrive Node A sudah tersinkronisasi.")
		else:
			player.can_move = false
			overdrive_ui.open_puzzle("A", pin_node_a, found_pin_a)

	elif target == terminal_b and current_state == SeqState.CH3_STEALTH_SYNC:
		if node_b_synced:
			await _show_dialog("NODE B", "Overdrive Node B sudah tersinkronisasi.")
		else:
			player.can_move = false
			overdrive_ui.open_puzzle("B", pin_node_b, found_pin_b)

	elif target == exit_door:
		if node_a_synced and node_b_synced:
			_complete_chapter_3()
		else:
			sfx_beep.play()
			await _show_dialog("MAIN EXIT", "Pintu keluar utama terkunci. Sinkronkan Node A dan Node B terlebih dahulu.")


func _update_sync_objective() -> void:
	if current_state != SeqState.CH3_STEALTH_SYNC:
		return
	if found_pin_a and found_pin_b:
		objective_label.text = "Kedua PIN didapat! Sinkronkan Node A & Node B sebelum waktu habis!"
	elif found_pin_a:
		objective_label.text = "PIN A didapat! Cari PIN B di loker lain atau langsung sinkronkan!"
	elif found_pin_b:
		objective_label.text = "PIN B didapat! Cari PIN A di loker lain atau langsung sinkronkan!"


func _on_overdrive_solved(terminal_id: String) -> void:
	overdrive_ui.visible = false
	player.can_move = true

	if terminal_id == "A":
		node_a_synced = true
		terminal_a.texture = tex_term_a_on
		sfx_synced.play()
	elif terminal_id == "B":
		node_b_synced = true
		terminal_b.texture = tex_term_b_on
		sfx_synced.play()

	if node_a_synced and node_b_synced:
		is_timer_running = false
		timer_panel.visible = false
		current_state = SeqState.CH3_EXIT_OPEN
		exit_door.texture = tex_exit_open
		objective_label.text = "Kedua node aktif! Menuju Main Exit Door di ujung timur."
		await _show_dialog("SYSTEM", "OVERDRIVE SYNCED! Pintu keluar utama telah terbuka.")
	else:
		if not is_timer_running:
			sync_timer = 35.0
			is_timer_running = true
			timer_panel.visible = true
		objective_label.text = "Node %s aktif! Cepat sinkronkan node satunya sebelum waktu habis!" % terminal_id


func _on_vision_body_entered(body: Node2D) -> void:
	if body == player and not alarm_triggered and current_state == SeqState.CH3_STEALTH_SYNC:
		_trigger_stealth_reset("TERDETEKSI! Sensor keamanan mengunci ulang terminal.")


func _trigger_stealth_reset(reason: String) -> void:
	alarm_triggered = true
	is_timer_running = false
	timer_panel.visible = false
	overdrive_ui.visible = false
	player.can_move = false

	sfx_alarm.play()
	alert_flash.visible = true
	await get_tree().create_timer(0.6).timeout
	alert_flash.visible = false

	await _show_dialog("SECURITY ALERT", reason)

	node_a_synced = false
	node_b_synced = false
	terminal_a.texture = preload("res://art/chp3/story_objects/terminal_node_a_off.png")
	terminal_b.texture = preload("res://art/chp3/story_objects/terminal_node_b_off.png")
	player.global_position = lobby_gate.global_position + Vector2(36, 0)
	objective_label.text = "Hindari deteksi dan sinkronkan Terminal Node A & Node B!"

	player.can_move = true
	alarm_triggered = false


func _complete_chapter_3() -> void:
	if current_state == SeqState.CH3_COMPLETE:
		return
	current_state = SeqState.CH3_COMPLETE
	player.can_move = false

	sfx_door.play()
	complete_banner.visible = true
	await get_tree().create_timer(2.2).timeout
	complete_banner.visible = false

	var tw := create_tween()
	tw.tween_property(fade_rect, "color:a", 1.0, 1.2)
	await tw.finished
	end_screen.visible = true


func _show_dialog(speaker: String, message: String) -> void:
	dialog_name.text = speaker
	dialog_text.text = message
	dialog_box.visible = true
	await get_tree().create_timer(2.4).timeout
	dialog_box.visible = false


func _show_item_popup() -> void:
	item_popup.visible = true
	await get_tree().create_timer(2.2).timeout
	item_popup.visible = false
