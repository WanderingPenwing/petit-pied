extends Node3D

const BERRY_ITEM = preload("res://inventory/items/veloci_berries.tres")

func _on_area_3d_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player") :
		return
	get_tree().get_first_node_in_group("inventory").pickup(BERRY_ITEM, 1)
	self.queue_free()
