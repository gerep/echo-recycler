extends AudioStreamPlayer

const GAME_MUSIC := preload("res://assets/hitslab-game-gaming-music-295075.mp3")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var game_music := GAME_MUSIC.duplicate() as AudioStreamMP3
	game_music.loop = true
	stream = game_music
	play()
