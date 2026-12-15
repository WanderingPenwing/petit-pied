extends TextureRect

const BUTTON: Resource = preload("res://scenes/ui/button.tscn")
const RECIPE_DISPLAY: Resource = preload("res://inventory/recipe_display.tscn")

var recipes: Array[Recipe] = [
	preload("res://inventory/recipes/mimic_flour.tres")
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
