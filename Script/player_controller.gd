extends CharacterBody2D

@export var speed: float = 300.0
@export var rotation_speed: float = 12.0
@export var pulse_cooldown: float = 5.0
var is_dead: bool = false
var is_transitioning: bool = false
var pulse_timer: float = 0.0
var pulse_ready: bool = true

@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var camera: Camera2D = $Camera2D
@onready var light: PointLight2D = $PointLight2D
@onready var pulse_bar: TextureProgressBar = $UILayer/PulseBar

func _ready() -> void:
	add_to_group("player")
	anim_sprite.play("walk")
	anim_sprite.stop()
	anim_sprite.frame = 0
	if light: light.enabled = true
	
	# Reset atau inisialisasi bintang dan cooldown ice pulse saat mulai/retry level
	GameManager.current_level_stars = 0
	GameManager.saved_pulse_timer = 0.0
	GameManager.saved_pulse_ready = true
	
	# Putar BGM in-game (Glacial Velocity) saat memasuki level
	AudioManager.play_level_bgm()
	
	# Muat status dari GameManager
	pulse_timer = GameManager.saved_pulse_timer
	pulse_ready = GameManager.saved_pulse_ready
	
	if pulse_bar: 
		if pulse_ready:
			pulse_bar.update_pulse_bar(pulse_cooldown, pulse_cooldown)
		else:
			pulse_bar.update_pulse_bar(pulse_timer, pulse_cooldown)
			pulse_bar.modulate = Color(1, 1, 1, 0.5)

func _physics_process(delta: float) -> void:
	if is_dead or is_transitioning:
		return
	
	# Efek denyut cahaya
	if light:
		light.energy = 1.0 + sin(Time.get_ticks_msec() / 200.0) * 0.1
	
	# Logika Ice Pulse
	if not pulse_ready:
		pulse_timer += delta
		GameManager.saved_pulse_timer = pulse_timer # Simpan ke GameManager
		if pulse_bar: pulse_bar.update_pulse_bar(pulse_timer, pulse_cooldown)
		if pulse_timer >= pulse_cooldown:
			pulse_ready = true
			GameManager.saved_pulse_ready = true # Simpan ke GameManager
			pulse_timer = 0.0
			GameManager.saved_pulse_timer = 0.0
			if pulse_bar: pulse_bar.update_pulse_bar(pulse_cooldown, pulse_cooldown)
	
	if Input.is_action_just_pressed("ui_accept") and pulse_ready:
		trigger_ice_pulse()
		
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
	
	if input_vector.length() > 0:
		var target_angle = input_vector.angle()
		rotation = lerp_angle(rotation, target_angle, delta * rotation_speed)
		
		if anim_sprite.animation != "walk" or not anim_sprite.is_playing():
			anim_sprite.play("walk")
	else:
		anim_sprite.stop()
		anim_sprite.frame = 0
	
	velocity = input_vector * speed
	move_and_slide()
	
	for i in range(get_slide_collision_count()):
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if collider and ("Spike" in collider.name or collider.is_in_group("spikes")):
			die()
			return
	
	# Deteksi area finish untuk transisi dari Level 1 ke Level 2
	var finish_area = get_tree().current_scene.get_node_or_null("Finish")
	if finish_area and finish_area is Area2D and finish_area.has_overlapping_bodies():
		if is_transitioning:
			return
		is_transitioning = true
		
		# Ambil nomor level saat ini dari nama file
		var file_name = get_tree().current_scene.scene_file_path.get_file()
		var current_level = file_name.replace("level_", "").replace(".tscn", "").to_int()
		var next_level = current_level + 1
		
		# Update progress
		GameManager.max_unlocked_level = max(GameManager.max_unlocked_level, next_level)
		GameManager.just_unlocked_level = current_level
		
		# Cek apakah file level berikutnya ada
		var next_scene_path = "res://Scene/level_%d.tscn" % next_level
		
		# Tampilkan panel level complete berdasarkan bintang yang dikumpulkan player di level ini
		var earned_stars = GameManager.current_level_stars
		
		var panel_scene = preload("res://Scene/level_complete_panel.tscn")
		var panel = panel_scene.instantiate()
		get_tree().current_scene.add_child(panel)
		
		panel.set_stars(earned_stars) 
		panel.show_panel()
		
		# Hapus logika transisi otomatis
		# if ResourceLoader.exists(next_scene_path):
		# 	get_tree().change_scene_to_file(next_scene_path)
		# else:
		# 	get_tree().change_scene_to_file("res://level_select.tscn")

