extends Node

var max_unlocked_level: int = 0
var cutscene_watched: bool = false
var just_unlocked_level: int = 0
var return_scene_path: String = ""
var return_to_pause: bool = false

var saved_pulse_timer: float = 0.0
var saved_pulse_ready: bool = true

var music_enabled: bool = true
var sfx_enabled: bool = true

var level_stars: Dictionary = {} # Menyimpan jumlah bintang per level: { level_idx: count }
var current_level_stars: int = 0
