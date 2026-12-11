extends CanvasLayer

@onready var back_button: TextureButton = $TextureButton

func _ready() -> void:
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

func _on_back_pressed() -> void:
	queue_free()

func _on_mouse_entered() -> void:
	back_button.scale = Vector2(1.1, 1.1)
	back_button.modulate = Color(1.2, 1.2, 1.2)

func _on_mouse_exited() -> void:
	back_button.scale = Vector2(1.0, 1.0)
	back_button.modulate = Color(1.0, 1.0, 1.0)

func _on_button_down() -> void:
	back_button.scale = Vector2(0.95, 0.95)

func _on_button_up() -> void:
	back_button.scale = Vector2(1.1, 1.1)
