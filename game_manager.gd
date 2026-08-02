extends Node

signal key_collected

var total_keys: int = 0
var level_required_keys: int = 0


func _ready() -> void:
	key_collected.connect(func(): total_keys += 1)
