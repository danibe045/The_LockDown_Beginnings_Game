class_name Interactable
extends Area2D

signal interacted(player: Node)

var _player: Node = null

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2   # mendeteksi Player (layer 2)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player = body
		body.current_interactable = self

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player") and body.current_interactable == self:
		body.current_interactable = null
	if body == _player:
		_player = null

func _exit_tree() -> void:
	if is_instance_valid(_player) and _player.current_interactable == self:
		_player.current_interactable = null

func interact(player: Node) -> void:
	interacted.emit(player)
