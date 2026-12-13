extends Node2D

@export var icon: Texture2D

func _ready() -> void:
	if has_node("AnimatedSprite2D"):
		$AnimatedSprite2D.play("blink")
	$Interactable.interacted.connect(_on_interacted)

func _on_interacted(_player: Node) -> void:
	GameState.has_wrench = true
	Events.item_acquired.emit("Wrench", icon)
	Events.wrench_collected.emit()
	queue_free()
