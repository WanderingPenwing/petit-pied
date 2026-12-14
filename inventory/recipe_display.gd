extends MarginContainer

@onready var chopping = get_tree().get_first_node_in_group("chopping")
@onready var sizzling = get_tree().get_first_node_in_group("sizzling")
@onready var inventory = get_tree().get_first_node_in_group("inventory")
@onready var log = get_tree().get_first_node_in_group("log")

var recipe: Recipe

func set_recipe(r:Recipe) :
	recipe = r
	$box/label1.text = str(r.ingredient1_number)
	$box/ing1.texture = r.ingredient1.texture
	$box/label2.text = " + " + str(r.ingredient2_number)
	$box/ing2.texture = r.ingredient2.texture
	$box/label3.text = " = " + str(r.result_number)
	$box/result.texture = r.result.texture

func cook() :
	State.current = State.COOKING
	if len(recipe.chopping_sequence) > 0 :
		chopping.set_sequence(recipe.chopping_sequence)
		chopping.finished.connect(chopped)
	else :
		sizzling.set_sequence(recipe.sizzling_sequence, 1)
		sizzling.finished.connect(sizzled)

func chopped(score:float) :
	chopping.finished.disconnect(chopped)
	if len(recipe.sizzling_sequence) > 0 :
		sizzling.set_sequence(recipe.sizzling_sequence, score)
		sizzling.finished.connect(sizzled)
	else :
		finished(score)

func sizzled(score:float) :
	sizzling.finished.disconnect(sizzled)
	if score > 0 :
		inventory.pickup(recipe.result, recipe.result_number)
		State.current = State.RECIPE_MENU
	else :
		finished(score)

func finished(score: float) :
	if score > 0 :
		log.add("Successful recipe ! ("+str(round(score*5))+")")
		inventory.pickup(recipe.result, recipe.result_number)
		State.current = State.RECIPE_MENU
	else :
		log.add("Failed recipe")
		State.current = State.RECIPE_MENU