func trigger_ice_pulse() -> void:
	AudioManager.play_sfx("Icepulsing")
	pulse_ready = false
	GameManager.saved_pulse_ready = false
	pulse_timer = 0.0
	GameManager.saved_pulse_timer = 0.0
	if pulse_bar: 
		pulse_bar.value = 0
		pulse_bar.modulate = Color(1, 1, 1, 0.5) # Redup saat cooldown
	
	# 1. Flash Reveal dengan PointLight2D (Membesar progresif)
	if light:
		var tween = create_tween().set_parallel(true)
		# Skala membesar cepat (seperti flash)
		tween.tween_property(light, "texture_scale", 25.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(light, "energy", 1.5, 0.2) # Sedikit terang saat flash
		
		# Skala kembali ke normal perlahan
		tween.tween_property(light, "texture_scale", 4.75, 1.2).set_trans(Tween.TRANS_CUBIC).set_delay(0.2)
		tween.tween_property(light, "energy", 1.0, 0.6).set_delay(0.2)
	
	# 2. Ring Echo (Muncul bersamaan dengan flash)
	var ring = Sprite2D.new()
	ring.texture = preload("res://Other/Skill_El_Explosion_00009.png")
	ring.material = CanvasItemMaterial.new()
	ring.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	# Menggunakan nilai warna > 1.0 untuk efek glow/bloom yang intens
	ring.modulate = Color(2.0, 2.5, 4.0, 0.8) 
	ring.scale = Vector2(0.1, 0.1) # Mulai dari kecil
	ring.z_index = 100 # Pastikan berada di depan semua layer
	
	# FIX: Tambahkan ke current_scene agar tidak terikat dengan invisibilitas karakter
	get_tree().current_scene.add_child(ring)
	ring.global_position = global_position
	
	# Animasi: Membesarkan cincin dan memudarkannya
	var tween_ring = create_tween()
	# Melebar progresif
	tween_ring.tween_property(ring, "scale", Vector2(10.0, 10.0), 0.8).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	# Memudar
	tween_ring.parallel().tween_property(ring, "modulate:a", 0.0, 0.8)
	# Hapus node setelah animasi selesai
	tween_ring.tween_callback(ring.queue_free)


func die() -> void:
	if is_dead:
		return
	is_dead = true
	
	AudioManager.play_sfx("Deathsound")
	
	if has_node("CollisionShape2D"):
		$CollisionShape2D.set_deferred("disabled", true)
	
	set_physics_process(false)
	rotation = 0.0
	anim_sprite.play("death")
	
	var particles = CPUParticles2D.new()
	particles.emitting = false
	particles.amount = 25
	particles.lifetime = 0.8
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.texture = anim_sprite.sprite_frames.get_frame_texture(anim_sprite.animation, anim_sprite.frame)
	particles.spread = 180.0
	particles.gravity = Vector2.ZERO
	particles.initial_velocity_min = 180.0
	particles.initial_velocity_max = 180.0
	particles.scale_amount_min = 0.15
	particles.scale_amount_max = 0.35
	get_parent().add_child(particles)
	particles.global_position = global_position
	particles.emitting = true
	
	if camera:
		var shake_timer = 0.0
		var shake_duration = 0.4
		var shake_intensity = 10.0
		while shake_timer < shake_duration:
			shake_timer += get_process_delta_time()
			camera.offset = Vector2(
				randf_range(-shake_intensity, shake_intensity),
				randf_range(-shake_intensity, shake_intensity)
			)
			await get_tree().process_frame
		camera.offset = Vector2.ZERO

	await anim_sprite.animation_finished
	# Reset pulse agar penuh saat respawn
	GameManager.saved_pulse_timer = 0.0
	GameManager.saved_pulse_ready = true
	get_tree().reload_current_scene()

func fall() -> void:
	if is_dead:
		return
	is_dead = true
	
	AudioManager.play_sfx("Deathsound")
	
	$CollisionShape2D.set_deferred("disabled", true)
	set_physics_process(false)
	
	# Mainkan animasi fall
	anim_sprite.play("fall")
	
	# Tunggu hingga animasi fall selesai, lalu muat ulang level
	await anim_sprite.animation_finished
	# Reset pulse agar penuh saat respawn
	GameManager.saved_pulse_timer = 0.0
	GameManager.saved_pulse_ready = true
	get_tree().reload_current_scene()
