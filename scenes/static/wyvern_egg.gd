extends Node3D

const WYVERN_EGG = preload("res://inventory/items/wyvern_egg.tres")
@onready var inventory = get_tree().get_first_node_in_group("inventory")

func _on_area_3d_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player") : return
	inventory.pickup(WYVERN_EGG, 1)
	self.queue_free()
