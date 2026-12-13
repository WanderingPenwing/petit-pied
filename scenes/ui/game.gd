extends TextureRect

var mouse_pos: Vector2i = Vector2i(0, 0)

signal mouse_moved(Vector2i)

func _process(delta: float) -> void:
	var new_mouse_pos = to_local(get_global_mouse_position())
	if mouse_pos != new_mouse_pos :
		mouse_pos = new_mouse_pos
		mouse_moved.emit(mouse_pos)

func to_local(vec:Vector2) -> Vector2i :
	return Vector2i(round(vec.x/3), round(vec.y/3))
