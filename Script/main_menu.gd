extends Control

@onready var logo: TextureRect = $Logo
@onready var play_button: TextureButton = $PlayButton
@onready var settings_button: TextureButton = $SettingsButton
@onready var quit_button: TextureButton = $QuitButton
@onready var info_button: TextureButton = $InfoButtons/TandaTanyaButton
@onready var profile_button: TextureButton = $InfoButtons/ProfileButton

var logo_original_position: Vector2
var shiver_timer: float = 0.0

func _ready() -> void:
	logo_original_position = logo.position
	
	for btn in [play_button, settings_button, quit_button, info_button, profile_button]:
		btn.pivot_offset = btn.size / 2.0
		btn.mouse_entered.connect(func(): _on_mouse_entered(btn))
		btn.mouse_exited.connect(func(): _on_mouse_exited(btn))
		btn.button_down.connect(func(): _on_button_down(btn))
		btn.button_up.connect(func(): _on_button_up(btn))
	
	play_button.pressed.connect(func(): _on_play_pressed(); AudioManager.play_sfx())
	settings_button.pressed.connect(func(): _on_settings_pressed(); AudioManager.play_sfx())
	quit_button.pressed.connect(func(): _on_quit_pressed(); AudioManager.play_sfx())
	info_button.pressed.connect(func(): _on_info_pressed(); AudioManager.play_sfx())
	profile_button.pressed.connect(func(): _on_profile_pressed(); AudioManager.play_sfx())
	AudioManager.play_bgm() # Mulai BGM saat masuk Main Menu


func _on_info_pressed() -> void:
	var scene = preload("res://Scene/HowToPlay.tscn").instantiate()
	get_tree().root.add_child(scene)

func _on_profile_pressed() -> void:
	var scene = preload("res://Scene/Credits.tscn").instantiate()
	get_tree().root.add_child(scene)


func _process(delta: float) -> void:
	shiver_timer += delta * 10.0
	var shiver_offset = Vector2(
		sin(shiver_timer * 1.3) * 1.0,
		cos(shiver_timer * 1.8) * 1.0
	)
	logo.position = logo_original_position + shiver_offset

func _on_play_pressed() -> void:
	# Jika cutscene sudah pernah ditonton dalam sesi ini, 
	# langsung ke level_select. Jika belum, putar cutscene.
	AudioManager.stop_bgm() # Matikan BGM saat masuk game
	if GameManager.cutscene_watched:
		get_tree().change_scene_to_file("res://Scene/level_select.tscn")
	else:
		get_tree().change_scene_to_file("res://Scene/cutscene.tscn")


func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://Scene/settings.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_mouse_entered(btn: TextureButton) -> void:
	btn.scale = Vector2(1.05, 1.05)
	btn.modulate = Color(1.2, 1.2, 1.2)

func _on_mouse_exited(btn: TextureButton) -> void:
	btn.scale = Vector2(1.0, 1.0)
	btn.modulate = Color(1.0, 1.0, 1.0)

func _on_button_down(btn: TextureButton) -> void:
	btn.scale = Vector2(0.95, 0.95)

func _on_button_up(btn: TextureButton) -> void:
	btn.scale = Vector2(1.05, 1.05)
