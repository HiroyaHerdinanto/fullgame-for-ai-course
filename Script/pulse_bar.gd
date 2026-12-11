extends TextureProgressBar

func _ready() -> void:
	# Mengatur rentang nilai secara eksplisit dari skrip
	min_value = 0
	max_value = 100

func update_pulse_bar(current_time: float, max_time: float):
	# Menghitung progres (0.0 ke 1.0), lalu dikali 100
	var progress = clamp(current_time / max_time, 0.0, 1.0)
	value = progress * 100
	
	# Efek redup/terang (Opsional, jika masih diinginkan)
	if value < 100:
		modulate = Color(1, 1, 1, 0.5) # Redup saat mengisi
	else:
		modulate = Color(1, 1, 1, 1)   # Terang saat siap
