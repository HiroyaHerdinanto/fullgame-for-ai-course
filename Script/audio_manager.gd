extends Node

var sfx_player: AudioStreamPlayer = AudioStreamPlayer.new()
var bgm_player: AudioStreamPlayer = AudioStreamPlayer.new()
var sfx_stream_default: AudioStream
var sfx_stream_pulsing: AudioStream
var sfx_stream_death: AudioStream
var sfx_stream_star1: AudioStream
var sfx_stream_star2: AudioStream
var sfx_stream_star3: AudioStream
var sfx_stream_level_comp: AudioStream

var bgm_menu_stream: AudioStream
var bgm_level_stream: AudioStream
var current_bgm_type: String = ""

func _ready() -> void:
	add_child(sfx_player)
	add_child(bgm_player)
	sfx_player.bus = "SFX"
	bgm_player.bus = "BGM"
	
	# Preload SFX to avoid loading delay
	sfx_stream_default = preload("res://Asset/Audio/SFX/breakcrackice.wav")
	sfx_stream_pulsing = preload("res://Asset/Audio/SFX/Icepulsing.wav")
	sfx_stream_death = preload("res://Asset/Audio/SFX/Deathsound.wav")
	sfx_stream_star1 = preload("res://Asset/Audio/SFX/Starsound1.wav")
	sfx_stream_star2 = preload("res://Asset/Audio/SFX/Starsound2.wav")
	sfx_stream_star3 = preload("res://Asset/Audio/SFX/Starsound3.wav")
	sfx_stream_level_comp = preload("res://Asset/Audio/SFX/LevelCompSFX.wav")
	sfx_player.stream = sfx_stream_default
	
	bgm_menu_stream = preload("res://Asset/Audio/Music/Mittens_on_the_Mountain.mp3")
	bgm_menu_stream.loop = true
	bgm_level_stream = preload("res://Asset/Audio/Music/Glacial_Velocity.mp3")
	bgm_level_stream.loop = true
	bgm_player.stream = bgm_menu_stream

func play_sfx(sfx_name: String = "") -> void:
	if GameManager.sfx_enabled:
		if sfx_name == "Icepulsing":
			sfx_player.stream = sfx_stream_pulsing
		elif sfx_name == "Deathsound":
			sfx_player.stream = sfx_stream_death
		elif sfx_name == "Star1":
			sfx_player.stream = sfx_stream_star1
		elif sfx_name == "Star2":
			sfx_player.stream = sfx_stream_star2
		elif sfx_name == "Star3":
			sfx_player.stream = sfx_stream_star3
		elif sfx_name == "LevelComp":
			sfx_player.stream = sfx_stream_level_comp
		else:
			sfx_player.stream = sfx_stream_default
		sfx_player.play()

func play_bgm(type: String = "menu") -> void:
	current_bgm_type = type
	var target_stream = bgm_menu_stream if type == "menu" else bgm_level_stream
	if GameManager.music_enabled:
		if bgm_player.stream != target_stream or not bgm_player.playing:
			bgm_player.stream = target_stream
			bgm_player.play()

func play_menu_bgm() -> void:
	play_bgm("menu")

func play_level_bgm() -> void:
	play_bgm("level")

func stop_bgm() -> void:
	current_bgm_type = ""
	bgm_player.stop()

func update_audio_state() -> void:
	if not GameManager.music_enabled:
		bgm_player.stop()
	else:
		if current_bgm_type != "":
			play_bgm(current_bgm_type)
		else:
			play_bgm("menu")
