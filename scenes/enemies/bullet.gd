extends Area2D

@export var speed := 80.0
@export var lifetime := 4.0

var direction := Vector2.RIGHT


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func set_direction(new_direction: Vector2) -> void:
	if new_direction != Vector2.ZERO:
		direction = new_direction.normalized()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("can_be_hurt") and not body.can_be_hurt():
		return

	if body.has_method("die"):
		body.die()

	queue_free()
