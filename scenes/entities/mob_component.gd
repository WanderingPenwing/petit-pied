extends Area3D

## GERE LE COMBAT AVEC UN MOB
# (detection du joueur puis combat), script d'un noeud a mettre dans les mobs

const HURT_SOUND = preload("res://assets/sound/hurt_mob.wav")
const DEATH_SOUND = preload("res://assets/sound/death.wav")
const COMBAT_MUSIC = preload("res://assets/sound/music/combat_song.wav")
@export var roar_sound: AudioStream

@export var stats: MobStats # stats de nous
@onready var log = get_tree().get_first_node_in_group("log")
@onready var ui = get_tree().get_first_node_in_group("ui")
@onready var inventory = get_tree().get_first_node_in_group("inventory")
@onready var player_effect_component = get_tree().get_first_node_in_group("player_effect_component")
@onready var effects_container = get_tree().get_first_node_in_group("mob_effects_container")

const ATTACK_HINTS: Array[String] = [", not very effective...", "", ", very effective !"]
var in_combat: bool = false
var health: float = 0
var attack_number: int = 0
var log_name: String = ""

func _ready() :
	# on connecte les boutons d'attaque
	ui.left_attack.connect(left_attack)
	ui.right_attack.connect(right_attack)
	
	health = float(stats.health) # on initialise la vie du mob
	log_name = stats.name # on definit son log_name pour gerer les effets apres (voir res://scenes/entities/effect_component.gd)


func _on_body_entered(body: Node3D) -> void:
	# quand on detecte un truc
	if body.is_in_group("player") : # si c'est le joueur alors on demarre un combat
		SoundsManager.clear_music()
		SoundsManager.play_sound(COMBAT_MUSIC, "Music", false, 1, SoundsManager, true, true)
		log.add("It's dinner time !") # voir res://scenes/ui/log.gd pour l'implementation du log texte
		in_combat = true # pour savoir si c'est nous qui somme en combat (touts es mobs recoivent les events)
		attack_number = 0 # pour compter les attaques avant un un effet de bouffe
		
		# lance l'animation de demarrage de combat (voir res://scenes/ui/ui.gd)
		ui.start_combat_anim(stats.base_texture)
		get_parent().hide() # on cache le mob 3d
		$effect_component.add_to_group("ennemy_effect_component") # on rend l'effect component public
		self.add_to_group("ennemy")
		if roar_sound :
			SoundsManager.play_sound(roar_sound, "Sfx", true, 1.5)

func compute_resistance(item: InvItem) :
	# selon l'arme utilise on renvoit la bonne stat (0 = resistant, 1 = neutre , 2 = faible)
	if item.name == "Knife" :
		return stats.cutting
	elif item.name == "Mallet" :
		return stats.blunting
	elif item.name == "Fork" : 
		return stats.piercing
	else :
		return 0

func left_attack() :
	if not in_combat : return # c'est pas pour nous l'event
	var item_name = inventory.items[0].name
	if item_name == "" : item_name = "Fist"
	player_attack(item_name, compute_resistance(inventory.items[0]))  #index 0 c'est le slot arme gauche, voir res://inventory/inventory_grid.gd

func right_attack() :
	if not in_combat : return # c'est pas pour nous l'event
	var item_name = inventory.items[1].name
	if item_name == "" : item_name = "Fist"
	player_attack(item_name, compute_resistance(inventory.items[1]))  #index 1 c'est le slot arme droite, voir res://inventory/inventory_grid.gd

func player_attack(item_name: String, resistance: int) :
	var damages = player_effect_component.attack_effect(10, 2.0**(resistance -1))
	var text = item_name + " attack"
	if damages != 10 : # si les degats on ete modifie par une resistance
		text += ATTACK_HINTS[resistance]
	log.add(text) # voir res://scenes/ui/log.gd pour l'implementation du log texte
	var final_damages = $effect_component.damaged_effect(damages)
	log.add(self.stats.name + " lost " + str(int(final_damages)) + " health")
	hurt(final_damages) # 0.5 si resistant, 1 si neutre, 2 si faible
	player_end_turn() # si on est encore en vie on replique

func player_end_turn() :
	player_effect_component.end_turn_effects()
	var tween = get_tree().create_tween()
	tween.tween_interval(0.2)
	tween.tween_callback(mob_attack)
	State.current = State.COMBAT_MOB_TURN
	
func mob_attack() :
	# attaque du monstre
	if health <= 0 : return
	# voir res://scenes/state.gd pour la gestion de l'etat du jeu
	$effect_component.start_turn_effects()
	if health <= 0 : return
	var tween = get_tree().create_tween()
	tween.tween_interval(1.2)
	if stats.attacks_before_item >= 0 and attack_number % (stats.attacks_before_item + 1) == stats.attacks_before_item :
		tween.tween_interval(0.6)
		ui.mob_eat(stats.attack_item.texture) # voir res://scenes/ui/ui.gd
		tween.tween_callback(log.add.bind(stats.name + " ate " + stats.attack_item.name)) # voir res://scenes/ui/log.gd pour l'implementation du log texte
		tween.tween_callback(stats.attack_item.use.bind($effect_component, player_effect_component))
	else :
		ui.mob_attack(stats.base_texture, stats.attack_texture)  # voir res://scenes/ui/ui.gd
		tween.tween_callback(damage_player)
	tween.tween_interval(0.3)
	tween.tween_callback(end_attack)
	attack_number += 1

func damage_player() :
	var damages = $effect_component.attack_effect(stats.attack_damage, 1)
	log.add(stats.name + " dealt " + str(int(damages)) + " points of damage") # voir res://scenes/ui/log.gd pour l'implementation du log texte
	
	State.hurt(player_effect_component.damaged_effect(damages)) # voir res://scenes/state.gd pour la gestion de l'etat du jeu

func end_attack() :
	# voir res://scenes/state.gd pour la gestion de l'etat du jeu
	if State.current == State.DEAD : return
	$effect_component.end_turn_effects()
	var tween = get_tree().create_tween()
	tween.tween_interval(0.2)
	tween.tween_callback(player_start_turn)

func player_start_turn() :
	player_effect_component.start_turn_effects()
	State.current = State.COMBAT_PLAYER_TURN

func hurt(amount:float) :
	health -= amount
	SoundsManager.play_sound(HURT_SOUND, "Sfx", true, 3)
	if health < 0.5*stats.health :
		ui.mob_splatter()
	if health <= 0 :
		SoundsManager.play_sound(DEATH_SOUND, "Sfx", true, 3)
		log.add(stats.name + " defeated !") # voir res://scenes/ui/log.gd pour l'implementation du log texte
		inventory.pickup(stats.dropped_item, stats.dropped_quantity)
		end_combat()
		self.queue_free()
		ui.end_combat_anim()

func heal(amount:float) :
	health = max(stats.health, health + amount)

func end_combat() :
	player_effect_component.clear_combat_effects()
	$effect_component.clear_combat_effects()
	effects_container.clear()
	self.remove_from_group("ennemy")
	$effect_component.remove_from_group("ennemy_effect_component")
	in_combat = false
	SoundsManager.clear_music()
	SoundsManager.play_sound(SoundsManager.Music, "Music", false, 1, SoundsManager, true, true)

func escape_combat() :
	# appele quand le joueur fuit un combat
	get_parent().show()
	end_combat()
