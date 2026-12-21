extends Node3D

@export var label: Label

var text = ""

@onready var pano_ui = get_tree().get_first_node_in_group("pano_ui")
@onready var pano_label = get_tree().get_first_node_in_group("pano_label")

func _on_area_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player") : return
	pano_label.text = text
	self.hide()
	pano_ui.show()
	pano_label.show()

func _on_area_body_exited(body: Node3D) -> void:
	if not body.is_in_group("player") : return
	pano_ui.hide()
	pano_label.hide()
	self.show()
