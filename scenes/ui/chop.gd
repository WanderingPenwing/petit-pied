extends TextureRect

## LE CODE QUI GERE LA DECOUPE DANS LA CUISINE

const CHOPPING_BAR = preload("res://scenes/ui/chopping_bar.tscn")
const CHOPPING_SOUND = preload("res://assets/sound/cut.wav")
const BOARD_SOUND = preload("res://assets/sound/chopping_board.wav")
const CUTTING_DURATION = 3
const STARTING_X = 30

var ref_sequence: Array[float] = []
var input_sequence: Array[float] = []

signal finished(float)

func set_sequence(sequence: String, item: Texture) :
	# commence ici, on fait le setup d'une recette
	# appel par res://inventory/recipe_display.gd
	
	self.show()
	SoundsManager.play_sound(BOARD_SOUND, "Sfx", 1.5)
	$item.texture = item
	
	# on regarde la chaine de caracteres "| || ||" et on enregistre la position de chaque coupe dans la liste ref_sequence
	ref_sequence = [0]
	for char in sequence :
		if char == " " :
			ref_sequence[-1] += 24
		else :
			var bar = CHOPPING_BAR.instantiate()
			# on affiche aussi une barre sur la position de la decoupe
			bar.position = Vector2(STARTING_X + ref_sequence[-1], 20)
			self.add_child(bar)
			ref_sequence.append(ref_sequence[-1]+12)
	
	input_sequence = [] # reset de l'input joueur
	
	# animation du couteau qui se deplace 
	var tween = get_tree().create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_interval(0.5)
	$Choppa.position = Vector2(90, 75)
	tween.tween_property($Choppa, "position:x", 270, CUTTING_DURATION)
	tween.tween_callback(end_chop)

func end_chop() :
	# a la fin de l'animation de chop, on nettoie tout
	self.hide()
	# on calcule le score
	var score = 0
	for i in range(min(len(ref_sequence), len(input_sequence))) :
		# pour chaque coupe on ajoute le score de la coupe (8 si c'est parfait, 0 si c'est foire)
		score += min(8, max(0, 11 - abs(ref_sequence[i] - input_sequence[i])))
	# on passe le score entre 0 et 1 (0 foire, 1 parfait)
	score =  1.25 * score / (8*len(ref_sequence)) - 0.25
	# on passe le score entre -0.25 et 1, en considerant que 20% du score c'est eliminatoire
	# (score negatif foire la recette)
	score = 1.25 * score - 0.25
	finished.emit(score)
	# on vire les barres de decoupe
	for bar in get_tree().get_nodes_in_group("chopping_bar") :
		bar.queue_free()
	
 
func _process(delta: float) -> void:
	# voir res://scenes/state.gd pour la gestion de l'etat du jeu
	if (not self.visible) or State.current != State.COOKING :
		return
	# si on est en train de decouper
	if $Choppa.position.x - 110 <= -10 : # on attend que le choppa ait un peu avance
		return
	
	if Input.is_action_just_pressed("click") :
		input_sequence.append($Choppa.position.x - 110) # on enregistre la position de la coupe
		SoundsManager.play_sound(CHOPPING_SOUND, "Sfx", true, 1.5)
		# on fait l'animation
		var tween = get_tree().create_tween()
		$Choppa.position.y = 90
		tween.tween_property($Choppa, "position:y", 75, 0.1)
		$Choppa/particles.emitting = true
