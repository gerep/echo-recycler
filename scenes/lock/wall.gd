extends StaticBody2D

@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	set_unlocked(false)


func set_unlocked(is_unlocked: bool) -> void:
	collision_shape_2d.set_deferred(&"disabled", is_unlocked)
	visible = not is_unlocked
