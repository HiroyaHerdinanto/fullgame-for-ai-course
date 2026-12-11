extends Control

@onready var frames = [
	$VBoxContainer/TopRow/Frame1,
	$VBoxContainer/TopRow/Frame2,
	$VBoxContainer/TopRow/Frame3,
	$VBoxContainer/TopRow/Frame4,
	$VBoxContainer/BottomRow/Frame5,
	$VBoxContainer/BottomRow/Frame6,
	$VBoxContainer/BottomRow/Frame7,
	$VBoxContainer/BottomRow/Frame8
]
@onready var exit_button: TextureButton = $ExitButton

const REQUIRED_UNLOCKED_LEVEL: int = 11

var current_index: int = 0

func _ready() -> void:
	# Cutscene ending hanya boleh muncul setelah level 10 diselesaikan.
	if GameManager.max_unlocked_level < REQUIRED_UNLOCKED_LEVEL:
		get_tree().change_scene_to_file.call_deferred("res://level_select.tscn")
		return
	
	AudioManager.stop_bgm()
	exit_button.pressed.connect(func(): _on_exit_pressed(); AudioManager.play_sfx())
	
	exit_button.pivot_offset = exit_button.size / 2.0
	
	for btn in [exit_button]:
		btn.mouse_entered.connect(func(): _on_mouse_entered(btn))
		btn.mouse_exited.connect(func(): _on_mouse_exited(btn))
		btn.button_down.connect(func(): _on_button_down(btn))
		btn.button_up.connect(func(): _on_button_up(btn))
	
	exit_button.hide()
	for i in range(frames.size()):
		if i == 0:
			frames[i].show()
		else:
			frames[i].hide()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if current_index < frames.size() - 1:
			current_index += 1
			frames[current_index].show()
			
			if current_index == frames.size() - 1:
				exit_button.show()

func _on_exit_pressed() -> void:
	GameManager.cutscene_watched = true
	if GameManager.max_unlocked_level < 0:
		GameManager.max_unlocked_level = 0
	get_tree().change_scene_to_file("res://level_select.tscn")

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
