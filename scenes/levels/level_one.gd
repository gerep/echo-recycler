extends "res://scenes/levels/level_base.gd"

const HINT_DURATION := 5.0

@onready var body_hint: Label = $BodyHint
var _hint_hidden := false


func _ready() -> void:
	super._ready()
	player.died.connect(_on_first_body_created, CONNECT_ONE_SHOT)
	await get_tree().create_timer(HINT_DURATION).timeout
	_hide_body_hint()


func _on_first_body_created(_death_position: Vector2, _death_velocity: Vector2) -> void:
	_hide_body_hint()


func _hide_body_hint() -> void:
	if _hint_hidden or not is_instance_valid(body_hint):
		return

	_hint_hidden = true
	var tween := create_tween()
	tween.tween_property(body_hint, "modulate:a", 0.0, 0.35)
	tween.finished.connect(body_hint.hide)
