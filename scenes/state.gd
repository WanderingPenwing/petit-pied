extends Node

## GERE L'ETAT GLOBAL DU JEU

const HURT_SOUND = preload("res://assets/sound/hurt_player.wav")
const SCROLL_SOUND = preload("res://assets/sound/page.wav")
const HUNGY_SOUND = preload("res://assets/sound/hungy.wav")
const VERY_HUNGY_SOUND = preload("res://assets/sound/very_hungy.wav")

const INTRO = -1
const EXPLORING = 0
const INVENTORY = 1
const RECIPE_MENU = 2
const COOKING = 3
const COMBAT_PLAYER_TURN = 4
const COMBAT_MOB_TURN = 5
const COMBAT_INVENTORY = 6
const SETTINGS = 7
const DEAD = 100

var current = INTRO # on demarre a l'intro lol
# on peut demander l'etat en faisant State.current == State.INTRO n'importe ou
var moving_animation = true

var health: float = 100
var food: float = 100
var log_name = "Player" # pour gerer les effets, voir res://scenes/entities/effect_component.gd
var effects_container: Node

func finish_intro() :
		get_tree().get_first_node_in_group("intro").hide()
		var intro2 = get_tree().get_first_node_in_group("intro2")
		intro2.show()
		var tween = get_tree().create_tween()
		tween.tween_interval(0.2)
		tween.tween_callback(intro2.hide)
		
		SoundsManager.play_sound(SCROLL_SOUND, "Sfx", false, 2.8)
		current = EXPLORING
		effects_container = get_tree().get_first_node_in_group("player_effects_container")


func hurt(damage: float) :
	# applique de degats au joueur, utilise par les mobs (res://scenes/entities/mob_component.gd)
	# et par les effets res://scenes/entities/effect_component.gd
	health -= damage
	SoundsManager.play_sound(HURT_SOUND, "Sfx", true, 3)
	if health <= 0 : # FIIIIIIINNNNN
		get_tree().get_first_node_in_group("log").add("You died ! Game Over...")
		health = 0
		current = DEAD
		get_tree().get_first_node_in_group("game_over").show()
		# j'ai pas gere plus que ca, le state DEAD, met en pause tout
	
	# mets a jour la barre de vie
	get_tree().get_first_node_in_group("health_bar").value = health
	get_tree().get_first_node_in_group("health_counter").set_value(int(round(health)))

func tire(amount: float) :
	# fait diminuer la barre de nourriture du joueur (utilise quand on bouge par res://scenes/entities/player.gd)
	
	if food - amount < 50 and food >= 50 :
		SoundsManager.play_sound(HUNGY_SOUND, "Sfx", false, 5)
		get_tree().get_first_node_in_group("log").add("You start to feel hungry")
	if food - amount < 20 and food >= 20 :
		SoundsManager.play_sound(VERY_HUNGY_SOUND, "Sfx", false, 8)
		get_tree().get_first_node_in_group("log").add("You feel VERY hungry")
		
	food -= amount
	if food <= 0 : # FIIIIINNNN
		get_tree().get_first_node_in_group("log").add("You are exhausted ! Game Over...")
		food = 0
		current = DEAD
		get_tree().get_first_node_in_group("game_over").show()
		# cf mort dans hurt()
	
	# mets a jour la barre de bouffe
	get_tree().get_first_node_in_group("food_bar").value = food
	get_tree().get_first_node_in_group("food_counter").set_value(int(round(food)))


func heal(amount: float) :
	# regenere le joueur (gestion des effets de bouffe)
	health = min(100, health + amount)
	get_tree().get_first_node_in_group("health_bar").value = health
	get_tree().get_first_node_in_group("health_counter").set_value(int(round(health)))


func feed(amount: float) :
	# nourris le joueur (gestion des effets de bouffe)
	food = min(100, food + amount)
	get_tree().get_first_node_in_group("food_bar").value = food
	get_tree().get_first_node_in_group("food_counter").set_value(int(round(food)))
