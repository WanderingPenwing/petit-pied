extends TextureRect

const CUTTING_DURATION = 3

var ref_sequence: Array[float] = []
var input_sequence: Array[float] = []

signal finished(float)

func set_sequence(sequence: String) :
	self.show()
	$label.text = sequence
	ref_sequence = [0]
	for char in sequence :
		if char == " " :
			ref_sequence[-1] += 20
		else :
			ref_sequence.append(ref_sequence[-1]+9)
	input_sequence = []
	var tween = get_tree().create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_interval(0.5)
	# start 125, interval de base 9, 29 pour espace
	$Choppa.position = Vector2(100, 75)
	tween.tween_property($Choppa, "position:x", 270, CUTTING_DURATION)
	tween.tween_callback(end_chop)

func end_chop() :
	self.hide()
	var score = 0
	for i in range(min(len(ref_sequence), len(input_sequence))) :
		score += max(0, 8 - abs(ref_sequence[i] - input_sequence[i]))
	score =  1.25 * score / (8*len(ref_sequence)) - 0.25
	finished.emit(score)
	
 
func _process(delta: float) -> void:
	if (not self.visible) or State.current != State.COOKING :
		return
	if $Choppa.position.x - 125 <= -10 :
		return
	if Input.is_action_just_pressed("click") :
		var tween = get_tree().create_tween()
		$Choppa.position.y = 90
		tween.tween_property($Choppa, "position:y", 75, 0.1)
		input_sequence.append($Choppa.position.x - 125)
