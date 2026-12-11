extends Node

var sfx_player: AudioStreamPlayer = AudioStreamPlayer.new()
var bgm_player: AudioStreamPlayer = AudioStreamPlayer.new()

func _ready() -> void:
	add_child(sfx_player)
	add_child(bgm_player)
	bgm_player.stream = preload("res://Asset/Audio/Music/Mittens_on_the_Mountain.mp3")

func play_sfx() -> void:
	if GameManager.sfx_enabled:
		sfx_player.stream = preload("res://Asset/Audio/SFX/icybreak.mp3")
		sfx_player.play()

func play_bgm() -> void:
	if GameManager.music_enabled and not bgm_player.playing:
		bgm_player.play()

func stop_bgm() -> void:
	bgm_player.stop()

func update_audio_state() -> void:
	if not GameManager.music_enabled:
		bgm_player.stop()
	else:
		play_bgm()
