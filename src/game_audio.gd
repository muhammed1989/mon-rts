extends Node

var music := AudioStreamPlayer.new()
var effects := {}
var effects_enabled := true
var next_bell := 0
var closing := false


func _ready() -> void:
	var track: AudioStreamWAV = preload("res://assets/audio/village.wav")
	track.loop_mode = AudioStreamWAV.LOOP_FORWARD
	track.loop_end = roundi(track.get_length()*track.mix_rate)
	music.stream = track
	music.volume_db = -15
	add_child(music)
	if DisplayServer.get_name() != "headless":
		music.play()
	for key in ["marche","chantier","cloche"]:
		var player := AudioStreamPlayer.new()
		player.stream = load("res://assets/audio/"+key+".wav")
		player.volume_db = -7 if key == "chantier" else -3
		add_child(player)
		effects[key] = player


func cue(key: String) -> void:
	if closing or DisplayServer.get_name() == "headless" or not effects_enabled or effects[key].playing:
		return
	if key == "cloche":
		if Time.get_ticks_msec() < next_bell:
			return
		next_bell = Time.get_ticks_msec()+6000
	effects[key].play()


func toggle_effects() -> void:
	effects_enabled = not effects_enabled
	for player in effects.values():
		player.stop()


func finish() -> void:
	if closing:
		return
	closing = true
	music.stop()
	for player in effects.values():
		player.stop()
	# Laisser le mélangeur libérer ses lecteurs avant la fermeture de Godot.
	await get_tree().create_timer(0.15).timeout
	get_tree().quit()
