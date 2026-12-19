extends Node

## LE CODE QUI GERE LES EFFETS POUR UNE ENTITEE ARBITRAIRE

@onready var log = get_tree().get_first_node_in_group("log")
@onready var mob_combat_texture = get_tree().get_first_node_in_group("mob_combat_texture")
@onready var anim_player = get_tree().get_first_node_in_group("anim_player")
@onready var anim_mob = get_tree().get_first_node_in_group("anim_mob")

var effects: Array[String] = []
var effect_timers: Array[float] = [] # compteur de temps, peut etre nombre de round, nombre de combats, etc... selon l'effet
var effect_strength: Array[float] = []

func add_effect(effect: String, strength: float, duration: float) :
	# ajoute un effet, utilise par res://inventory/inventory_item.gd
	log.add(get_parent().log_name + " got " + effect + " " + str(strength))
	
	if effect == "Cleansed" :
		for bad_effect in ["Poison", "Burning", "Weak", "Tendered", "Seasoned"] :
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
	get_parent().effects_container.update_effects_list(effects, effect_timers)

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
	
	get_parent().effects_container.update_effects_list(effects, effect_timers)

func start_turn_effects() :
	# fonction pour gerer les effets qui s'appliquent/decomptent en debut de tour
	if "Poison" in effects :
		var idx = effects.find("Poison")
		get_parent().hurt(effect_strength[idx]) # on applique les degats
		# voir res://scenes/state.gd et res://scenes/entities/mob_component.gd pour les implementations de hurt
		effect_timers[idx] -= 1 # on reduit le compteur
		# on affiche que le parent a recut des ticks de poison
		log.add(get_parent().log_name + " took " + str(effect_strength[idx]) + " poison damage") # voir res://scenes/ui/log.gd pour l'implementation du log texte
		if get_parent().log_name == "Player":
			anim_player.play("anim_poison_damage_player")
		else:
			if anim_mob.is_playing() :
				if anim_mob.animation != "anim_poison_damage_mob" : 
					anim_mob.animation_finished.connect(delayed_poison)
			else :
				blink_color_mob(0.5, Color.MEDIUM_PURPLE, 0.4)
				anim_mob.play("anim_poison_damage_mob")
			
	update_effects() # enleve les effets termines

func delayed_poison() :
	anim_mob.play("anim_poison_damage_mob")
	blink_color_mob(0.5, Color.MEDIUM_PURPLE, 0.4)
	anim_mob.animation_finished.disconnect(delayed_poison)

func end_turn_effects() :
	# fonction pour gerer les effets qui s'appliquent/decomptent en fin de tour
	if "Burning" in effects :
		var idx = effects.find("Burning")
		get_parent().hurt(effect_strength[idx]) # on applique les degats
		# voir res://scenes/state.gd et res://scenes/entities/mob_component.gd pour les implementations de hurt
		effect_timers[idx] -= 1 # on reduit le compteur
		# on affiche que le parent a recut des ticks de poison
		log.add(get_parent().log_name + " took " + str(effect_strength[idx]) + " burn damage") # voir res://scenes/ui/log.gd pour l'implementation du log texte
		if get_parent().log_name == "Player":
			anim_player.play("anim_burning_damage_player")
		else:
			anim_mob.play("anim_burning_damage_mob")
			blink_color_mob(0.5, Color.ORANGE_RED, 0.4)
		var tween = get_tree().create_tween()
		tween.tween_interval(0.3)
	update_effects() # enleve les effets termines

func attack_effect(base: float, coef: float) -> float :
	if "Strong" in effects :
		var idx = effects.find("Strong")
		return base*coef + effect_strength[idx]
	if "Weak" in effects :
		var idx = effects.find("Strong")
		return max(0, base*coef - effect_strength[idx])
	if "Basic" in effects :
		return base
	return base * coef

func damaged_effect(damages: float) -> float :
	var new_damages = damages
	
	if "Tendered" in effects :
		var idx = effects.find("Seasoned")
		effect_timers[idx] = 0
		log.add(get_parent().log_name + " is well tendered, double damages")
		new_damages *= 2
	
	if "Seasoned" in effects :
		var idx = effects.find("Seasoned")
		effect_timers[idx] = 0
		log.add(get_parent().log_name + " is well seasoned, +" + str(effect_strength[idx])+ " damages")
		new_damages += effect_strength[idx]
		
	if "Quick" in effects :
		var idx = effects.find("Quick")
		effect_timers[idx] -= 1
		if randf() > effect_strength[idx]/100.0 :
			log.add(get_parent().log_name + " dodged the attack !") # voir res://scenes/ui/log.gd pour l'implementation du log texte
			new_damages = 0
	update_effects()
	return new_damages


func clear_combat_effects() :
	for effect in ["Strong", "Weak", "Basic"] :
		if not effect in effects : continue
		effect_timers[effects.find(effect)] = 0
	update_effects()

func blink_color_mob(blink_time, blink_color, duration):
	var tween = get_tree().create_tween()
	tween.tween_interval(blink_time)
	tween.tween_callback(mob_combat_texture.set_modulate.bind(blink_color))
	tween.tween_interval(duration) 
	tween.tween_callback(mob_combat_texture.set_modulate.bind(Color.WHITE))
