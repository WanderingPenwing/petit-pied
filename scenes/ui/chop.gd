extends TextureRect

## LE CODE QUI GERE LA DECOUPE DANS LA CUISINE

const CHOPPING_BAR = preload("res://scenes/ui/chopping_bar.tscn")
const CHOPPING_SOUND = preload("res://assets/sound/cut.wav")
const BOARD_SOUND = preload("res://assets/sound/chopping_board.wav")

const CUTTING_DURATION = 3
const STARTING_X = 30

const DISTANCE_CUT = 12
const DISTANCE_SPACE = 24

var ref_sequence: Array[float] = []
var input_sequence: Array[float] = []
var started = false
var visible_since: float = 0

signal finished(float)

func set_sequence(sequence: String, item: Texture) :
	# commence ici, on fait le setup d'une recette
	# appel par res://inventory/recipe_display.gd
	
	self.show()
	$item.texture = item
	
	# on regarde la chaine de caracteres "| || ||" et on enregistre la position de chaque coupe dans la liste ref_sequence
	ref_sequence = [0]
	for char in sequence :
		if char == " " :
			ref_sequence[-1] += DISTANCE_SPACE
		else :
			var bar = CHOPPING_BAR.instantiate()
			# on affiche aussi une barre sur la position de la decoupe
			bar.position = Vector2(STARTING_X + ref_sequence[-1], 20)
			self.add_child(bar)
			ref_sequence.append(ref_sequence[-1] + DISTANCE_CUT)
			
	$Choppa.position = Vector2(90, 75)
	input_sequence = [] # reset de l'input joueur
	started = false
	visible_since = 0

func end_chop() :
	# a la fin de l'animation de chop, on nettoie tout
	self.hide()
	
	# on calcule la distance entre l'input et la refrence
	var distance_sum = 0
	var n_skipped = 0
	var i_input = 0
	for i in range(len(ref_sequence)) :
		# on trouve l'input le plus proche de la coupe de reference
		var min_distance: float = 1000
		var min_index: int = 0
		for j in range(i_input, len(input_sequence)) :
			var distance = abs(ref_sequence[i] - input_sequence[j])
			if distance < min_distance :
				min_distance = distance
				min_index = j
		# si l'input le plus proche est trop loin :
		if min_distance > DISTANCE_CUT/2 : 
			n_skipped += 1
			continue
		
		i_input = min_index + 1
		distance_sum += min_distance
	
	var score = 0
	var mistakes = n_skipped + max(0, len(input_sequence) - len(ref_sequence))
	if mistakes > 0.35*len(ref_sequence) : # trop de fautes
		score = -1
	else :
		var distance_moyenne = distance_sum/(len(ref_sequence) - n_skipped)
		score = (DISTANCE_CUT - max(0, distance_moyenne - 4))/ DISTANCE_CUT
		score *= 1.0 / (1 + mistakes)
	
	finished.emit(score)
	# on vire les barres de decoupe
	for bar in get_tree().get_nodes_in_group("chopping_bar") :
		bar.queue_free()
	
 
func _process(delta: float) -> void:
	# voir res://scenes/state.gd pour la gestion de l'etat du jeu
	if (not self.visible) or State.current != State.COOKING :
		return
	visible_since += delta
	if visible_since > 0.2 and not started and Input.is_action_just_pressed("click") :
		SoundsManager.play_sound(BOARD_SOUND, "Sfx", 1.5)
		# animation du couteau qui se deplace 
		var tween = get_tree().create_tween()
		#tween.tween_interval(0.5)
		tween.tween_property($Choppa, "position:x", 270, CUTTING_DURATION)
		tween.tween_callback(end_chop)
		started = true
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
