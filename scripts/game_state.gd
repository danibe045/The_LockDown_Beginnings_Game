extends Node
var has_access_disk: bool = false
var power_on: bool = false

func reset() -> void:
	has_access_disk = false
	power_on = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
