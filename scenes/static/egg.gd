extends Node3D

const EGG_ITEM = preload("res://inventory/items/trex_egg.tres")

func _on_area_3d_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player") :
		return
	get_tree().get_first_node_in_group("inventory").pickup(EGG_ITEM, 1)
	self.queue_free()
