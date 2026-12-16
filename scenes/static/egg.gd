extends Node3D

@export var item: InvItem

func _on_area_3d_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player") :
		return
	get_tree().get_first_node_in_group("inventory").pickup(item, 1)
	self.queue_free()
