extends CharacterBody3D

## GERE LE MOUVEMENT 3D DU JOUEUR

const JUMP_SOUND = preload("res://assets/sound/jump.wav")
const BASE_ANIM_TIME = 0.2

var anim_time: float = 0.2
var anim_cooldown: float = 0
var input_buffer: String = "" # input buffering
var last_pos = Vector3(0, 0, 0)
@onready var player_effect_component = get_tree().get_first_node_in_group("player_effect_component")

signal moved(Vector2i, float)

func _physics_process(delta: float) -> void:
	# si on pas est en exploration, on s'interrompt
	if State.current != State.EXPLORING : return # voir res://scenes/state.gd pour la gestion de l'etat du jeu
	
	# on gere le fais qu'un joueur puisse appuyer sur plein de touches
	var inputs: Array[String] = []
	for name in ["ui_up", "ui_down", "ui_left", "ui_right", "side_left", "side_right"] : 
		if Input.is_action_just_pressed(name) :
			inputs.append(name)
	
	if anim_cooldown > 0 : # on est entre 2 mouvements
		anim_cooldown -= delta
		if len(inputs) > 0 : # si on a un input on met a jour le buffer
			input_buffer = inputs[0]
		return
	
	# a partir d'ici on a finit le mouvement
	var move = ""
	if len(inputs) > 0 : # si on a un input on le gere
		move = inputs[0]
	else :
		move = input_buffer # sinon on vide le buffer
		input_buffer = ""
	
	move_player(move)


func move_player(move: String) :
	# on le fait dans une fonction a part pour que d'autres trucs puisse bouger le joueur (genre le bouton fuite)
	
	if move == "" :
		return
	if State.moving_animation :
		anim_time = BASE_ANIM_TIME
	else :
		anim_time = 0.01
	
	anim_cooldown = anim_time*1.1 # on reset le cooldown avec un peu de marge
	
	if move in ["side_left", "side_right"] : # on tourne
		var tween = get_tree().create_tween()
		if move == "side_left" :
			tween.tween_property(self, "rotation", Vector3(0, round(rotation.y*2/PI + 1) * PI/2, 0), anim_time)
		else :
			tween.tween_property(self, "rotation", Vector3(0, round(rotation.y*2/PI - 1) * PI/2, 0), anim_time)
		tween.tween_callback(update_2d_pos.bind(Vector3(0, 0, 0)))
	
	if move in ["ui_up", "ui_down", "ui_left", "ui_right"] : # on translate
		var step = Vector3i(0, 0, 0)
		if move == "ui_up" :
			step = Vector3(0, 0, -1)
		if move == "ui_down" :
			step = Vector3(0, 0, 1)
		if move == "ui_left" :
			step = Vector3(-1, 0, 0)
		if move == "ui_right" :
			step = Vector3(1, 0, 0)
		
		var new_pos = Vector3(round(position.x), 0, round(position.z)) + transform.basis * step
		# on anime le mouvement 
		if valid_pos(new_pos) :
			SoundsManager.play_sound(JUMP_SOUND,"Sfx", true, 1.2)
			last_pos = self.position
			var tween = get_tree().create_tween()
			tween.tween_property(self, "position", new_pos, anim_time)
			
			update_2d_pos(new_pos - position) # met a jour la minimap (res://scenes/ui/minimap.gd)
			State.tire(0.75) # on epuise le joueur (descent la barre de bouffe), voir res://scenes/state.gd
			player_effect_component.start_turn_effects()
			player_effect_component.end_turn_effects()

func valid_pos(pos_3d: Vector3) -> bool :
	# renvoie "est ce que la case sous cette position 3d potentielle est une tuile qui n'est pas vide"
	return get_tree().get_first_node_in_group("map_layout").get_cell_atlas_coords(Vector2i(round(pos_3d.x), round(pos_3d.z))) != Vector2i(-1, -1)

func update_2d_pos(move: Vector3) :
	# on indique a tout le monde qu'on a bouge (sert pour al minmap : res://scenes/ui/minimap.gd)
	moved.emit(Vector2i(round(move.x), round(move.z)), self.rotation.y)
