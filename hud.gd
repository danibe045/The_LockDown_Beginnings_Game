extends CanvasLayer

const FONT_SIZE := 8
const CHARS_PER_SEC := 40.0

@onready var objective_label: Label = $Objective/Label
@onready var dialog_box: Control = $Dialog
@onready var dialog_name: Label = $Dialog/NameTag/Label
@onready var dialog_text: Label = $Dialog/Text
@onready var dialog_arrow: Control = $Dialog/Arrow
@onready var popup: Control = $ItemPopup
@onready var popup_title: Label = $ItemPopup/Title
@onready var popup_name: Label = $ItemPopup/ItemName
@onready var popup_icon: TextureRect = $ItemPopup/Icon

var dialog_active: bool = false
var _popup_tween: Tween

func _ready() -> void:
	print("objective_label: ", objective_label)
	print("dialog_name: ", dialog_name)
	print("dialog_text: ", dialog_text)
	print("popup_title: ", popup_title)
	print("popup_name: ", popup_name)
	for label in [objective_label, dialog_name, dialog_text, popup_title, popup_name]:
		label.add_theme_font_size_override("font_size", FONT_SIZE)
	for label in [objective_label, dialog_name, dialog_text, popup_title, popup_name]:
		label.add_theme_font_size_override("font_size", FONT_SIZE)
	popup_title.text = "ITEM ACQUIRED"
	popup_title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.5))
	dialog_box.hide()
	dialog_arrow.hide()
	popup.hide()
	_animate_arrow()
	Events.objective_changed.connect(set_objective)
	Events.dialog_requested.connect(show_dialog)
	Events.item_acquired.connect(show_item)

func _animate_arrow() -> void:
	var base_y := dialog_arrow.position.y
	var tween := create_tween().set_loops()
	tween.tween_property(dialog_arrow, "position:y", base_y + 2.0, 0.4)
	tween.tween_property(dialog_arrow, "position:y", base_y, 0.4)

func set_objective(text: String) -> void:
	objective_label.text = text

func show_dialog(speaker: String, lines: Array) -> void:
	if dialog_active:
		return
	dialog_active = true
	_set_player_can_move(false)
	dialog_name.text = speaker
	dialog_box.show()
	await get_tree().create_timer(0.15).timeout   # E yang sama tidak langsung menutup dialog
	for line in lines:
		await _type_line(str(line))
		await _wait_for_confirm()
	dialog_box.hide()
	dialog_active = false
	_set_player_can_move(true)

func _type_line(line: String) -> void:
	dialog_text.text = line
	dialog_text.visible_characters = 0
	var total := line.length()
	var elapsed := 0.0
	while dialog_text.visible_characters < total:
		await get_tree().process_frame
		if Input.is_action_just_pressed("interact"):
			break   # tekan E saat mengetik: tampilkan semua teks
		elapsed += get_process_delta_time()
		dialog_text.visible_characters = mini(total, int(elapsed * CHARS_PER_SEC))
	dialog_text.visible_characters = -1

func _wait_for_confirm() -> void:
	dialog_arrow.show()
	while true:
		await get_tree().process_frame
		if Input.is_action_just_pressed("interact"):
			break
	dialog_arrow.hide()

func show_item(item_name: String, icon: Texture2D) -> void:
	popup_name.text = item_name
	popup_icon.texture = icon
	popup.modulate.a = 0.0
	popup.show()
	if _popup_tween:
		_popup_tween.kill()
	_popup_tween = create_tween()
	_popup_tween.tween_property(popup, "modulate:a", 1.0, 0.25)
	_popup_tween.tween_interval(2.2)
	_popup_tween.tween_property(popup, "modulate:a", 0.0, 0.4)
	_popup_tween.tween_callback(popup.hide)

func _set_player_can_move(value: bool) -> void:
	get_tree().call_group("player", "set", "can_move", value)
