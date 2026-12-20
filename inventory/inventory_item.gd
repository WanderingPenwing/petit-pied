extends Resource

## PARAMETRES ET FONCTIONS GENERIQUES D'UN ITEM
class_name InvItem

const EFFECT_NAMES: Array[String] = ["", "Feed", "Heal", "Poison", "Burning", "Strong", "Weak", "Quick", "Cleanse", "Tendered", "Seasoned", "Basic"]

@export var name: String
@export var texture: Texture2D
@export_multiline var description: String
@export var weapon: bool = false
@export_enum("None", "Feed", "Heal", "Poison", "Burning", "Strong", "Weak", "Quick", "Cleanse", "Tendered", "Seasoned", "Basic") var consumed_effect = 0
@export var strength: float = 0
@export var duration: float = 0
var quality: int = 0

func hint_text() -> String :
	# genere le bas de la fentre indice, appele par res://inventory/hover_hint.gd
	if consumed_effect == 0 :
		if weapon :
			return "weapon"
		else :
			return "ingredient"
	
	var text = EFFECT_NAMES[consumed_effect]
	if strength > 0 :
		if float(int(strength)) == strength :
			text += " " + str(int(strength))
		else :
			text += " " + str(strength)
	
	if EFFECT_NAMES[consumed_effect] in ["Burning", "Poison", "Weak", "Seasoned", "Tendered"] :
		text += " on mob"
	
	if duration == 0 :
		text += " (instant)"
	elif duration < 101 : 
		text += " (" + str(int(duration)) + " turns)"
	else :
		text += " (1 combat)"
	return text

func use(eater: Node, target: Node) :
	# consommation de l'item par (eater) pour combattre (target)
	# voir res://inventory/inventory_grid.gd et res://scenes/entities/mob_component.gd pour des exemples de trucs qui utilisent des items
	
	if EFFECT_NAMES[consumed_effect] == "Feed" :
		State.feed(strength) # on nourris le joueur, voir res://scenes/state.gd
		return true

	# je verifie qu'il y a une target pour les effets negatifs
	if target and EFFECT_NAMES[consumed_effect] in ["Poison", "Burning", "Weak", "Tendered", "Seasoned"] :
		# applique l'effet, voir res://scenes/entities/effect_component.gd pour l'implementation
		target.add_effect(EFFECT_NAMES[consumed_effect], strength, duration)
		return true
	
	if EFFECT_NAMES[consumed_effect] in ["Heal", "Strong", "Cleanse", "Quick", "Basic"] :
		# applique l'effet, voir res://scenes/entities/effect_component.gd pour l'implementation
		eater.add_effect(EFFECT_NAMES[consumed_effect], strength, duration)
		if eater.get_parent().log_name == "Player" : # si c'est le player qui mange
			State.feed(15) # on le nourris, voir res://scenes/state.gd
		return true
	
	# on a pas reussi a appliquer d'effets
	return false

func effect_name() :
	return EFFECT_NAMES[consumed_effect]
