extends TextureRect

const BUTTON: Resource = preload("res://scenes/ui/button.tscn")
const RECIPE_DISPLAY: Resource = preload("res://inventory/recipe_display.tscn")

var recipes: Array[Recipe] = [
	preload("res://inventory/recipes/mushroom.tres"),
	preload("res://inventory/recipes/citrus.tres"),
	preload("res://inventory/recipes/toast-rex.tres"),
	preload("res://inventory/recipes/soup.tres"),
	preload("res://inventory/recipes/fruit_salad.tres"),
	preload("res://inventory/recipes/carrotcake.tres"),
	preload("res://inventory/recipes/tortilla.tres"),
	preload("res://inventory/recipes/borger.tres"),
	preload("res://inventory/recipes/pie.tres")
]

func _ready() -> void:
	for recipe in recipes :
		var button = BUTTON.instantiate()
		$margins/scroll/box.add_child(button)
		var display = RECIPE_DISPLAY.instantiate()
		display.set_recipe(recipe)
		button.clicked.connect(display.cook)
		button.add_child(display)
		button.custom_minimum_size = Vector2(200, 40)
		var whitelist : Array[int] = [State.RECIPE_MENU]
		button.state_whitelist = whitelist
		button.name = recipe.result.name.replace(" ", "_") + "_recipe_button"

func update_recipes() :
	print("updated recipes")
	for i in range(len(recipes)) :
		$margins/scroll/box.get_child(i).get_child(0).update_stock()
