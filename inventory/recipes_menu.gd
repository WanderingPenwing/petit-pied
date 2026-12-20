extends TextureRect

## GERE LE MENU GLOBAL DES RECETTES

const BUTTON: Resource = preload("res://scenes/ui/button.tscn")
const RECIPE_DISPLAY: Resource = preload("res://inventory/recipe_display.tscn")

# liste des recettes du menu
var recipes: Array[Recipe] = [
	#preload("res://inventory/recipes/mushroom.tres"),
	#preload("res://inventory/recipes/citrus.tres"),
	preload("res://inventory/recipes/Omelette.tres"),
	preload("res://inventory/recipes/croissant.tres"),
	preload("res://inventory/recipes/toast-rex.tres"),
	preload("res://inventory/recipes/soup.tres"),
	preload("res://inventory/recipes/baguette.tres"),
	preload("res://inventory/recipes/fruit_salad.tres"),
	preload("res://inventory/recipes/carrotcake.tres"),
	preload("res://inventory/recipes/borger.tres"),
	preload("res://inventory/recipes/pie.tres"),
	preload("res://inventory/recipes/tortilla.tres")
]

@export var button_color : Color
@export var button_clicked_color : Color

# recupere le menu de description des items pour afficher le resultat d'une recette
@onready var hint = get_tree().get_first_node_in_group("hint")

func _ready() -> void:
	# on genere la liste de recettes dans le menu
	for recipe in recipes :
		# on cree le bouton sous la recette
		var button = BUTTON.instantiate()
		$margins/scroll/box.add_child(button)
		
		# genere un display de recette (3 citron + 2 fruit = 4 mushroom)
		var display = RECIPE_DISPLAY.instantiate()
		# le code du display est dans res://inventory/recipe_display.gd
		display.set_recipe(recipe) 
		button.clicked.connect(display.cook) # on connecte le bouton au lancement de la recette
		button.add_child(display)
		button.color = button_color
		button.base_color = button_color
		button.hovered_color = button_clicked_color
		
		button.custom_minimum_size = Vector2(200, 26) # regle la taille du bouton
		var whitelist : Array[int] = [State.RECIPE_MENU] # les boutons de recette ne doivent marcher que dans le menu des recettes, voir res://scenes/state.gd pour la gestion de l'etat du jeu
		button.state_whitelist = whitelist 
		button.name = recipe.result.name.replace(" ", "_") + "_recipe_button" # pour du log
	
	get_tree().get_first_node_in_group("canvas").mouse_moved.connect(mouse_moved) # on recupere les mouvements de souris pour le hover

func update_recipes() :
	# mets a jour la quantitee d'items disponible pour les recettes (est ce qu'on en a assez)
	for i in range(len(recipes)) :
		$margins/scroll/box.get_child(i).get_child(0).update_stock()

func _process(delta: float) -> void:
	# si on est pas dans le menu on s'arrete
	if State.current != State.RECIPE_MENU : return # voir res://scenes/state.gd pour la gestion de l'etat du jeu
	
	# gere le defilement des recettes
	if Input.is_action_just_pressed("scroll_up") :
		$margins/scroll.scroll_vertical -= 20
		hint.position = Vector2(-200, 0)
	if Input.is_action_just_pressed("scroll_down") :
		$margins/scroll.scroll_vertical += 20
		hint.position = Vector2(-200, 0)

func mouse_moved(pos:Vector2i) :
	# gere le hover
	# si on est pas dans le menu on s'arrete
	if State.current != State.RECIPE_MENU : return # voir res://scenes/state.gd pour la gestion de l'etat du jeu
	
	hint.position = Vector2(-200, 0) # on cache le menu hover par defaut
	
	if pos.x > 150 or pos.x < 120 : # si on est pas dans la zone des resultats des recettes, pas de hover
		return
	var scroll_y = $margins/scroll.get_v_scroll_bar().value # on recupere le scroll
	var idx = min(int(floor((pos.y + scroll_y + 3)/30)), len(recipes))  # on recupere l'index de la recette au dessus de laquelle est la souris
	# on position et on met a jour le menu hover
	hint.position = Vector2(160, idx*30 - scroll_y + 2)
	hint.display(recipes[idx].result) # voir res://inventory/hover_hint.gd
	
