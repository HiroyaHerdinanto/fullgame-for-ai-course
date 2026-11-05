extends Control

@onready var logo: TextureRect = $Logo
@onready var play_button: TextureButton = $PlayButton
@onready var settings_button: TextureButton = $SettingsButton
@onready var quit_button: TextureButton = $QuitButton

var logo_original_position: Vector2
var shiver_timer: float = 0.0

func _ready() -> void:
	logo_original_position = logo.position
	
	play_button.pivot_offset = play_button.size / 2.0
	settings_button.pivot_offset = settings_button.size / 2.0
	quit_button.pivot_offset = quit_button.size / 2.0
	
	play_button.pressed.connect(_on_play_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	
	for btn in [play_button, settings_button, quit_button]:
		btn.mouse_entered.connect(func(): _on_mouse_entered(btn))
		btn.mouse_exited.connect(func(): _on_mouse_exited(btn))
		btn.button_down.connect(func(): _on_button_down(btn))
		btn.button_up.connect(func(): _on_button_up(btn))

func _process(delta: float) -> void:
	shiver_timer += delta * 10.0
	var shiver_offset = Vector2(
		sin(shiver_timer * 1.3) * 1.0,
		cos(shiver_timer * 1.8) * 1.0
	)
	logo.position = logo_original_position + shiver_offset

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://level_1.tscn")

func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://settings.tscn")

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
