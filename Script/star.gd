extends Area2D

@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.get_script() and body.get_script().resource_path == "res://Script/player_controller.gd":
		# Tambahkan hitungan bintang di GameManager dan batasi maksimal 3
		GameManager.current_level_stars = min(GameManager.current_level_stars + 1, 3)
		
		# Putar SFX berurutan (Starsound1, Starsound2, Starsound3)
		match GameManager.current_level_stars:
			1: AudioManager.play_sfx("Star1")
			2: AudioManager.play_sfx("Star2")
			3: AudioManager.play_sfx("Star3")
		
		# Matikan collider agar tidak terpanggil ganda
		$CollisionShape2D.set_deferred("disabled", true)
		
		# Mainkan animasi pickup (baris kedua dari spritesheet Bintang_Pickup.png)
		anim_sprite.play("pickup")
		
		# Munculkan efek partikel ledakan kecil saat diambil
		var particles = CPUParticles2D.new()
		particles.emitting = false
		particles.amount = 15
		particles.lifetime = 0.4
		particles.one_shot = true
		particles.explosiveness = 1.0
		particles.texture = anim_sprite.sprite_frames.get_frame_texture("pickup", 0)
		particles.spread = 180.0
		particles.gravity = Vector2.ZERO
		particles.initial_velocity_min = 140.0
		particles.initial_velocity_max = 140.0
		particles.scale_amount_min = 0.15
		particles.scale_amount_max = 0.3
		particles.color = Color(1, 0.9, 0.2)
		particles.z_index = 10
		get_parent().add_child(particles)
		particles.global_position = global_position
		particles.emitting = true
		
		# Tunggu hingga animasi pickup selesai, lalu hapus node
		await anim_sprite.animation_finished
		queue_free()
