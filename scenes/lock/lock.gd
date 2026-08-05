extends Area2D

signal unlocked_changed(is_unlocked: bool)

@export var wall_path: NodePath

var _dead_bodies: Array[Node2D] = []
var _wall: Node
var is_unlocked := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	if not wall_path.is_empty():
		_wall = get_node_or_null(wall_path)


func _on_body_entered(body: Node2D) -> void:
	_dead_bodies.append(body)
	_update_lock_state()


func _on_body_exited(body: Node2D) -> void:
	if not _dead_bodies.has(body):
		return

	_dead_bodies.erase(body)
	_update_lock_state()


func _update_lock_state() -> void:
	var should_be_unlocked := not _dead_bodies.is_empty()
	if should_be_unlocked == is_unlocked:
		return

	is_unlocked = should_be_unlocked
	unlocked_changed.emit(is_unlocked)
	if _wall != null and _wall.has_method("set_unlocked"):
		_wall.set_unlocked(is_unlocked)
