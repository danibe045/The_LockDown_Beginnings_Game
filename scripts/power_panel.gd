extends Node2D
@export var tex_on: Texture2D
@onready var sprite: Sprite2D = $Sprite2D
var active: bool = false

func activate() -> void:
	if active:
		return
	active = true
	sprite.texture = tex_on
	GameState.power_on = true
	Events.power_restored.emit()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
