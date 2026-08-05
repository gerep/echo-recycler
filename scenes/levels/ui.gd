extends CanvasLayer

@onready var keys_count: Label = %KeysCount


func _ready() -> void:
	if not GameManager.key_collected.is_connected(_on_key_collected):
		GameManager.key_collected.connect(_on_key_collected)
	keys_count.text = str(GameManager.remaining_keys)


func set_required_keys(count: int) -> void:
	keys_count.text = str(count)


func _on_key_collected(remaining_keys: int) -> void:
	keys_count.text = str(remaining_keys)
