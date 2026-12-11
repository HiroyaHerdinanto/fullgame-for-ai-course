extends Node

var pause_menu_scene = preload("res://Scene/PauseMenu.tscn")
var pause_menu_instance = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()

func toggle_pause() -> void:
	if get_tree().paused:
		get_tree().paused = false
		if pause_menu_instance:
			pause_menu_instance.hide()
	else:
		if not pause_menu_instance:
			pause_menu_instance = pause_menu_scene.instantiate()
			get_tree().root.add_child(pause_menu_instance)
		get_tree().paused = true
		pause_menu_instance.show()

func cleanup_pause_menu() -> void:
	if pause_menu_instance:
		pause_menu_instance.queue_free()
		pause_menu_instance = null
