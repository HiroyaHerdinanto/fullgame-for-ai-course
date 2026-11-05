extends Control

@onready var music_checkbox: TextureButton = $MusicCheckbox
@onready var sfx_checkbox: TextureButton = $SfxCheckbox
@onready var back_button: TextureButton = $BackButton

var music_enabled: bool = true
var sfx_enabled: bool = true

func _ready() -> void:
	music_checkbox.pressed.connect(_on_music_toggled)
	sfx_checkbox.pressed.connect(_on_sfx_toggled)
	back_button.pressed.connect(_on_back_pressed)
	
	back_button.pivot_offset = back_button.size / 2.0
	music_checkbox.pivot_offset = music_checkbox.size / 2.0
	sfx_checkbox.pivot_offset = sfx_checkbox.size / 2.0
	
	update_checkbox_visuals()
	
	for btn in [back_button, music_checkbox, sfx_checkbox]:
		btn.mouse_entered.connect(func(): 
			btn.scale = Vector2(1.05, 1.05)
			btn.modulate = Color(1.2, 1.2, 1.2) if btn != music_checkbox and btn != sfx_checkbox else update_modulate(btn, true)
		)
		btn.mouse_exited.connect(func(): 
			btn.scale = Vector2(1.0, 1.0)
			update_checkbox_visuals()
		)
		btn.button_down.connect(func(): btn.scale = Vector2(0.95, 0.95))
		btn.button_up.connect(func(): btn.scale = Vector2(1.05, 1.05))

func _on_music_toggled() -> void:
	music_enabled = !music_enabled
	update_checkbox_visuals()

func _on_sfx_toggled() -> void:
	sfx_enabled = !sfx_enabled
	update_checkbox_visuals()

func update_checkbox_visuals() -> void:
	# Aktif (terang/penuh), Nonaktif (redup/transparan)
	music_checkbox.modulate = Color(1, 1, 1, 1) if music_enabled else Color(0.4, 0.4, 0.4, 0.5)
	sfx_checkbox.modulate = Color(1, 1, 1, 1) if sfx_enabled else Color(0.4, 0.4, 0.4, 0.5)

func update_modulate(btn: TextureButton, hovered: bool) -> Color:
	var is_active = (btn == music_checkbox and music_enabled) or (btn == sfx_checkbox and sfx_enabled)
	if hovered:
		return Color(1.3, 1.3, 1.3, 1) if is_active else Color(0.7, 0.7, 0.7, 0.8)
	else:
		return Color(1, 1, 1, 1) if is_active else Color(0.4, 0.4, 0.4, 0.5)

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://main_menu.tscn")
