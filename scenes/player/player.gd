extends CharacterBody2D

signal died(death_position: Vector2, death_velocity: Vector2)

const WORLD_COLLISION_MASK := 1
const GOD_MODE_COLLISION_MASK := 5
const DEFAULT_COLLISION_MASK := 13

@export var move_speed := 90.0
@export var acceleration := 900.0
@export var deceleration := 1400.0
@export var jump_velocity := -270.0
@export_range(0.0, 1.0) var jump_cut_multiplier := 0.45
@export var coyote_time := 0.1
@export var jump_buffer_time := 0.1
@export var max_fall_speed := 500.0
@export var corpse_push_speed := 80.0
@export var god_mode := false:
	set(value):
		god_mode = value
		if is_inside_tree():
			_update_collision_mask()

var _coyote_timer := 0.0
var _jump_buffer_timer := 0.0
var _is_dead := false

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var footstep_player: AudioStreamPlayer = $FootstepPlayer


func _ready() -> void:
	animated_sprite_2d.frame_changed.connect(_on_animation_frame_changed)
	_update_collision_mask()


func _update_collision_mask() -> void:
	collision_mask = GOD_MODE_COLLISION_MASK if god_mode else DEFAULT_COLLISION_MASK


func can_be_hurt() -> bool:
	return not god_mode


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

	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= jump_cut_multiplier

	if not is_on_floor():
		velocity += get_gravity() * delta
		velocity.y = minf(velocity.y, max_fall_speed)

	var direction := Input.get_axis("left", "right")
	var target_speed := direction * move_speed
	var speed_change := acceleration if direction != 0.0 else deceleration
	velocity.x = move_toward(velocity.x, target_speed, speed_change * delta)

	move_and_slide()
	_push_corpses(direction)
	_update_animation(direction)


func _update_animation(direction: float) -> void:
	if not is_on_floor():
		animated_sprite_2d.play("jump")
	elif absf(velocity.x) > 1.0:
		animated_sprite_2d.play("running")
	else:
		animated_sprite_2d.play("idle")

	if direction != 0.0:
		animated_sprite_2d.flip_h = direction < 0.0


func _on_animation_frame_changed() -> void:
	if _is_dead or animated_sprite_2d.animation != &"running":
		return
	if not is_on_floor() or absf(velocity.x) <= 1.0:
		return

	footstep_player.pitch_scale = randf_range(0.9, 1.1)
	footstep_player.play()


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
	animated_sprite_2d.play("jump")


func set_respawning(is_respawning: bool) -> void:
	set_physics_process(not is_respawning)
	set_process_input(not is_respawning)
	collision_layer = 0 if is_respawning else 2
	collision_mask = GOD_MODE_COLLISION_MASK if god_mode else DEFAULT_COLLISION_MASK


func _unhandled_input(event: InputEvent) -> void:
	if _is_dead:
		return

	if event is InputEventKey and event.physical_keycode == KEY_R and event.pressed and not event.echo:
		if god_mode:
			place_body()
		else:
			die()


func set_god_mode(enabled: bool) -> void:
	god_mode = enabled


func is_god_mode_enabled() -> bool:
	return god_mode


func place_body() -> void:
	if _is_dead:
		return

	_is_dead = true
	footstep_player.stop()
	var death_position := global_position
	var death_velocity := velocity

	# The level owns corpse creation and respawning. This body becomes inert first.
	visible = false
	set_physics_process(false)
	set_process_input(false)
	collision_layer = 0
	collision_mask = 0
	died.emit(death_position, death_velocity)


func die() -> void:
	if _is_dead or god_mode:
		return

	place_body()
