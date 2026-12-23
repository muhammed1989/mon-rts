extends Node

var music := AudioStreamPlayer.new()
var effects := {}
var effects_enabled := true
var next_bell := 0
var closing := false
var speaker := AudioStreamPlayer.new()
var clips := {}
var samples := PackedByteArray()
var rotations := {}
var last_line := ""
var next_reply := 0

const REPLIES := {
	"koylu":{"select":[1,2],"move":[4,3],"wood":[5,6],"gold":[8,9],"stone":[10],"build":[11],"farm":[14],"food":[3],"done":[19],"deliver":[18]},
	"koylu_kadin":{"select":[1,2],"move":[4,3],"wood":[5,6],"gold":[8,7],"stone":[9,7],"build":[3],"house":[10],"farm":[12,13],"food":[14],"done":[19],"deliver":[18]},
	"guard":{"select":[1,2],"move":[4,8,3,14],"attack":[9,10,7],"victory":[18]},
	"bow":{"select":[1,2],"move":[11,3],"attack":[6,7,8],"victory":[19]},
	"rider":{"select":[1,2],"move":[4,5,12,6],"attack":[13,14,15],"victory":[20]},
	"engine":{"select":[1,2],"move":[2],"attack":[15,16,19],"victory":[20]}
}
const PREFIX := {"guard":"piyade","bow":"okcu","rider":"sipahi","engine":"reis"}


func configure(nation: Dictionary) -> void:
	if nation.get("voices","") != "sancak":
		return
	var bank: AudioStreamWAV = load("res://assets/audio/sancak.wav")
	samples = bank.data
	clips = JSON.parse_string(FileAccess.get_file_as_string("res://data/sancak.json"))


func reply(world, ids: Array, action: String) -> void:
	if closing or clips.is_empty() or not effects_enabled or ids.is_empty():
		return
	var now := Time.get_ticks_msec()
	if action == "done" and speaker.playing:
		return
	if now < next_reply and action == "select":
		return
	var id: int = ids[0]
	var model: String = world.units[id].model
	if model == "worker":
		model = "koylu" if id%2 == 0 else "koylu_kadin"
	if action == "house" and model == "koylu":
		action = "build"
	if not REPLIES.has(model) or not REPLIES[model].has(action):
		return
	var variants: Array = REPLIES[model][action]
	var group := model+action
	var index: int = rotations.get(group,0)
	rotations[group] = (index+1)%variants.size()
	last_line = "%s_%02d" % [PREFIX.get(model,model),variants[index]]
	var clip: Dictionary = clips[last_line]
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 48000
	stream.data = samples.slice(int(clip.start),int(clip.start+clip.length))
	speaker.stream = stream
	next_reply = now+400
	if DisplayServer.get_name() != "headless":
		speaker.play()


func _ready() -> void:
	add_child(speaker)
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
	speaker.stop()
	for player in effects.values():
		player.stop()


func finish() -> void:
	if closing:
		return
	closing = true
	speaker.stop()
	music.stop()
	for player in effects.values():
		player.stop()
	# Laisser le mélangeur libérer ses lecteurs avant la fermeture de Godot.
	await get_tree().create_timer(0.15).timeout
	get_tree().quit()
