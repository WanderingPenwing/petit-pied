extends ColorRect

var mouse_pos: Vector2 = Vector2(0, 0)

@export var hovered_color: Color
var base_color: Color = self.color

func _ready() -> void:
	get_tree().get_first_node_in_group("canvas").mouse_moved.connect(mouse_moved)

func _process(delta: float) -> void:
	pass

func mouse_moved(pos: Vector2i) :
	pass
