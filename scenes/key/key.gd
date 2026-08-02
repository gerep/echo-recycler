extends Area2D

@onready var gpu_particles_2d: GPUParticles2D = $GPUParticles2D
@onready var sprite_2d: AnimatedSprite2D = $Sprite2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(_body: Node2D) -> void:
	sprite_2d.visible = false
	gpu_particles_2d.emitting = true
	GameManager.key_collected.emit()
	await gpu_particles_2d.finished
	queue_free()
