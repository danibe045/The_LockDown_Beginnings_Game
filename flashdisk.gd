extends Node2D

@export var icon: Texture2D   # flashdisk_icon.png

func _ready() -> void:
	$AnimatedSprite2D.play("blink")
	$Interactable.interacted.connect(_on_interacted)

func _on_interacted(_player: Node) -> void:
	GameState.has_access_disk = true
	Events.item_acquired.emit("Security Access Disk", icon)
	queue_free()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
