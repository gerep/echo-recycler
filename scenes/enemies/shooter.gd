extends StaticBody2D

const BULLET: PackedScene = preload("uid://jw1qd1fmkdx2")

@export var shoot_interval := 2.0
@export var bullet_speed := 80.0
@export var muzzle_distance := 8.0

@export_enum("left", "right", "up", "down")
var shooting_direction := "right"

var _shoot_timer := 0.0


func _ready() -> void:
	_shoot_timer = shoot_interval


func _process(delta: float) -> void:
	_shoot_timer -= delta
	if _shoot_timer > 0.0:
		return

	_shoot()
	_shoot_timer = shoot_interval


func _shoot() -> void:
	var direction := _get_shoot_direction()
	var bullet := BULLET.instantiate() as Area2D
	get_parent().add_child(bullet)
	bullet.global_position = global_position + direction * muzzle_distance
	bullet.speed = bullet_speed
	bullet.set_direction(direction)


func _get_shoot_direction() -> Vector2:
	match shooting_direction:
		"left":
			return Vector2.LEFT
		"up":
			return Vector2.UP
		"down":
			return Vector2.DOWN
		_:
			return Vector2.RIGHT
