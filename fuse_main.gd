extends Node2D

@export var icon: Texture2D   # isi dengan gambar ikon fuse di Inspector
@export var fuse_pickup: Node2D

func _ready() -> void:
	$AnimatedSprite2D.play("blink")
	$Interactable.interacted.connect(_on_interacted)

func _on_interacted(_player: Node) -> void:
	GameState.has_fuse = true
	Events.item_acquired.emit("Industrial Fuse", icon)
	queue_free()
