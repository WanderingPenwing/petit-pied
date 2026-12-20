extends TextureRect

const SIZZLE_SOUND = preload("res://assets/sound/sizzle.wav")
const PAN_SOUND = preload("res://assets/sound/sizzle_fail.wav")
const SIZZLING_ARROW = preload("res://scenes/ui/sizzling_arrow.tscn")
const ARROW_TIME = 0.3

var ref_sequence: Array[String] = []
var len_sequence: int = 0
var mistakes: int = 0
var timer: float = 0
var prev_score: float = 0
@onready var poella_origin = $Poella.position

@export var hint_color: Color
@export var done_color: Color
@export var wrong_color: Color

signal finished(float)

func set_sequence(sequence: String, item: Texture, chop_score:float) :
	# appel par res://inventory/recipe_display.gd
	prev_score = chop_score
	len_sequence = len(sequence)
	timer = 0
	mistakes = 0
	$Poella/item.texture = item
	self.show()
	for i in range(len(sequence)) :
		if not sequence[i] in ["v", ">", "<", "^"] : continue 
		var sizzling_arrow = SIZZLING_ARROW.instantiate()
		sizzling_arrow.position = Vector2(10+ i*20, 10)
		sizzling_arrow.modulate = hint_color
		$arrows.add_child(sizzling_arrow)
		if sequence[i] == "v" :
			sizzling_arrow.rotation = PI/2
			ref_sequence.append("ui_down")
		elif sequence[i] == "<" :
			sizzling_arrow.rotation = PI
			ref_sequence.append("ui_left")
		elif sequence[i] == "^" :
			sizzling_arrow.rotation = -PI/2
			ref_sequence.append("ui_up")
		else :
			ref_sequence.append("ui_right")

func _process(delta: float) -> void:
	# voir res://scenes/state.gd pour la gestion de l'etat du jeu
	if State.current != State.COOKING or not visible :
		return
	timer += delta
	if len(ref_sequence) == 0 :
		return
	
	for input in ["ui_left", "ui_right", "ui_up", "ui_down"] :
		if Input.is_action_just_pressed(input) :
			SoundsManager.play_sound(SIZZLE_SOUND, "Sfx", true)
			if ref_sequence[0] == input:
				good_arrow()
			else :
				SoundsManager.play_sound(PAN_SOUND, "Sfx", false)
				bad_arrow()
			
			$Poella.position = poella_origin + 30*Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
			var tween = get_tree().create_tween()
			tween.tween_property($Poella, "position", poella_origin, 0.2)
	
func good_arrow() :
	$arrows.get_child(len_sequence - len(ref_sequence)).modulate = done_color
	ref_sequence.pop_front()
	if len(ref_sequence) == 0 :
		var tween = get_tree().create_tween()
		tween.tween_interval(0.2)
		tween.tween_callback(end_sizzle)

func bad_arrow() :
	$arrows.get_child(len_sequence - len(ref_sequence)).modulate = wrong_color
	mistakes += 1

func end_sizzle() :
	self.hide()
	var score = (float(len_sequence - mistakes) / len_sequence - 0.4) / 0.6
	score *= min(ARROW_TIME * len_sequence / timer, 1)
	score *= prev_score 
	
	finished.emit(score)
	for arrow in $arrows.get_children() :
		arrow.queue_free()
