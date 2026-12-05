extends Node2D

@export var tex_off: Texture2D
@export var tex_insert: Texture2D
@export var tex_verifying: Texture2D
@export var tex_granted: Texture2D

@onready var sprite: Sprite2D = $Sprite2D
var busy: bool = false

func _ready() -> void:
	add_to_group("powered")
	sprite.texture = tex_off
	$Interactable.interacted.connect(_on_interacted)

func set_powered(on: bool) -> void:
	sprite.texture = tex_insert if on else tex_off

func _on_interacted(_player: Node) -> void:
	if busy:
		return
	if not GameState.power_on:
		Events.dialog_requested.emit("SISTEM", ["Terminal tidak merespons."])
		return
	if not GameState.has_access_disk:
		Events.dialog_requested.emit("TERMINAL", ["INSERT ACCESS DEVICE"])
		return
	busy = true
	sprite.texture = tex_verifying
	await get_tree().create_timer(2.0).timeout
	sprite.texture = tex_granted
	Events.door_unlocked.emit()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
