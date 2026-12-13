extends CharacterBody2D

@export var push_speed: float = 60.0   # kecepatan kotak saat didorong (piksel/detik)

@onready var sfx_push: AudioStreamPlayer = $SFXPush

var locked: bool = false
var snapping: bool = false
var tween: Tween

func try_push(dir: Vector2) -> bool:
	if locked or snapping:
		return false
	var motion := dir * push_speed * get_physics_process_delta_time()
	var collision := move_and_collide(motion)
	if collision == null:
		if not sfx_push.playing:
			sfx_push.play()
		return true
	return false

func snap_to(target: Vector2) -> void:
	snapping = true
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(self, "global_position", target, 0.1)
	tween.finished.connect(func(): snapping = false)

func _ready() -> void:
	pass

func _process(_delta: float) -> void:
	pass
