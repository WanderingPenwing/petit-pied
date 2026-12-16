extends CharacterBody3D

const SPEED = 3.0

var anim_time: float = 0.2
var anim_cooldown: float = 0
var input_buffer: String = ""

signal moved(Vector2i)

func _physics_process(delta: float) -> void:
	if State.current != State.EXPLORING : return
	
	var inputs: Array[String] = []
	for name in ["ui_up", "ui_down", "ui_left", "ui_right", "side_left", "side_right"] :
		if Input.is_action_just_pressed(name) :
			inputs.append(name)
	if anim_cooldown > 0 :
		anim_cooldown -= delta
		if len(inputs) > 0 :
			input_buffer = inputs[0]
		return
	var move = ""
	if len(inputs) > 0 :
		move = inputs[0]
	else :
		move = input_buffer
		input_buffer = ""
	
	if move == "" :
		return
	anim_cooldown = anim_time*1.1
	
	if move in ["ui_left", "ui_right"] :
		var tween = get_tree().create_tween()
		if move == "ui_left" :
			tween.tween_property(self, "rotation", rotation + Vector3(0, PI/2, 0), anim_time)
		else :
			tween.tween_property(self, "rotation", rotation + Vector3(0, -PI/2, 0), anim_time)
	if move in ["ui_up", "ui_down", "side_left", "side_right"] :
		var step = Vector3i(0, 0, 0)
		if move == "ui_up" :
			step = Vector3(0, 0, -1)
		if move == "ui_down" :
			step = Vector3(0, 0, 1)
		if move == "side_left" :
			step = Vector3(-1, 0, 0)
		if move == "side_right" :
			step = Vector3(1, 0, 0)
		
		var new_pos = position + transform.basis * step
		if valid_pos(new_pos) :
			var tween = get_tree().create_tween()
			tween.tween_property(self, "position", new_pos, anim_time)
			update_2d_pos(new_pos - position)
			State.tire_player(1)


func valid_pos(pos_3d: Vector3) -> bool :
	return get_tree().get_first_node_in_group("map_layout").get_cell_atlas_coords(Vector2i(round(pos_3d.x), round(pos_3d.z))) != Vector2i(-1, -1)

func update_2d_pos(move: Vector3) :
	moved.emit(Vector2i(round(move.x), round(move.z)))
	#get_tree().get_first_node_in_group("2d_player").position += Vector2(move.x, move.z) * 16
