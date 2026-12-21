extends MarginContainer

## GERE L'AFFICHAGE ET LA CUISINE D'UNE RECETTE PARTICULIERE

const LACKS_ITEM_COLOR = Color("c66f5e")
const SUCCESS_SOUND = preload("res://assets/sound/cooking_sucess.wav")
const FAIL_SOUND = preload("res://assets/sound/cooking_fail.wav")
const CRACK_SOUND = preload("res://assets/sound/egg_crack.wav")
const COOKING_MUSIC = preload("res://assets/sound/music/cooking2.wav")
const STRANGE_MEAL = preload("res://inventory/items/Strangemeal.tres")

@onready var chopping = get_tree().get_first_node_in_group("chopping")
@onready var sizzling = get_tree().get_first_node_in_group("sizzling")
@onready var inventory = get_tree().get_first_node_in_group("inventory")
@onready var recipe_menu = get_tree().get_first_node_in_group("recipe_menu")
@onready var log = get_tree().get_first_node_in_group("log")
@onready var hint = get_tree().get_first_node_in_group("hint")

var recipe: Recipe
var possible = false

func set_recipe(r:Recipe) :
	# appele par res://inventory/recipes_menu.gd lors de la generation du menu
	# affiche les textures des items de la recette
	recipe = r
	$box/label1.text = str(r.ingredient1_number)
	$box/ing1.texture = r.ingredient1.texture
	$box/label3.text = str(r.ingredient2_number)
	$box/ing2.texture = r.ingredient2.texture
	$box/label4.text = " = " + str(r.result_number)
	$box/result.texture = r.result.texture

func update_stock() :
	# mets a jour la faisabilite d'une recette
	possible = true
	# la couleur du nombre d'item necessaire est blanc par defaut
	$box/label1.set("theme_override_colors/font_color", Color.WHITE)
	$box/label3.set("theme_override_colors/font_color", Color.WHITE)
	
	# check si on a pas assez de l'ingredient 1
	if not inventory.has(recipe.ingredient1, recipe.ingredient1_number) : # demande a l'inventaire (res://inventory/inventory_grid.gd)
		$box/label1.set("theme_override_colors/font_color", LACKS_ITEM_COLOR)
		possible = false
	
	# check si on a pas assez de l'ingredient 2
	var ingredient2_in_stock = false
	if recipe.ingredient1.name == recipe.ingredient2.name : # si cest 2 fois le meme ingredient on regarde la quantitee totale
		ingredient2_in_stock = inventory.has(recipe.ingredient1, recipe.ingredient1_number + recipe.ingredient2_number)
	else : # sinon check normal
		ingredient2_in_stock = inventory.has(recipe.ingredient2, recipe.ingredient2_number)
	
	if not ingredient2_in_stock :
		$box/label3.set("theme_override_colors/font_color", LACKS_ITEM_COLOR)
		possible = false


func cook() :
	# lance la cuisine de la recette
	if not possible: return # on a pas assez d'ingredients
	hint.position = Vector2(-200, 0)
	SoundsManager.clear_music()
	SoundsManager.play_sound(COOKING_MUSIC, "Music", false, 1, SoundsManager, true, true)
	
	# on retire les items de l'inventaire
	inventory.drop(recipe.ingredient1, recipe.ingredient1_number) # fait appel a drop de (res://inventory/inventory_grid.gd)
	inventory.drop(recipe.ingredient2, recipe.ingredient2_number)
	
	recipe_menu.update_recipes() # mets a jour la faisabilite des recettes (on a perdu des ingredients)
	
	# on passe a l'etat cooking
	State.current = State.COOKING	# voir res://scenes/state.gd pour la gestion de l'etat du jeu
	
	if len(recipe.chopping_sequence) > 0 : # si on a du chopping
		chopping.set_sequence(recipe.chopping_sequence, recipe.ingredient1.texture) # voir res://scenes/ui/chop.gd
		chopping.finished.connect(chopped)
	else : # sinon on passe direct au sizzle
		sizzling.set_sequence(recipe.sizzling_sequence, recipe.ingredient2.texture, 1) # voir res://scenes/ui/sizzle.gd
		sizzling.finished.connect(sizzled)

func chopped(score:float) :
	# on afini le mini jeu de decoupe
	chopping.finished.disconnect(chopped)
	if len(recipe.sizzling_sequence) > 0 and score > 0:
		# si sizzling et score positif, on continue
		sizzling.set_sequence(recipe.sizzling_sequence, recipe.ingredient2.texture, score)
		sizzling.finished.connect(sizzled)
	else :
		# si on a foire ou pas de sizzling on s'arrete la
		finished(score)

func sizzled(score:float) :
	# on a fini le min jeu de cuisson
	sizzling.finished.disconnect(sizzled)
	finished(score)

func finished(score: float) :
	# fin de la cuisine
	if score > 0 : # ona reussi
		SoundsManager.play_sound(SUCCESS_SOUND, "Sfx", false, 6)
		log.add("Successful recipe ! ("+str(int(round(score*5)))+" stars)") # voir res://scenes/ui/log.gd pour l'implementation du log texte
		inventory.pickup(recipe.result, recipe.result_number) # on gagne le resultat (res://inventory/inventory_grid.gd)
	else : # echec
		SoundsManager.play_sound(FAIL_SOUND, "Sfx", false, 1.5)
		log.add("Failed recipe") # voir res://scenes/ui/log.gd pour l'implementation du log texte
		inventory.pickup(STRANGE_MEAL, 1)
		if recipe.result.name == "The Omelet" :
			State.current = State.DEAD
			SoundsManager.play_sound(CRACK_SOUND, "Sfx", false, 3)
			SoundsManager.clear_music()
			get_tree().get_first_node_in_group("lose_screen").show()
	
	SoundsManager.clear_music()
	SoundsManager.play_sound(SoundsManager.Music, "Music", false, 1, SoundsManager, true, true)
	# on revient a l'etat du menu des recettes
	State.current = State.RECIPE_MENU # voir res://scenes/state.gd pour la gestion de l'etat du jeu
