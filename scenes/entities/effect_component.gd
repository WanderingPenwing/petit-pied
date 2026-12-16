extends Node

@onready var log = get_tree().get_first_node_in_group("log")
@onready var mob_combat_texture = get_tree().get_first_node_in_group("mob_combat_texture")


var effects: Array[String] = []
var effect_timers: Array[int] = []
var effect_strength: Array[int] = []

func add_effect(effect: String, strength: float, duration: float) :
	if effect == "Cleansed" :
		for bad_effect in ["Poison", "Burning", "Weak", "Tendered", "Seasoned", "Basic"] :
			if not bad_effect in effects : continue
			var idx = effects.find(bad_effect)
			effects.pop_at(idx)
			effect_timers.pop_at(idx)
			effect_strength.pop_at(idx)
		return
	
	if effect == "Heal" :
		get_parent().heal(strength)
		#mob_combat_texture.modulate = Color.RED
	
	if effect in effects :
		var idx = effects.find(effect)
		effect_timers[idx] = duration
		effect_strength[idx] = strength
	else :
		effects.append(effect)
		effect_timers.append(duration)
		effect_strength.append(strength)

func start_turn_effect() :
	if "Poison" in effects :
		var idx = effects.find("Poison")
		get_parent().hurt(effect_strength[idx])
		effect_timers[idx] -= 1
		# log_name == "Player" ou "NomDuMob"
		log.add(get_parent().log_name + " took " + str(effect_strength) + " poison damage")
