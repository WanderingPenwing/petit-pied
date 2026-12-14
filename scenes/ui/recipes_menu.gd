extends TextureRect

const RECIPE_PATH: String = "res://inventory/recipes"
const BUTTON: Resource = preload("res://scenes/ui/button.tscn")
const RECIPE_DISPLAY: Resource = preload("res://inventory/recipe_display.tscn")

var recipes: Array[Recipe] = []

func _ready() -> void:
	var file_paths: Array[String] = []  
	var dir = DirAccess.open(RECIPE_PATH)  
	dir.list_dir_begin()  
	var file_name = dir.get_next()  
	while file_name != "":  
		var file_path = RECIPE_PATH + "/" + file_name  
		if not dir.current_is_dir():  
			recipes.append(load(file_path))
		file_name = dir.get_next()
	
	for recipe in recipes :
		var button = BUTTON.instantiate()
		$margins/scroll/box.add_child(button)
		var display = RECIPE_DISPLAY.instantiate()
		display.set_recipe(recipe)
		button.clicked.connect(display.cook)
		button.add_child(display)
		button.custom_minimum_size = Vector2(200, 40)
		button.state_whitelist = [State.RECIPE_MENU]
