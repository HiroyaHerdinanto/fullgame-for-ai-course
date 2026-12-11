extends Area2D

@export var amplitude: float = 100.0
@export var frequency: float = 2.0
@export var rotation_speed: float = 5.0
@export var phase_shift: float = 0.0
@export var horizontal: bool = false
@export var is_square: bool = false
@export var square_size: Vector2 = Vector2(100, 100)

var start_pos: Vector2
var square_time: float = 0.0

func _ready() -> void:
	start_pos = position
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		if "is_dead" in body and body.is_dead:
			return
		body.die()

func _process(delta: float) -> void:
	if is_square:
		square_time += delta * frequency
		var t = fmod(square_time, 4.0)
		if t < 1.0: # Ke kanan
			position.x = start_pos.x + t * square_size.x
			position.y = start_pos.y
		elif t < 2.0: # Ke bawah
			position.x = start_pos.x + square_size.x
			position.y = start_pos.y + (t - 1.0) * square_size.y
		elif t < 3.0: # Ke kiri
			position.x = start_pos.x + square_size.x - (t - 2.0) * square_size.x
			position.y = start_pos.y + square_size.y
		else: # Ke atas
			position.x = start_pos.x
			position.y = start_pos.y + square_size.y - (t - 3.0) * square_size.y
	else:
		var val = sin(Time.get_ticks_msec() / 1000.0 * frequency * TAU + phase_shift) * amplitude
		if horizontal:
			position.x = start_pos.x + val
		else:
			position.y = start_pos.y + val
			
	rotation += rotation_speed * delta
