extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.get_script() and body.get_script().resource_path == "res://Script/player_controller.gd":
		# Sembunyikan sprite dan matikan collider seketika saat diambil
		$Sprite2D.visible = false
		$CollisionShape2D.set_deferred("disabled", true)
		
		# Munculkan efek partikel ledakan kecil
		var particles = CPUParticles2D.new()
		particles.emitting = false
		particles.amount = 25
		particles.lifetime = 0.6
		particles.one_shot = true
		particles.explosiveness = 1.0
		particles.texture = $Sprite2D.texture
		particles.spread = 180.0
		particles.gravity = Vector2.ZERO
		particles.initial_velocity_min = 100.0
		particles.initial_velocity_max = 100.0
		particles.scale_amount_min = 0.05
		particles.scale_amount_max = 0.1
		particles.color = Color(1, 0.9, 0.2)
		particles.z_index = 10
		get_parent().add_child(particles)
		particles.global_position = global_position
		particles.emitting = true
		
		# Tunggu hingga partikel selesai lalu hapus node star
		await get_tree().create_timer(0.6).timeout
		queue_free()
