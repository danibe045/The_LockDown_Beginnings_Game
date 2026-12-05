extends Node
signal power_restored
signal door_unlocked
signal objective_changed(text: String)
signal dialog_requested(speaker: String, lines: Array)
signal item_acquired(item_name: String, icon: Texture2D)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
