extends Resource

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

func get_description() -> String :
	if consumed_effect == 0 :
		return description
	return description + "\n\nEffect : " + EFFECT_NAMES[consumed_effect]

func use(eater: Node, target: Node) :
	State.feed(5)
	if EFFECT_NAMES[consumed_effect] == "Feed" :
		State.feed(strength)
	if EFFECT_NAMES[consumed_effect] in ["Poison", "Burning", "Weak", "Tendered", "Seasoned", "Basic"] :
		target.add_effect(EFFECT_NAMES[consumed_effect], strength, duration)
	if EFFECT_NAMES[consumed_effect] in ["Heal", "Strong", "Clense", "Quick"] :
		eater.add_effect(EFFECT_NAMES[consumed_effect], strength, duration)
