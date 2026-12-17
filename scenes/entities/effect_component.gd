extends Node

## LE CODE QUI GERE LES EFFETS POUR UNE ENTITEE ARBITRAIRE

@onready var log = get_tree().get_first_node_in_group("log")
@onready var mob_combat_texture = get_tree().get_first_node_in_group("mob_combat_texture")

var effects: Array[String] = []
var effect_timers: Array[float] = [] # compteur de temps, peut etre nombre de round, nombre de combats, etc... selon l'effet
var effect_strength: Array[float] = []

func add_effect(effect: String, strength: float, duration: float) :
	# ajoute un effet, utilise par res://inventory/inventory_item.gd
	log.add(get_parent().log_name + " got " + effect + " " + str(strength))
	
	if effect == "Cleansed" :
		for bad_effect in ["Poison", "Burning", "Weak", "Tendered", "Seasoned", "Basic"] :
			if not bad_effect in effects : continue # si on a pas l'effet on l'enleve pas
			var idx = effects.find(bad_effect)
			effects.pop_at(idx)
			effect_timers.pop_at(idx)
			effect_strength.pop_at(idx)
		return
	
	if effect == "Heal" :
		get_parent().heal(strength)
		# voir res://scenes/state.gd et res://scenes/entities/mob_component.gd pour les implementations de heal
		return
	
	if effect in effects :
		# on reset la force et la duree s'il existe deja
		var idx = effects.find(effect)
		effect_timers[idx] = duration
		effect_strength[idx] = strength
	else :
		# on ajoute l'effet
		effects.append(effect)
		effect_timers.append(duration)
		effect_strength.append(strength)

func update_effects() :
	var i = 0
	while i < len(effects) :
		if effect_timers[i] <= 0 :
			log.add("End of the " + effects[i] + " effect")
			effects.pop_at(i)
			effect_strength.pop_at(i)
			effect_timers.pop_at(i)
		else :
			i += 1

func start_turn_effect() :
	# fonction pour gerer les effets qui s'appliquent/decomptent en debut de tour
	if "Poison" in effects :
		var idx = effects.find("Poison")
		get_parent().hurt(effect_strength[idx]) # on applique les degats
		# voir res://scenes/state.gd et res://scenes/entities/mob_component.gd pour les implementations de hurt
		effect_timers[idx] -= 1 # on reduit le compteur
		# on affiche que le parent a recut des ticks de poison
		log.add(get_parent().log_name + " took " + str(effect_strength[idx]) + " poison damage") # voir res://scenes/ui/log.gd pour l'implementation du log texte
	
	update_effects() # enleve les effets termines


func end_turn_effect() :
	# fonction pour gerer les effets qui s'appliquent/decomptent en fin de tour
	if "Burning" in effects :
		var idx = effects.find("Burning")
		get_parent().hurt(effect_strength[idx]) # on applique les degats
		# voir res://scenes/state.gd et res://scenes/entities/mob_component.gd pour les implementations de hurt
		effect_timers[idx] -= 1 # on reduit le compteur
		# on affiche que le parent a recut des ticks de poison
		log.add(get_parent().log_name + " took " + str(effect_strength[idx]) + " burn damage") # voir res://scenes/ui/log.gd pour l'implementation du log texte
	
	update_effects() # enleve les effets termines


func damaged_effect() :
	# fonction pour gerer les effets qui s'appliquent/decomptent quand l'entitee prend un degat
	
	update_effects() # enleve les effets termines


func attack_effect() :
	# fonction pour gerer les effets qui s'appliquent/decomptent quand l'entitee attaque
	
	update_effects() # enleve les effets termines
