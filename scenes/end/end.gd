extends Area2D

@onready var sprite_2d: Sprite2D = $Sprite2D

const OPENED_DOOR = preload("uid://dh5vvwgotyw8y")
const CLOSED_DOOR = preload("res://assets/tiles/closed_door.png")

@export_file("*.tscn") var next_level_path := ""

var _door_opened := false
var _transition_started := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	GameManager.level_started.connect(_on_level_started)
	GameManager.key_collected.connect(_on_key_collected)
	_close_door()


func _on_body_entered(_body: Node2D) -> void:
	_try_enter()


func _on_key_collected(_remaining_keys: int) -> void:
	_update_door()


func _on_level_started(required_keys: int) -> void:
	if required_keys == 0:
		_open_door()
	else:
		_close_door()


func _update_door() -> void:
	if GameManager.all_keys_collected():
		_open_door()
	else:
		_close_door()


func _try_enter() -> void:
	if not GameManager.all_keys_collected():
		return

	_open_door()
	if _transition_started or next_level_path.is_empty():
		return

	_transition_started = true
	call_deferred("_change_level")


func _open_door() -> void:
	if _door_opened:
		return

	_door_opened = true
	sprite_2d.texture = OPENED_DOOR


func _close_door() -> void:
	if not _door_opened:
		sprite_2d.texture = CLOSED_DOOR
		return

	_door_opened = false
	sprite_2d.texture = CLOSED_DOOR


func _change_level() -> void:
	var level := get_parent()
	if level.has_method("transition_to_scene"):
		level.call(&"transition_to_scene", next_level_path)
	else:
		get_tree().change_scene_to_file(next_level_path)
