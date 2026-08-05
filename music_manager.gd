extends AudioStreamPlayer

const GAME_MUSIC := preload("res://assets/hitslab-game-gaming-music-295075.mp3")
const END_MUSIC := preload("res://assets/alanajordan-playful-whimsy-01-505868.mp3")

var _current_music: AudioStreamMP3


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	volume_db = -6.0
	play_game_music()


func play_game_music() -> void:
	_play_music(GAME_MUSIC)


func play_end_music() -> void:
	_play_music(END_MUSIC)


func _play_music(music: AudioStreamMP3) -> void:
	if _current_music == music and playing:
		return

	_current_music = music
	var looped_music := music.duplicate() as AudioStreamMP3
	looped_music.loop = true
	stream = looped_music
	play()
