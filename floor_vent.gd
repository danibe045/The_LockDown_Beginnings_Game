extends Node2D

enum State { CLOSED, OPEN_WITH_FUSE, EMPTY }
var state: State = State.CLOSED
var has_wrench: bool = false

@export var texture_closed: Texture2D
@export var texture_open: Texture2D
@export var texture_cover: Texture2D
@export var fuse_icon: Texture2D
@export var cover_offset: Vector2 = Vector2(26, 4)

@onready var sprite: Sprite2D = $VentSprite
@onready var cover_sprite: Sprite2D = $CoverSprite
@onready var fuse_sprite: AnimatedSprite2D = get_node_or_null("FuseSprite")

func _ready() -> void:
	if texture_closed:
		sprite.texture = texture_closed
	if texture_cover:
		cover_sprite.texture = texture_cover
	cover_sprite.visible = false
	
	if fuse_sprite:
		fuse_sprite.visible = false
	
	$Interactable.interacted.connect(_on_interacted)
	
	if Events.has_signal("wrench_collected"):
		Events.wrench_collected.connect(_on_wrench_collected)

func _on_wrench_collected() -> void:
	has_wrench = true

func _on_interacted(player: Node) -> void:
	match state:
		State.CLOSED:
			if _cek_punya_wrench(player):
				buka_ventilasi()
			else:
				Events.dialog_requested.emit("SISTEM", ["VENTILASI DIBAUT RAPAT. BUTUH WRENCH."])
		
		State.OPEN_WITH_FUSE:
			ambil_fuse()

func _cek_punya_wrench(player: Node) -> bool:
	if has_wrench or GameState.has_wrench:
		return true
	if "has_wrench" in player and player.has_wrench:
		return true
	if "has_wrench" in Events and Events.has_wrench:
		return true
	return false

func buka_ventilasi() -> void:
	state = State.OPEN_WITH_FUSE
	if texture_open:
		sprite.texture = texture_open
	
	if fuse_sprite:
		fuse_sprite.visible = true
		fuse_sprite.play("blink")
	
	cover_sprite.position = Vector2.ZERO
	cover_sprite.visible = true
	var tween := create_tween()
	tween.tween_property(cover_sprite, "position", cover_offset, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	Events.dialog_requested.emit("SISTEM", ["BAUT VENTILASI TERBUKA. ADA SEKERING (FUSE) DI DALAMNYA."])

func ambil_fuse() -> void:
	state = State.EMPTY
	GameState.has_fuse = true
	
	if fuse_sprite:
		fuse_sprite.stop()
		fuse_sprite.visible = false
	
	Events.dialog_requested.emit("ITEM", ["SEKERING (FUSE) DIAMBIL"])
	Events.item_acquired.emit("Industrial Fuse", fuse_icon)
	if Events.has_signal("fuse_collected"):
		Events.fuse_collected.emit()
	
	for body in $Interactable.get_overlapping_bodies():
		if body.is_in_group("player"):
			body.current_interactable = null
	$Interactable.set_deferred("monitoring", false)
