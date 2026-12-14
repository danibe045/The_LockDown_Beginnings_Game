extends CharacterBody2D

@export var speed: float = 110.0
@export var step_interval: float = 0.35
@export var continuous_step_audio: bool = false

var facing: String = "down"
var can_move: bool = true
var _step_timer: float = 0.0

var current_interactable: Node = null:
	set(value):
		current_interactable = value
		$KeyPrompt.visible = value != null

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var footsteps: AudioStreamPlayer = $Footsteps

const IDLE_FRAME := {"down": 0, "left": 1, "right": 2, "up": 3}

#func _ready() -> void:
	#if footsteps and footsteps.stream:
		#print("Footsteps stream: ", footsteps.stream.resource_path)
	#else:
		#print("Footsteps stream: KOSONG")

func _physics_process(delta: float) -> void:
	if not can_move:
		velocity = Vector2.ZERO
		_step_timer = 0.0
		_stop_footsteps()
		_update_animation(Vector2.ZERO)
		return

	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = dir * speed
	move_and_slide()
	_push_boxes(dir)
	_update_animation(dir)
	_handle_footsteps(delta, dir)

func _handle_footsteps(delta: float, dir: Vector2) -> void:
	if not footsteps or not footsteps.stream:
		return

	var is_moving := can_move and dir != Vector2.ZERO and velocity.length() > 5.0
	if not is_moving:
		_step_timer = 0.0
		_stop_footsteps()
		return

	if continuous_step_audio:
		if not footsteps.playing:
			footsteps.pitch_scale = randf_range(0.96, 1.04)
			footsteps.play()
	else:
		_step_timer -= delta
		if _step_timer <= 0.0:
			_step_timer = step_interval
			footsteps.pitch_scale = randf_range(0.95, 1.05)
			footsteps.play()

func _stop_footsteps() -> void:
	if footsteps and footsteps.playing:
		footsteps.stop()

func _push_boxes(dir: Vector2) -> void:
	if dir == Vector2.ZERO:
		return
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var collider := collision.get_collider()
		if collider and collider.is_in_group("box"):
			var push_dir := -collision.get_normal()
			if absf(push_dir.x) > absf(push_dir.y):
				push_dir = Vector2(signf(push_dir.x), 0)
			else:
				push_dir = Vector2(0, signf(push_dir.y))
			if dir.dot(push_dir) > 0.5:
				collider.try_push(push_dir)

func _update_animation(dir: Vector2) -> void:
	if dir != Vector2.ZERO:
		if absf(dir.x) > absf(dir.y):
			facing = "right" if dir.x > 0 else "left"
		else:
			facing = "down" if dir.y > 0 else "up"
		sprite.play("walk_" + facing)
	else:
		sprite.animation = "idle"
		sprite.frame = IDLE_FRAME[facing]
		sprite.pause()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and current_interactable and can_move:
		current_interactable.interact(self)
