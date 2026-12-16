extends Node

const INTRO = -1
const EXPLORING = 0
const INVENTORY = 1
const RECIPE_MENU = 2
const COOKING = 3
const COMBAT_PLAYER_TURN = 4
const COMBAT_MOB_TURN = 5
const COMBAT_INVENTORY = 6
const DEAD = 100

var current = INTRO

var health: float = 100
var food: float = 100
var log_name = "Player"

func _input(event: InputEvent) -> void:
	if current != INTRO : return
	if event is InputEventKey or event is InputEventMouseButton :
		get_tree().get_first_node_in_group("intro").hide()
		current = EXPLORING

func hurt(damage: float) :
	health -= damage
	if health <= 0 :
		get_tree().get_first_node_in_group("log").add("You died ! Game Over...")
		health = 0
		current = DEAD
	get_tree().get_first_node_in_group("health_bar").value = health

func tire(amount: float) :
	food -= amount
	if food <= 0 :
		get_tree().get_first_node_in_group("log").add("You are exhausted ! Game Over...")
		food = 0
		current = DEAD
	get_tree().get_first_node_in_group("food_bar").value = food

func heal(amount: float) :
	health = min(100, health + amount)
	get_tree().get_first_node_in_group("health_bar").value = health

func feed(amount: float) :
	food = min(100, food + amount)
	get_tree().get_first_node_in_group("food_bar").value = food
