extends Node2D

@export var icon: Texture2D   # isi dengan gambar ikon keycard di Inspector

func _ready() -> void:
	$AnimatedSprite2D.play("blink")
	$Interactable.interacted.connect(_on_interacted)

func _on_interacted(_player: Node) -> void:
	GameState.has_keycard = true
	Events.item_acquired.emit("Maintenance Keycard", icon)
	queue_free()
