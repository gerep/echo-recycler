extends Node2D

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const DEAD_BODY_SCENE := preload("res://scenes/player/dead_body.tscn")
const HURT_SOUND := preload("res://assets/stepir44-hurt-sound-435314.mp3")

const FADE_OUT_DURATION := 0.12
const FADE_IN_DURATION := 0.2
const EXIT_PAUSE_DURATION := 0.3
const EXIT_FADE_DURATION := 0.35
const RESPAWN_OFFSETS := [
	Vector2.ZERO,
	Vector2(8.0, 0.0),
	Vector2(-8.0, 0.0),
	Vector2(0.0, -8.0),
	Vector2(0.0, -16.0),
	Vector2(8.0, -8.0),
	Vector2(-8.0, -8.0),
]

@export var required_keys := 1
@export var max_dead_bodies := 1

@onready var spawn_point: Marker2D = $SpawnPoint
@onready var level_ui: CanvasLayer = get_node_or_null("UI") as CanvasLayer

var player: CharacterBody2D
var dead_bodies: Array[RigidBody2D] = []
var _respawn_scheduled := false
var _scene_transition_started := false
var _fade_rect: ColorRect
var _bodies_placed := 0
var _debug_label: Label
var _debug_hud_visible := true
var _development_tools_enabled := OS.is_debug_build() and not OS.has_feature("release") and not OS.has_feature("web")


func _ready() -> void:
	set_process(_development_tools_enabled)
	_create_transition_overlay()
	_connect_player($Player)
	_create_debug_test_hud()

	GameManager.start_level(required_keys)
	if level_ui != null and level_ui.has_method("set_required_keys"):
		level_ui.set_required_keys(required_keys)
	if level_ui != null and level_ui.has_method("set_max_bodies"):
		level_ui.set_max_bodies(max_dead_bodies)


func _process(_delta: float) -> void:
	_update_debug_test_hud()


func _create_debug_test_hud() -> void:
	if not _development_tools_enabled:
		return

	var debug_layer := CanvasLayer.new()
	debug_layer.layer = 200
	add_child(debug_layer)

	_debug_label = Label.new()
	_debug_label.position = Vector2(8.0, 42.0)
	_debug_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	_debug_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.8))
	_debug_label.add_theme_constant_override("shadow_offset_x", 1)
	_debug_label.add_theme_constant_override("shadow_offset_y", 1)
	debug_layer.add_child(_debug_label)


func _update_debug_test_hud() -> void:
	if _debug_label == null:
		return

	var god_mode_text := "OFF"
	if is_instance_valid(player) and player.has_method(&"is_god_mode_enabled"):
		god_mode_text = "ON" if bool(player.call(&"is_god_mode_enabled")) else "OFF"

	_debug_label.text = "TEST  F1 god mode: %s  F2 reset  F3 HUD\nBodies active: %d/%d  placed this attempt: %d" % [
		god_mode_text,
		dead_bodies.size(),
		max_dead_bodies,
		_bodies_placed,
	]


func _unhandled_input(event: InputEvent) -> void:
	if not _development_tools_enabled or not event is InputEventKey:
		return
	if not event.pressed or event.echo:
		return

	if event.physical_keycode == KEY_F1:
		if is_instance_valid(player) and player.has_method(&"set_god_mode"):
			var enabled := not bool(player.call(&"is_god_mode_enabled"))
			player.call(&"set_god_mode", enabled)
		get_viewport().set_input_as_handled()
	elif event.physical_keycode == KEY_F2:
		get_tree().reload_current_scene()
		get_viewport().set_input_as_handled()
	elif event.physical_keycode == KEY_F3:
		_debug_hud_visible = not _debug_hud_visible
		_debug_label.visible = _debug_hud_visible
		get_viewport().set_input_as_handled()


func _create_transition_overlay() -> void:
	var fade_layer := CanvasLayer.new()
	fade_layer.layer = 100
	add_child(fade_layer)

	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.02, 0.02, 0.03, 0.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade_layer.add_child(_fade_rect)


func _connect_player(next_player: CharacterBody2D) -> void:
	player = next_player
	player.died.connect(_on_player_died)


func _on_player_died(death_position: Vector2, death_velocity: Vector2) -> void:
	_play_hurt_sound()
	_spawn_dead_body(death_position, death_velocity)

	if _respawn_scheduled:
		return

	_respawn_scheduled = true
	call_deferred(&"_respawn_player")


func _play_hurt_sound() -> void:
	var hurt_sound := AudioStreamPlayer.new()
	hurt_sound.stream = HURT_SOUND
	hurt_sound.finished.connect(hurt_sound.queue_free)
	add_child(hurt_sound)
	hurt_sound.play()


func _respawn_player() -> void:
	await _fade_to(1.0, FADE_OUT_DURATION)

	var god_mode_enabled := false
	if is_instance_valid(player) and player.has_method(&"is_god_mode_enabled"):
		god_mode_enabled = bool(player.call(&"is_god_mode_enabled"))

	if is_instance_valid(player):
		player.queue_free()

	var next_player := PLAYER_SCENE.instantiate() as CharacterBody2D
	next_player.call(&"set_god_mode", god_mode_enabled)
	next_player.call(&"set_respawning", true)
	next_player.global_position = _find_respawn_position(next_player)
	add_child(next_player)
	_connect_player(next_player)
	await get_tree().process_frame
	await _fade_to(0.0, FADE_IN_DURATION)
	next_player.call(&"set_respawning", false)
	_respawn_scheduled = false


func _fade_to(alpha: float, duration: float) -> void:
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(_fade_rect, "color:a", alpha, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	await tween.finished


func transition_to_scene(scene_path: String) -> void:
	if _scene_transition_started:
		return

	_scene_transition_started = true
	get_tree().paused = true
	await get_tree().create_timer(EXIT_PAUSE_DURATION, true).timeout
	await _fade_to(1.0, EXIT_FADE_DURATION)
	get_tree().paused = false
	var error := get_tree().change_scene_to_file(scene_path)
	if error != OK:
		_scene_transition_started = false
		push_error("Could not load scene: %s" % scene_path)


func _find_respawn_position(next_player: CharacterBody2D) -> Vector2:
	var collision_shape := next_player.get_node("CollisionShape2D") as CollisionShape2D
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = collision_shape.shape
	query.collision_mask = next_player.collision_mask
	query.collide_with_areas = true

	for offset in RESPAWN_OFFSETS:
		var candidate: Vector2 = spawn_point.global_position + offset
		query.transform = Transform2D(0.0, candidate + collision_shape.position)
		if get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty():
			return candidate

	return spawn_point.global_position


func _spawn_dead_body(death_position: Vector2, death_velocity: Vector2) -> void:
	_bodies_placed += 1
	if dead_bodies.size() >= max_dead_bodies:
		var oldest: RigidBody2D = dead_bodies.pop_front()
		if is_instance_valid(oldest):
			oldest.queue_free()

	var dead_body := DEAD_BODY_SCENE.instantiate() as RigidBody2D
	call_deferred(&"add_child", dead_body)
	dead_body.global_position = death_position
	dead_body.linear_velocity = death_velocity
	dead_bodies.append(dead_body)
