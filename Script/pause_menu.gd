extends CanvasLayer

@onready var pause_panel: Control = $PausePanel
@onready var pause_button: TextureButton = $PauseButton

@onready var continue_btn: TextureButton = $PausePanel/VBoxContainer/ContinueButton
@onready var retry_btn: TextureButton = $PausePanel/VBoxContainer/RetryButton
@onready var settings_btn: TextureButton = $PausePanel/SettingsButton
@onready var exit_btn: TextureButton= $PausePanel/VBoxContainer/ExitButton

func _ready() -> void:
	pause_panel.hide()
	pause_button.pressed.connect(func(): _on_pause_pressed(); AudioManager.play_sfx())
	
	# Menghubungkan fungsi aksi tombol
	continue_btn.pressed.connect(func(): _on_continue_pressed(); AudioManager.play_sfx())
	retry_btn.pressed.connect(func(): _on_retry_pressed(); AudioManager.play_sfx())
	settings_btn.pressed.connect(func(): _on_settings_pressed(); AudioManager.play_sfx())
	exit_btn.pressed.connect(func(): _on_exit_pressed(); AudioManager.play_sfx())
	
	# Mengatur efek hover dan pivot untuk semua tombol menu
	for btn in [pause_button, continue_btn, retry_btn, settings_btn, exit_btn]:
		btn.pivot_offset = btn.size / 2.0
		btn.mouse_entered.connect(func(): _on_mouse_entered(btn))
		btn.mouse_exited.connect(func(): _on_mouse_exited(btn))
		btn.button_down.connect(func(): _on_button_down(btn))
		btn.button_up.connect(func(): _on_button_up(btn))

	# CEK FLAG: Jika kembali dari Settings, otomatis buka Pause Panel
	if GameManager.return_to_pause:
		GameManager.return_to_pause = false
		_on_pause_pressed()

# Fungsi untuk efek hover dan press yang konsisten
func _on_mouse_entered(btn: BaseButton) -> void:
	btn.scale = Vector2(1.1, 1.1)
	btn.modulate = Color(1.2, 1.2, 1.2)

func _on_mouse_exited(btn: BaseButton) -> void:
	btn.scale = Vector2(1.0, 1.0)
	btn.modulate = Color(1.0, 1.0, 1.0)

func _on_button_down(btn: BaseButton) -> void:
	btn.scale = Vector2(0.95, 0.95)

func _on_button_up(btn: BaseButton) -> void:
	btn.scale = Vector2(1.1, 1.1)


func _on_pause_pressed() -> void:
	get_tree().paused = true
	pause_panel.show()
	pause_button.hide()

func _on_continue_pressed() -> void:
	get_tree().paused = false
	pause_panel.hide()
	pause_button.show()

func _on_retry_pressed() -> void:
	get_tree().paused = false
	# Reset pulse agar penuh saat diulang
	GameManager.saved_pulse_timer = 0.0
	GameManager.saved_pulse_ready = true
	get_tree().reload_current_scene()

func _on_settings_pressed() -> void:
	# Simpan referensi ke scene ini agar bisa kembali ke sini
	GameManager.return_scene_path = get_tree().current_scene.scene_file_path
	GameManager.return_to_pause = true # Flag khusus
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scene/settings.tscn")

func _on_exit_pressed() -> void:
	get_tree().paused = false
	# Reset pulse agar penuh saat memulai level baru nanti
	GameManager.saved_pulse_timer = 0.0
	GameManager.saved_pulse_ready = true
	get_tree().change_scene_to_file("res://Scene/level_select.tscn")
