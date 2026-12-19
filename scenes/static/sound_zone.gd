extends Node3D

var sound: AudioStream

func _on_area_3d_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player") : return
	if sound :
		SoundsManager.play_sound(sound, "Sfx")
	self.queue_free()
