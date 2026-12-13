extends StaticBody2D

enum State { LOCKED, UNLOCKED, OPEN }
var state: State = State.LOCKED
var transitioning: bool = false
var exit_area: Area2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var sfx_locked: AudioStreamPlayer = $SFXLocked
@onready var sfx_open: AudioStreamPlayer = $SFXOpen

func _ready() -> void:
	anim.play("locked")
	Events.door_unlocked.connect(unlock)
	$Interactable.interacted.connect(_on_interacted)
	$Interactable.position.y += 14.0
	_setup_exit_trigger()

func _setup_exit_trigger() -> void:
	exit_area = Area2D.new()
	exit_area.collision_layer = 0
	exit_area.collision_mask = 0xFFFFFFFF
	exit_area.monitoring = true
	var exit_shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(40, 64)
	exit_shape.position = Vector2(0, 16)
	exit_shape.shape = rect
	exit_area.add_child(exit_shape)
	add_child(exit_area)
	exit_area.body_entered.connect(_on_exit_entered)

func unlock() -> void:
	if state != State.LOCKED:
		return
	state = State.UNLOCKED
	anim.play("unlocked")

func open() -> void:
	if state != State.UNLOCKED:
		return
	state = State.OPEN
	sfx_open.play()
	if anim.sprite_frames and anim.sprite_frames.has_animation("opening"):
		anim.sprite_frames.set_animation_loop("opening", false)
		anim.play("opening")
		await get_tree().create_timer(0.3).timeout
	anim.play("open")
	shape.set_deferred("disabled", true)
	for body in $Interactable.get_overlapping_bodies():
		if body.is_in_group("player"):
			body.current_interactable = null
	$Interactable.set_deferred("monitoring", false)
	await get_tree().physics_frame
	for body in exit_area.get_overlapping_bodies():
		_on_exit_entered(body)

func _on_interacted(_player: Node) -> void:
	match state:
		State.LOCKED:
			sfx_locked.play()
			Events.dialog_requested.emit("SISTEM", ["DOOR LOCKED"])
		State.UNLOCKED:
			open()

func _on_exit_entered(body: Node) -> void:
	if state == State.OPEN and not transitioning and body.is_in_group("player"):
		transitioning = true
		Events.dialog_requested.emit("SISTEM", ["CHAPTER 1 - COMPLETED"])
		await get_tree().create_timer(1.5).timeout
		get_tree().change_scene_to_file("res://Chapter2.tscn")
