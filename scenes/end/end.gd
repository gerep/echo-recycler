extends Area2D

@onready var sprite_2d: Sprite2D = $Sprite2D

@export var required_keys: int = 1

const OPENED_DOOR = preload("uid://dh5vvwgotyw8y")


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(_body: Node2D) -> void:
	if GameManager.total_keys == required_keys:
		sprite_2d.texture = OPENED_DOOR
