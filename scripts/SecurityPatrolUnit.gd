extends Node2D

signal player_spotted

@export_enum("sweep_camera", "patrol_drone") var patrol_mode: String = "sweep_camera"
@export var sweep_angle_deg: float = 40.0
@export var sweep_speed: float = 1.4
@export var patrol_distance: float = 96.0
@export var patrol_speed: float = 42.0

@onready var cone_pivot: Node2D = $ConePivot
@onready var vision_area: Area2D = $ConePivot/VisionArea

var active: bool = true
var t: float = 0.0
var start_y: float = 0.0

func _ready() -> void:
	start_y = position.y
	vision_area.collision_layer = 0
	vision_area.collision_mask = 0xFFFFFFFF
	vision_area.monitoring = true
	vision_area.body_entered.connect(_on_vision_body_entered)

func _process(delta: float) -> void:
	if not active:
		return
	t += delta
	if patrol_mode == "sweep_camera":
		cone_pivot.rotation_degrees = sin(t * sweep_speed) * sweep_angle_deg
	else:
		var phase := (sin(t * (patrol_speed / maxf(patrol_distance, 1.0)) * 2.0) + 1.0) * 0.5
		position.y = start_y + phase * patrol_distance
		cone_pivot.rotation_degrees = sin(t * 1.5) * 22.0

func _on_vision_body_entered(body: Node) -> void:
	if not active:
		return
	if body.name == "Player" or body.is_in_group("player"):
		player_spotted.emit()

func set_active(enabled: bool) -> void:
	active = enabled
	cone_pivot.visible = enabled
	vision_area.set_deferred("monitoring", enabled)
	var hum := get_node_or_null("DroneHum")
	if hum and hum is AudioStreamPlayer2D:
		if enabled:
			hum.play()
		else:
			hum.stop()
