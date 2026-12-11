extends Control

@onready var music_checkbox: TextureButton = $MusicCheckbox
@onready var sfx_checkbox: TextureButton = $SfxCheckbox
@onready var back_button: TextureButton = $BackButton

var music_enabled: bool = true
var sfx_enabled: bool = true

func _ready() -> void:
	# Sinkronkan state dengan GameManager agar setting dari main menu dan
	# pause menu selalu menunjukkan status yang sama.
	music_enabled = GameManager.music_enabled
	sfx_enabled = GameManager.sfx_enabled
	
	music_checkbox.pressed.connect(func(): _on_music_toggled(); AudioManager.play_sfx())
	sfx_checkbox.pressed.connect(func(): _on_sfx_toggled(); AudioManager.play_sfx())
	back_button.pressed.connect(func(): _on_back_pressed(); AudioManager.play_sfx())
	
	back_button.pivot_offset = back_button.size / 2.0
	music_checkbox.pivot_offset = music_checkbox.size / 2.0
	sfx_checkbox.pivot_offset = sfx_checkbox.size / 2.0
	
	update_checkbox_visuals()
	back_button.modulate = Color(1.0, 1.0, 1.0, 1.0)
	
	for btn in [back_button, music_checkbox, sfx_checkbox]:
		btn.mouse_entered.connect(func(): 
			btn.scale = Vector2(1.05, 1.05)
			if btn == back_button:
				btn.modulate = Color(1.3, 1.3, 1.3, 1.0) # Terang saat dihover
			else:
				btn.modulate = update_modulate(btn, true)
		)
		btn.mouse_exited.connect(func(): 
			btn.scale = Vector2(1.0, 1.0)
			if btn == back_button:
				btn.modulate = Color(1.0, 1.0, 1.0, 1.0) # Normal saat keluar kursor
			else:
				update_checkbox_visuals()
		)
		btn.button_down.connect(func(): btn.scale = Vector2(0.95, 0.95))
		btn.button_up.connect(func(): btn.scale = Vector2(1.05, 1.05))

func _on_music_toggled() -> void:
	music_enabled = !music_enabled
	GameManager.music_enabled = music_enabled # Simpan status
	AudioManager.update_audio_state() # Update BGM
	update_checkbox_visuals()

func _on_sfx_toggled() -> void:
	sfx_enabled = !sfx_enabled
	GameManager.sfx_enabled = sfx_enabled # Simpan status
	update_checkbox_visuals()

func update_checkbox_visuals() -> void:
	music_checkbox.modulate = Color(1, 1, 1, 1) if music_enabled else Color(0.4, 0.4, 0.4, 0.5)
	sfx_checkbox.modulate = Color(1, 1, 1, 1) if sfx_enabled else Color(0.4, 0.4, 0.4, 0.5)

func update_modulate(btn: TextureButton, hovered: bool) -> Color:
	var is_active = (btn == music_checkbox and music_enabled) or (btn == sfx_checkbox and sfx_enabled)
	if hovered:
		return Color(1.3, 1.3, 1.3, 1) if is_active else Color(0.7, 0.7, 0.7, 0.8)
	else:
		return Color(1, 1, 1, 1) if is_active else Color(0.4, 0.4, 0.4, 0.5)

func _on_back_pressed() -> void:
	# Jika ada jalur tersimpan, kembali ke sana. Jika tidak, kembali ke main menu.
	if GameManager.return_scene_path != "":
		get_tree().change_scene_to_file(GameManager.return_scene_path)
		GameManager.return_scene_path = "" # Reset jalur setelah digunakan
	else:
		get_tree().change_scene_to_file("res://Scene/main_menu.tscn")
