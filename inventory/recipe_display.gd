extends MarginContainer

const LACKS_ITEM_COLOR = Color("c66f5e")

@onready var chopping = get_tree().get_first_node_in_group("chopping")
@onready var sizzling = get_tree().get_first_node_in_group("sizzling")
@onready var inventory = get_tree().get_first_node_in_group("inventory")
@onready var recipe_menu = get_tree().get_first_node_in_group("recipe_menu")
@onready var log = get_tree().get_first_node_in_group("log")

var recipe: Recipe
var possible = false

func set_recipe(r:Recipe) :
	recipe = r
	$box/label1.text = str(r.ingredient1_number)
	$box/ing1.texture = r.ingredient1.texture
	$box/label3.text = str(r.ingredient2_number)
	$box/ing2.texture = r.ingredient2.texture
	$box/label4.text = " = " + str(r.result_number)
	$box/result.texture = r.result.texture

func update_stock() :
	possible = true
	$box/label1.set("theme_override_colors/font_color", Color.WHITE)
	$box/label3.set("theme_override_colors/font_color", Color.WHITE)
	if not inventory.has(recipe.ingredient1, recipe.ingredient1_number) :
		$box/label1.set("theme_override_colors/font_color", LACKS_ITEM_COLOR)
		possible = false
	if not inventory.has(recipe.ingredient2, recipe.ingredient2_number) :
		$box/label3.set("theme_override_colors/font_color", LACKS_ITEM_COLOR)
		possible = false

func cook() :
	if not possible: return
	inventory.drop(recipe.ingredient1, recipe.ingredient1_number)
	inventory.drop(recipe.ingredient2, recipe.ingredient2_number)
	recipe_menu.update_recipes()
	State.current = State.COOKING
	if len(recipe.chopping_sequence) > 0 :
		chopping.set_sequence(recipe.chopping_sequence, recipe.ingredient1.texture)
		chopping.finished.connect(chopped)
	else :
		sizzling.set_sequence(recipe.sizzling_sequence, recipe.ingredient2.texture, 1)
		sizzling.finished.connect(sizzled)

func chopped(score:float) :
	chopping.finished.disconnect(chopped)
	if len(recipe.sizzling_sequence) > 0 and score > 0:
		sizzling.set_sequence(recipe.sizzling_sequence, recipe.ingredient2.texture, score)
		sizzling.finished.connect(sizzled)
	else :
		finished(score)

func sizzled(score:float) :
	sizzling.finished.disconnect(sizzled)
	finished(score)

func finished(score: float) :
	if score > 0 :
		log.add("Successful recipe ! ("+str(int(round(score*5)))+" stars)")
		inventory.pickup(recipe.result, recipe.result_number)
		State.current = State.RECIPE_MENU
	else :
		log.add("Failed recipe")
		State.current = State.RECIPE_MENU
