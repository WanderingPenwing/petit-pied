extends Node

const INTRO = -1
const EXPLORING = 0
const INVENTORY = 1
const RECIPE_MENU = 2
const COOKING = 3
const COMBAT = 4

var current = INTRO

func _input(event: InputEvent) -> void:
	if current != INTRO : return
	if event is InputEventKey or event is InputEventMouseButton :
		get_tree().get_first_node_in_group("intro").hide()
		current = EXPLORING
