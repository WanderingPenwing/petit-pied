extends Node3D

@export var label: Label

var text = ""

@onready var pano_ui = get_tree().get_first_node_in_group("pano_ui")

func _on_area_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player") : return
	pano_ui.get_child(0).text = text
	self.hide()
	pano_ui.show()

func _on_area_body_exited(body: Node3D) -> void:
	if not body.is_in_group("player") : return
	pano_ui.hide()
	self.show()
