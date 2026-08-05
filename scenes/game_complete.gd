extends Control

const LEVEL_ONE_PATH := "res://scenes/levels/level_one.tscn"

var _restarting := false


func _ready() -> void:
	MusicManager.play_end_music()


func _unhandled_input(event: InputEvent) -> void:
	if _restarting or not event is InputEventKey:
		return
	if event.physical_keycode != KEY_SPACE or not event.pressed or event.echo:
		return

	_restarting = true
	get_viewport().set_input_as_handled()
	MusicManager.play_game_music()
	get_tree().change_scene_to_file(LEVEL_ONE_PATH)
