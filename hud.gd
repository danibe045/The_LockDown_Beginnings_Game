extends CanvasLayer

const FONT_SIZE := 8
const CHARS_PER_SEC := 40.0

@onready var objective_label: Label = $Objective/Label
@onready var dialog_box: Control = $Dialog
@onready var dialog_name: Label = $Dialog/NameTag/Label
@onready var dialog_text: RichTextLabel = $Dialog/Text
@onready var dialog_arrow: Control = $Dialog/Arrow
@onready var popup: Control = $ItemPopup
@onready var popup_title: Label = $ItemPopup/Title
@onready var popup_name: Label = $ItemPopup/ItemName
@onready var popup_icon: TextureRect = $ItemPopup/Icon

var dialog_active: bool = false
var _popup_tween: Tween

func _ready() -> void:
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
	var tree := get_tree()
	if tree == null:
		return
	await tree.create_timer(0.15).timeout
	if not is_inside_tree():
		return
	for line in lines:
		await _type_line(str(line))
		if not is_inside_tree():
			return
		await _wait_for_confirm()
		if not is_inside_tree():
			return
	dialog_box.hide()
	dialog_active = false
	_set_player_can_move(true)

func _type_line(line: String) -> void:
	dialog_text.text = line
	dialog_text.visible_characters = 0
	var total := line.length()
	var elapsed := 0.0
	while dialog_text.visible_characters < total and is_inside_tree():
		var tree := get_tree()
		if tree == null:
			return
		await tree.process_frame
		if not is_inside_tree():
			return
		if Input.is_action_just_pressed("interact"):
			break
		elapsed += get_process_delta_time()
		dialog_text.visible_characters = mini(total, int(elapsed * CHARS_PER_SEC))
	dialog_text.visible_characters = -1

func _wait_for_confirm() -> void:
	dialog_arrow.show()
	while is_inside_tree():
		var tree := get_tree()
		if tree == null:
			return
		await tree.process_frame
		if not is_inside_tree():
			return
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
	var tree := get_tree()
	if tree != null:
		tree.call_group("player", "set", "can_move", value)
