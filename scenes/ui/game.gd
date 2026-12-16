extends TextureRect

## GERE LA POSITION DE LA SOURIS

var mouse_pos: Vector2i = Vector2i(0, 0)

signal mouse_moved(Vector2i)

func _process(delta: float) -> void:
	var new_mouse_pos = to_local(get_global_mouse_position())
	
	if mouse_pos != new_mouse_pos : # si la souris a bouge
		mouse_pos = new_mouse_pos
		mouse_moved.emit(mouse_pos) # on envoit l'event

func to_local(vec:Vector2) -> Vector2i :
	# convertis la position de la souris (sur la texture grossis 3x) en coordonnees 320x200
	return Vector2i(round(vec.x/3), round(vec.y/3))
