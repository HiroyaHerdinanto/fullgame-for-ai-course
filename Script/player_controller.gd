extends CharacterBody2D

@export var speed: float = 300.0
var is_dead: bool = false
var is_transitioning: bool = false

func _physics_process(_delta: float) -> void:
	if is_dead or is_transitioning:
		return
		
	var input_vector := Vector2.ZERO
	
	if Input.is_action_pressed("ui_right") or Input.is_key_pressed(KEY_D):
		input_vector.x += 1
	if Input.is_action_pressed("ui_left") or Input.is_key_pressed(KEY_A):
		input_vector.x -= 1
	if Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S):
		input_vector.y += 1
	if Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_W):
		input_vector.y -= 1
	
	input_vector = input_vector.normalized()
	print(input_vector)
	velocity = input_vector * speed
	move_and_slide()
	
	# Deteksi area finish untuk transisi dari Level 1 ke Level 2
	var finish_area = get_tree().current_scene.get_node_or_null("Finish")
	if finish_area and finish_area is Area2D and finish_area.has_overlapping_bodies():
		if is_transitioning:
			return
		is_transitioning = true
		
		var path = get_tree().current_scene.scene_file_path
		var sname = get_tree().current_scene.name
		print("transisi dari scene ", path)
		if path.ends_with("level_1.tscn") or sname == "Level1":
			get_tree().change_scene_to_file("res://level_2.tscn")
			is_transitioning = false
		elif path.ends_with("level_2.tscn") or sname == "Level2":
			get_tree().change_scene_to_file("res://level_3.tscn")

func die() -> void:
	if is_dead:
		return
	is_dead = true
	
	$Sprite2D.visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	set_physics_process(false)
	
	var particles = CPUParticles2D.new()
	particles.emitting = false
	particles.amount = 25
	particles.lifetime = 0.8
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.texture = $Sprite2D.texture
	particles.spread = 180.0
	particles.gravity = Vector2.ZERO
	particles.initial_velocity_min = 180.0
	particles.initial_velocity_max = 180.0
	particles.scale_amount_min = 0.15
	particles.scale_amount_max = 0.35
	get_parent().add_child(particles)
	particles.global_position = global_position
	particles.emitting = true
	
	await get_tree().create_timer(1.0).timeout
	get_tree().reload_current_scene()
