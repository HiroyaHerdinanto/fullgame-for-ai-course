extends Area2D

@export var amplitude: float = 100.0
@export var frequency: float = 2.0
@export var rotation_speed: float = 5.0
@export var phase_shift: float = 0.0
@export var horizontal: bool = false

var start_pos: float

func _ready() -> void:
	start_pos = position.x if horizontal else position.y
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		if "is_dead" in body and body.is_dead:
			return
		body.die()
	elif body.get_script() and body.get_script().resource_path == "res://Script/player_controller.gd":
		get_tree().reload_current_scene()

func _process(delta: float) -> void:
	var val = sin(Time.get_ticks_msec() / 1000.0 * frequency * TAU + phase_shift) * amplitude
	if horizontal:
		position.x = start_pos + val
	else:
		position.y = start_pos + val
	rotation += rotation_speed * delta
