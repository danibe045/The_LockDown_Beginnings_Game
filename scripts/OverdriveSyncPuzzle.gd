extends Control

signal puzzle_solved(terminal_id: String)
signal puzzle_closed

var current_terminal: String = "A"
var target_digits: Array[int] = [4, 7, 2, 9]
var current_digits: Array[int] = [0, 0, 0, 0]
var digit_buttons: Array[Button] = []

@onready var title_label: Label = $Board/TitleLabel
@onready var target_label: Label = $Board/TargetLabel
@onready var grid_box: HBoxContainer = $Board/TumblerRow
@onready var status_label: Label = $Board/StatusLabel
@onready var sfx_click: AudioStreamPlayer = $SFXClick
@onready var sfx_match: AudioStreamPlayer = $SFXMatch


func _ready() -> void:
	visible = false
	for i in range(4):
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(68, 76)
		btn.text = "00"
		btn.pressed.connect(_on_tumbler_pressed.bind(i))
		grid_box.add_child(btn)
		digit_buttons.append(btn)


func open_puzzle(terminal_id: String, custom_code: Array[int], clue_found: bool) -> void:
	current_terminal = terminal_id
	target_digits = custom_code
	visible = true

	if terminal_id == "A":
		title_label.text = "OVERDRIVE NODE A // SECURITY SYNC"
	else:
		title_label.text = "OVERDRIVE NODE B // FINAL LOCKDOWN"

	if clue_found:
		target_label.text = "DECRYPTED PIN:  [ %02d ]  [ %02d ]  [ %02d ]  [ %02d ]" % [
			target_digits[0], target_digits[1], target_digits[2], target_digits[3]
		]
	else:
		target_label.text = "PIN UNKNOWN: [ ?? ] [ ?? ] [ ?? ] [ ?? ] (CEK LOKER!)"

	for i in range(4):
		current_digits[i] = (target_digits[i] + 3 + i) % 10
	_refresh_ui()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		visible = false
		puzzle_closed.emit()


func _on_tumbler_pressed(idx: int) -> void:
	current_digits[idx] = (current_digits[idx] + 1) % 10
	if current_digits[idx] == target_digits[idx]:
		sfx_match.play()
	else:
		sfx_click.play()
	_refresh_ui()
	_check_solved()


func _refresh_ui() -> void:
	var matched := 0
	for i in range(4):
		var btn := digit_buttons[i]
		var is_match := current_digits[i] == target_digits[i]
		if is_match:
			matched += 1
			btn.text = "%02d\n[OK]" % current_digits[i]
			btn.modulate = Color(0.45, 1.0, 0.65, 1.0)
		else:
			btn.text = "%02d\n[+]" % current_digits[i]
			btn.modulate = Color(0.65, 0.9, 1.0, 1.0)
	status_label.text = "ALIGNED: %d / 4  (CLICK TUMBLERS OR ESC)" % matched


func _check_solved() -> void:
	for i in range(4):
		if current_digits[i] != target_digits[i]:
			return
	status_label.text = "NODE %s OVERDRIVE SYNCED!" % current_terminal
	await get_tree().create_timer(0.55).timeout
	visible = false
	puzzle_solved.emit(current_terminal)
