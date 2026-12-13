extends Area2D

signal pressed
signal released

@export var tex_off: Texture2D
@export var tex_on: Texture2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var sfx_click: AudioStreamPlayer = $SFXClick
var boxes_on_plate: int = 0

func _ready() -> void:
	sprite.texture = tex_off
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("box"):
		body.snap_to(global_position)
		body.locked = true
		boxes_on_plate += 1
		if boxes_on_plate == 1:
			sprite.texture = tex_on
			sfx_click.play()
			pressed.emit()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("box"):
		boxes_on_plate -= 1
		if boxes_on_plate == 0:
			sprite.texture = tex_off
			released.emit()

func _process(_delta: float) -> void:
	pass
