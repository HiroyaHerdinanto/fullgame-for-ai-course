extends Control

@onready var scroll_container: ScrollContainer = $ScrollContainer
@onready var hbox: HBoxContainer = $ScrollContainer/HBoxContainer

var level_buttons = {}

@onready var back_button: TextureButton = $BackButton

func _ready() -> void:
	AudioManager.play_menu_bgm()
	back_button.pressed.connect(func(): _on_back_pressed(); AudioManager.play_sfx())
	# Efek Hover/Press
	back_button.pivot_offset = back_button.size / 2.0
	back_button.mouse_entered.connect(func():
		back_button.scale = Vector2(1.1, 1.1)
		back_button.modulate = Color(1.2, 1.2, 1.2)
	)
	back_button.mouse_exited.connect(func():
		back_button.scale = Vector2(1.0, 1.0)
		back_button.modulate = Color(1.0, 1.0, 1.0)
	)
	
	# Inisialisasi tombol berdasarkan asset yang tersedia
	for i in range(13): # Cutscene + Level 0-10 + Ending Cutscene
		var btn = TextureButton.new()
		var tex_path = ""
		if i == 0: tex_path = "res://Asset/UI/Penuh/Lencana Cutscene Es Kristal.png"
		elif i == 12: tex_path = "res://Asset/UI/Penuh/Lencana Cutscene Es Kristal.png" # Ending
		else: tex_path = "res://Asset/UI/Penuh/Lencana_Level_%02d.png" % (i-1)
		
		btn.texture_normal = load(tex_path)
		btn.ignore_texture_size = true
		btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		btn.custom_minimum_size = Vector2(150, 150)
		btn.pivot_offset = Vector2(75, 75)
		
		# Logika unlock
		if i > GameManager.max_unlocked_level + 1:
			btn.modulate = Color(0.3, 0.3, 0.3, 0.5)
			btn.disabled = true
		
		btn.pressed.connect(func(): _on_node_clicked(i); AudioManager.play_sfx())
		
		# Efek Hover
		btn.mouse_entered.connect(func():
			if not btn.disabled:
				btn.scale = Vector2(1.1, 1.1)
				btn.modulate = Color(1.2, 1.2, 1.2)
		)
		btn.mouse_exited.connect(func():
			if not btn.disabled:
				btn.scale = Vector2(1.0, 1.0)
				btn.modulate = Color(1.0, 1.0, 1.0)
		)
		
		hbox.add_child(btn)
		level_buttons[i] = btn

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://Scene/main_menu.tscn")

func _on_node_clicked(level_idx: int) -> void:
	AudioManager.stop_bgm() # Pastikan BGM mati saat masuk ke level/cutscene dari level select
	match level_idx:
		0: get_tree().change_scene_to_file("res://Scene/cutscene.tscn")
		1: get_tree().change_scene_to_file("res://Scene/level_0.tscn")
		2: get_tree().change_scene_to_file("res://Scene/level_1.tscn")
		3: get_tree().change_scene_to_file("res://Scene/level_2.tscn")
		4: get_tree().change_scene_to_file("res://Scene/level_3.tscn")
		5: get_tree().change_scene_to_file("res://Scene/level_4.tscn")
		6: get_tree().change_scene_to_file("res://Scene/level_5.tscn")
		7: get_tree().change_scene_to_file("res://Scene/level_6.tscn")
		8: get_tree().change_scene_to_file("res://Scene/level_7.tscn")
		9: get_tree().change_scene_to_file("res://Scene/level_8.tscn")
		10: get_tree().change_scene_to_file("res://Scene/level_9.tscn")
		11: get_tree().change_scene_to_file("res://Scene/level_10.tscn")
		12: get_tree().change_scene_to_file("res://Scene/ending_cutscene.tscn")
