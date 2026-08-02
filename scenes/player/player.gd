extends CharacterBody2D

@onready var corpses_count: Label = %CorpsesCount

signal died(death_position: Vector2, death_velocity: Vector2)

@export var move_speed := 120.0
@export var acceleration := 1200.0
@export var deceleration := 1800.0
@export var jump_velocity := -300.0
@export var coyote_time := 0.1
@export var jump_buffer_time := 0.1
@export var max_fall_speed := 500.0
@export var corpse_push_speed := 80.0

var _coyote_timer := 0.0
var _jump_buffer_timer := 0.0
var _is_dead := false


func _physics_process(delta: float) -> void:
	if _is_dead:
		return

	# Keep a short jump grace period after leaving a platform.
	if is_on_floor():
		_coyote_timer = coyote_time
	else:
		_coyote_timer = maxf(_coyote_timer - delta, 0.0)

	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = jump_buffer_time
	else:
		_jump_buffer_timer = maxf(_jump_buffer_timer - delta, 0.0)

	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		velocity.y = jump_velocity
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0

	if not is_on_floor():
		velocity += get_gravity() * delta
		velocity.y = minf(velocity.y, max_fall_speed)

	var direction := Input.get_axis("left", "right")
	var target_speed := direction * move_speed
	var speed_change := acceleration if direction != 0.0 else deceleration
	velocity.x = move_toward(velocity.x, target_speed, speed_change * delta)

	move_and_slide()
	_push_corpses(direction)


func _push_corpses(direction: float) -> void:
	for index in get_slide_collision_count():
		var collision: KinematicCollision2D = get_slide_collision(index)
		var corpse: RigidBody2D = collision.get_collider() as RigidBody2D
		if corpse == null or not corpse.is_in_group("dead_body"):
			continue

		var collision_normal := collision.get_normal()
		if absf(collision_normal.x) < 0.5:
			continue

		corpse.sleeping = false
		corpse.linear_velocity.x = -signf(collision_normal.x) * corpse_push_speed

	if direction != 0.0:
		for node in get_tree().get_nodes_in_group("dead_body"):
			var nearby_corpse: RigidBody2D = node as RigidBody2D
			if nearby_corpse == null:
				continue

			var offset := nearby_corpse.global_position - global_position
			# Only push bodies whose centres are at roughly the same height.
			if absf(offset.x) > 10.0 or absf(offset.y) >= 4.0:
				continue
			if offset.x * direction < -1.0:
				continue

			nearby_corpse.sleeping = false
			nearby_corpse.linear_velocity.x = direction * corpse_push_speed


func launch_upward(speed: float) -> void:
	if _is_dead:
		return

	velocity.y = -absf(speed)
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0


func _unhandled_input(event: InputEvent) -> void:
	if _is_dead:
		return

	if event is InputEventKey and event.physical_keycode == KEY_R and event.pressed and not event.echo:
		die()


func die() -> void:
	if _is_dead:
		return

	_is_dead = true
	var death_position := global_position
	var death_velocity := velocity

	# The level owns corpse creation and respawning. This body becomes inert first.
	visible = false
	set_physics_process(false)
	set_process_input(false)
	collision_layer = 0
	collision_mask = 0
	died.emit(death_position, death_velocity)


func ui_set_available_corpses(i: int) -> void:
	corpses_count.text = "x" + str(i)
