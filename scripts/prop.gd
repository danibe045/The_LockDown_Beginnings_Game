@tool
extends StaticBody2D

@export var texture: Texture2D:
	set(value):
		texture = value
		_refresh()
		
@export var texture_on: Texture2D   # untuk objek yang bisa menyala (meja, server rack)

@export var collision_size: Vector2 = Vector2(32, 32):
	set(value):
		collision_size = value
		_refresh()

@export var collision_offset: Vector2 = Vector2.ZERO:
	set(value):
		collision_offset = value
		_refresh()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_refresh()
	if not Engine.is_editor_hint() and texture_on != null:
		add_to_group("powered")

func _refresh() -> void:
	if not is_node_ready():
		return
	$Sprite2D.texture = texture
	var shape := RectangleShape2D.new()
	shape.size = collision_size
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position = collision_offset

func set_powered(on: bool) -> void:
	$Sprite2D.texture = texture_on if on else texture


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
