extends Node

# Global Node to handle the sounds

const player : Resource = preload('res://scenes/tools/default_sound_player.tscn')
const player_3d : Resource = preload('res://scenes/tools/3d_sound_player.tscn')

const Music : Resource = preload("res://assets/sound/music/songv1 (1).wav")

func _ready() -> void:
	play_sound(Music, "Music", false, 1.5, self, true, true)


func play_sound(audio : AudioStream, bus : String = "Master", randomize_sound: bool = false, volume : float = 1.0, parent : Node = self, fade_in : bool = false, loop : bool = false) -> void :
	if not(audio) or not(parent) :
		printerr("sound manager : Tried to play sound with audio : " + str(audio) + " ; and parent" + str(parent))
	
	var stream : Node
	if parent is Node3D :
		stream = player_3d.instantiate()
	else :
		stream = player.instantiate()
		
	stream.stream = audio
	stream.bus = bus
	if fade_in :  
		stream.volume_db = -80
		var tween_out : Tween = create_tween()
		tween_out.tween_property(stream, "volume_db", linear_to_db(volume), 0.2)
	else :
		stream.volume_db = linear_to_db(volume)
	stream.loop = loop
	if randomize_sound :
		stream.pitch_scale = randf_range(0.9, 1.1)
		stream.volume_db = linear_to_db(volume)*randf_range(0.9, 1.1)
	parent.add_child(stream)
	if parent is Node3D :
		stream.global_position = parent.global_position
	stream.play()



func clear_music() -> void :
	for child in get_children() :
		if child.bus == "Sfx" :
			continue
		var tween_out : Tween = create_tween()
		tween_out.tween_property(child, "volume_db", -80, 0.1)
		tween_out.connect("finished", child.queue_free)
