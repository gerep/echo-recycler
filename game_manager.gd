extends Node

signal level_started(required_keys: int)
signal key_collected(remaining_keys: int)

var remaining_keys := 0


func start_level(required_keys: int) -> void:
	remaining_keys = required_keys
	level_started.emit(required_keys)


func collect_key() -> void:
	if remaining_keys <= 0:
		return

	remaining_keys -= 1
	key_collected.emit(remaining_keys)


func all_keys_collected() -> bool:
	return remaining_keys == 0
