extends Node3D

@onready var log = get_tree().get_first_node_in_group("log")
var text: String = ""

func _on_area_3d_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player") : return
	for line in text.split("\n") :
		log.add(line)
	self.queue_free()
