extends Area2D

@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	anim_sprite.frame_changed.connect(_on_frame_changed)
	anim_sprite.play("default")

func _on_frame_changed() -> void:
	# Duri hanya aktif pada frame 3 dan 4
	var active_frames = [3, 4]
	collision_shape.disabled = not (anim_sprite.frame in active_frames)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		body.die()
