extends StaticBody2D

enum State { LOCKED, UNLOCKED, OPEN }
var state: State = State.LOCKED

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	anim.play("locked")
	Events.door_unlocked.connect(unlock)
	$Interactable.interacted.connect(_on_interacted)

func unlock() -> void:
	if state != State.LOCKED:
		return
	state = State.UNLOCKED
	anim.play("unlocked")

func open() -> void:
	if state != State.UNLOCKED:
		return
	state = State.OPEN
	anim.play("opening")
	AudioManager.play_sfx("door")   # <-- di sini
	await anim.animation_finished
	anim.play("open")
	shape.set_deferred("disabled", true)
	for body in $Interactable.get_overlapping_bodies():
		if body.is_in_group("player"):
			body.current_interactable = null
	$Interactable.set_deferred("monitoring", false)

func _on_interacted(_player: Node) -> void:
	match state:
		State.LOCKED:
			Events.dialog_requested.emit("SISTEM", ["DOOR LOCKED"])
		State.UNLOCKED:
			open()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
