extends CharacterBody2D

@export var move_speed: float = 115.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var interact_area: Area2D = $InteractArea

var last_dir: String = "down"
var can_move: bool = true
var nearby_interactables: Array[Node] = []

signal interacted_with(target: Node)

func _ready() -> void:
	interact_area.body_entered.connect(_on_body_entered)
	interact_area.body_exited.connect(_on_body_exited)
	interact_area.area_entered.connect(_on_area_entered)
	interact_area.area_exited.connect(_on_area_exited)

func _physics_process(_delta: float) -> void:
	if not can_move:
		velocity = Vector2.ZERO
		_play_idle()
		return

	var input_vec := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input_vec * move_speed
	move_and_slide()

	if input_vec != Vector2.ZERO:
		_update_direction(input_vec)
		anim.play("walk_" + last_dir)
	else:
		_play_idle()

func _unhandled_input(event: InputEvent) -> void:
	if not can_move:
		return
	if event.is_action_pressed("interact") and nearby_interactables.size() > 0:
		var closest: Node = null
		var min_dist := INF
		for item in nearby_interactables:
			if item is CanvasItem and not item.visible:
				continue
			var dist := global_position.distance_squared_to(item.global_position)
			if dist < min_dist:
				min_dist = dist
				closest = item
		if closest != null:
			interacted_with.emit(closest)

func _update_direction(dir: Vector2) -> void:
	if abs(dir.x) > abs(dir.y):
		last_dir = "right" if dir.x > 0 else "left"
	else:
		last_dir = "down" if dir.y > 0 else "up"

func _play_idle() -> void:
	anim.play("idle_" + last_dir)

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("interactable") and body not in nearby_interactables:
		nearby_interactables.append(body)

func _on_body_exited(body: Node) -> void:
	nearby_interactables.erase(body)

func _on_area_entered(area: Area2D) -> void:
	var owner_node := area.get_parent()
	if owner_node and owner_node.is_in_group("interactable") and owner_node not in nearby_interactables:
		nearby_interactables.append(owner_node)

func _on_area_exited(area: Area2D) -> void:
	var owner_node := area.get_parent()
	nearby_interactables.erase(owner_node)
