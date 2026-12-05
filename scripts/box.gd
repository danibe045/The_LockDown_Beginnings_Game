extends CharacterBody2D

@export var push_speed: float = 60.0   # kecepatan kotak saat didorong (piksel/detik)

var locked: bool = false
var snapping: bool = false
var tween: Tween

func try_push(dir: Vector2) -> bool:
	if locked or snapping:
		return false
	var motion := dir * push_speed * get_physics_process_delta_time()
	var collision := move_and_collide(motion)
	return collision == null

func snap_to(target: Vector2) -> void:
	snapping = true
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(self, "global_position", target, 0.1)
	tween.finished.connect(func(): snapping = false)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
