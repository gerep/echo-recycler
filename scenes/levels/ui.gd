extends CanvasLayer

@onready var keys_count: Label = %KeysCount
@onready var required_keys_count: Label = %RequiredKeysCount
@onready var body_count: Label = %BodyCount

var _required_keys := 0


func _ready() -> void:
	if not GameManager.key_collected.is_connected(_on_key_collected):
		GameManager.key_collected.connect(_on_key_collected)
	_update_count(GameManager.remaining_keys)


func set_required_keys(count: int) -> void:
	_required_keys = count
	_update_count(count)


func _on_key_collected(remaining_keys: int) -> void:
	_update_count(remaining_keys)


func set_max_bodies(max_bodies: int) -> void:
	body_count.text = str(max_bodies)


func _update_count(remaining_keys: int) -> void:
	var collected_keys := _required_keys - remaining_keys
	keys_count.text = str(collected_keys)
	required_keys_count.text = str(_required_keys)
