extends Sprite2D


func _process(delta: float) -> void:
	self.visible = not State.current in get_parent().state_whitelist
