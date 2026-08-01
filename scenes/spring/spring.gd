extends Area2D

@export var launch_speed := 480.0
@export var animation_duration := 0.2

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var _active := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	animated_sprite.stop()
	animated_sprite.frame = 0


func _on_body_entered(body: Node2D) -> void:
	if _active or not body.has_method("launch_upward"):
		return

	_active = true
	body.launch_upward(launch_speed)
	animated_sprite.play("default")

	await get_tree().create_timer(animation_duration).timeout
	if not is_inside_tree():
		return

	animated_sprite.stop()
	animated_sprite.frame = 0
	_active = false
