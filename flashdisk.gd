extends Node2D

@export var icon: Texture2D   # flashdisk_icon.png

@onready var sfx_pickup: AudioStreamPlayer = $SFXPickup

func _ready() -> void:
	$AnimatedSprite2D.play("blink")
	$Interactable.interacted.connect(_on_interacted)

func _on_interacted(_player: Node) -> void:
	GameState.has_access_disk = true
	Events.item_acquired.emit("Security Access Disk", icon)
	
	# Sembunyikan visual dan matikan interaksi agar tidak terambil 2x
	$AnimatedSprite2D.hide()
	$Interactable.set_deferred("monitoring", false)
	
	# Putar suara dan tunggu sampai selesai baru hapus objek
	sfx_pickup.play()
	await sfx_pickup.finished
	queue_free()

func _process(_delta: float) -> void:
	pass
