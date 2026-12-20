extends ColorRect

## MON BOUTON CUSTOM

const CLICKD_SOUND = preload("res://assets/sound/select.wav")
const CLICKED_ANIM = 0.1

var mouse_pos: Vector2 = Vector2(0, 0)

@export var hovered_color: Color
@export var base_color: Color

var hovered = false
var enabled = true

@export_enum("exploring", "inventory", "recipe_menu", "cooking", "combat_player", "combat_mob", "combat_inventory", "settings") var state_whitelist: Array[int] = [0, 1, 2, 3, 4]
@export var intro_button: bool = false

signal clicked

func _ready() -> void:
	# on recupere les event de mouvement de souris
	get_tree().get_first_node_in_group("canvas").mouse_moved.connect(mouse_moved)
	self.color = base_color

func _process(delta: float) -> void :
	if (State.current != State.INTRO or not intro_button) and not State.current in state_whitelist : return # si le bouton n'est pas cense etre actif durant cet etat du jeu, on interrompt
	# voir res://scenes/state.gd pour la gestion de l'etat du jeu
	if Input.is_action_just_pressed("click") and hovered and enabled :
		# on transmet l'event
		clicked.emit()
		SoundsManager.play_sound(CLICKD_SOUND, "Sfx", false, 0.6)
		# on anime le bouton pour faire l'effet du click
		self.color = base_color
		var tween = get_tree().create_tween()
		tween.tween_interval(CLICKED_ANIM)
		tween.tween_callback(update_color) # reset la couleur

func update_color() :
	if hovered :
		self.color = hovered_color
	else :
		self.color = base_color

func enable() : # fonction existe pour marcher avec les tween
	enabled = true

func mouse_moved(pos: Vector2i) :
	# quand la souris bouge on regarde si on est dessous
	
	if (State.current != State.INTRO or not intro_button) and not State.current in state_whitelist : # voir res://scenes/state.gd pour la gestion de l'etat du jeu
		if hovered : # si le bouton est dans un etat de jeu ou il ne fonctionne pas et qu'il etait sous la souris, on desactive le hover
			hovered = false
			update_color()
		return
	var new_hovered = not (pos.x < self.global_position.x or pos.x > self.global_position.x + self.size.x or pos.y < self.global_position.y or pos.y > self.global_position.y + self.size.y)
	# si on change d'etat (la souris arrive ou repart)
	if new_hovered != hovered :
		hovered = new_hovered
		update_color()
