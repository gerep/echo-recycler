extends Area2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("can_be_hurt") and not body.can_be_hurt():
		return
	if body.has_method("die"):
		body.die()
