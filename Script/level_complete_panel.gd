extends CanvasLayer

@onready var sprite_node: Sprite2D = $Panel/Sprite2D
@onready var continue_btn: TextureButton = $Panel/HBoxContainer/ContinueButton
@onready var retry_btn: TextureButton = $Panel/HBoxContainer/RetryButton
@onready var exit_btn: TextureButton = $Panel/HBoxContainer/ExitButton

var stars: int = 0

func set_stars(value: int) -> void:
	stars = clampi(value, 0, 3)
	update_sprite()

func update_sprite() -> void:
	if not sprite_node:
		return
	
	var tex_path = "res://Asset/UI/LevelComp/level_complete_%d_stars.png" % stars
	if stars == 1:
		tex_path = "res://Asset/UI/LevelComp/level_complete_1_star.png"
	
	if ResourceLoader.exists(tex_path):
		sprite_node.texture = load(tex_path)

func show_panel() -> void:
	update_sprite()
	visible = true
	get_tree().paused = true
	AudioManager.play_sfx("LevelComp")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false # Panel dimulai dalam keadaan tersembunyi
	
	for btn in [continue_btn, retry_btn, exit_btn]:
		if btn:
			btn.pivot_offset = btn.size / 2.0
			btn.mouse_entered.connect(func():
				btn.scale = Vector2(1.1, 1.1)
				btn.modulate = Color(1.2, 1.2, 1.2)
			)
			btn.mouse_exited.connect(func():
				btn.scale = Vector2(1.0, 1.0)
				btn.modulate = Color(1.0, 1.0, 1.0)
			)
			btn.button_down.connect(func():
				btn.scale = Vector2(0.95, 0.95)
			)
			btn.button_up.connect(func():
				btn.scale = Vector2(1.1, 1.1)
			)
	
	if continue_btn: 
		continue_btn.pressed.connect(func(): _on_continue_pressed(); AudioManager.play_sfx())
	if retry_btn: 
		retry_btn.pressed.connect(func(): _on_retry_pressed(); AudioManager.play_sfx())
	if exit_btn: 
		exit_btn.pressed.connect(func(): _on_exit_pressed(); AudioManager.play_sfx())

func _on_continue_pressed() -> void:
	get_tree().paused = false
	GameManager.saved_pulse_timer = 0.0
	GameManager.saved_pulse_ready = true
	
	# Ambil nomor level saat ini dari scene yang sedang aktif
	var file_name = get_tree().current_scene.scene_file_path.get_file()
	var current_level = file_name.replace("level_", "").replace(".tscn", "").to_int()
	var next_level = current_level + 1
	
	var next_scene_path = "res://Scene/level_%d.tscn" % next_level
	if ResourceLoader.exists(next_scene_path):
		get_tree().change_scene_to_file(next_scene_path)
	elif current_level >= 10:
		# Setelah level 10 selesai, tampilkan cutscene ending.
		get_tree().change_scene_to_file("res://Scene/ending_cutscene.tscn")
	else:
		get_tree().change_scene_to_file("res://Scene/level_select.tscn")
	queue_free()

func _on_retry_pressed() -> void:
	get_tree().paused = false
	GameManager.saved_pulse_timer = 0.0
	GameManager.saved_pulse_ready = true
	get_tree().reload_current_scene()
	queue_free()

func _on_exit_pressed() -> void:
	get_tree().paused = false
	GameManager.saved_pulse_timer = 0.0
	GameManager.saved_pulse_ready = true
	get_tree().change_scene_to_file("res://Scene/level_select.tscn")
	queue_free()
