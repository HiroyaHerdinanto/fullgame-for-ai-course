extends Area2D
class_name Teleporter

## Area yang memindahkan karakter ke area tujuan yang spesifik.
## Isi `target` (drag node tujuan) atau `target_path` (NodePath) di Inspector.

@export var target: Node2D
@export var target_path: NodePath
@export var player_group: StringName = &"player"
@export var arrival_offset: Vector2 = Vector2.ZERO
@export var cooldown: float = 0.6

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _get_target() -> Node2D:
	if is_instance_valid(target):
		return target
	if not target_path.is_empty():
		var node := get_node_or_null(target_path)
		if node is Node2D:
			return node
	return null

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group(player_group):
		return
	if Time.get_ticks_msec() < int(body.get_meta("teleport_lock_until", 0)):
		return
	
	var destination := _get_target()
	if destination == null:
		push_warning("Teleporter '%s' tidak memiliki target yang valid." % name)
		return
	
	body.set_meta("teleport_lock_until", Time.get_ticks_msec() + int(cooldown * 1000.0))
	if body is CharacterBody2D:
		body.velocity = Vector2.ZERO
	body.global_position = destination.global_position + arrival_offset
