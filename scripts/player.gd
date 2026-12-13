extends CharacterBody2D
@export var speed: float = 110.0
var facing: String = "down"
var can_move: bool = true

var current_interactable: Node = null:
	set(value):
		current_interactable = value
		$KeyPrompt.visible = value != null

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var footsteps: AudioStreamPlayer = $Footsteps

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("Footsteps stream: ", footsteps.stream.resource_path if footsteps.stream else "KOSONG")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _physics_process(_delta: float) -> void:
	if not can_move:
		velocity = Vector2.ZERO
		_update_animation(Vector2.ZERO)
		return
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = dir * speed
	move_and_slide()
	_push_boxes(dir)
	_update_animation(dir)

func _push_boxes(dir: Vector2) -> void:
	if dir == Vector2.ZERO:
		return
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var collider := collision.get_collider()
		if collider and collider.is_in_group("box"):
			var push_dir := -collision.get_normal()
			# pakai sumbu dominan supaya dorongan selalu lurus
			if absf(push_dir.x) > absf(push_dir.y):
				push_dir = Vector2(signf(push_dir.x), 0)
			else:
				push_dir = Vector2(0, signf(push_dir.y))
			if dir.dot(push_dir) > 0.5:
				collider.try_push(push_dir)

const IDLE_FRAME := {"down": 0, "left": 1, "right": 2, "up": 3}

func _update_animation(dir: Vector2) -> void:
	if dir != Vector2.ZERO:
		if absf(dir.x) > absf(dir.y):
			facing = "right" if dir.x > 0 else "left"
		else:
			facing = "down" if dir.y > 0 else "up"
		sprite.play("walk_" + facing)
		if not footsteps.playing:
			footsteps.play()
	else:
		sprite.animation = "idle"
		sprite.frame = IDLE_FRAME[facing]
		sprite.pause()
		if footsteps.playing:
			footsteps.stop()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and current_interactable and can_move:
		current_interactable.interact(self)
