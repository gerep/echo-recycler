extends Area2D

@onready var gpu_particles_2d: GPUParticles2D = $GPUParticles2D
@onready var sprite_2d: AnimatedSprite2D = $Sprite2D
@onready var pickup_sound: AudioStreamPlayer = $PickupSound


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(_body: Node2D) -> void:
	set_deferred(&"monitoring", false)
	GameManager.collect_key()
	sprite_2d.visible = false
	gpu_particles_2d.emitting = true
	pickup_sound.play()
	await gpu_particles_2d.finished
	if pickup_sound.playing:
		await pickup_sound.finished
	queue_free()
