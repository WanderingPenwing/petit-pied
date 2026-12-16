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

@onready var hint = get_tree().get_first_node_in_group("hint")

func _ready() -> void:
	for recipe in recipes :
		var button = BUTTON.instantiate()
		$margins/scroll/box.add_child(button)
		var display = RECIPE_DISPLAY.instantiate()
		display.set_recipe(recipe)
		button.clicked.connect(display.cook)
		button.add_child(display)
		button.custom_minimum_size = Vector2(200, 26)
		var whitelist : Array[int] = [State.RECIPE_MENU]
		button.state_whitelist = whitelist
		button.name = recipe.result.name.replace(" ", "_") + "_recipe_button"
	get_tree().get_first_node_in_group("canvas").mouse_moved.connect(mouse_moved)

func update_recipes() :
	for i in range(len(recipes)) :
		$margins/scroll/box.get_child(i).get_child(0).update_stock()

func _process(delta: float) -> void:
	if State.current != State.RECIPE_MENU : return
	if Input.is_action_just_pressed("scroll_up") :
		$margins/scroll.scroll_vertical -= 20
		hint.position = Vector2(-200, 0)
	if Input.is_action_just_pressed("scroll_down") :
		$margins/scroll.scroll_vertical += 20
		hint.position = Vector2(-200, 0)

func mouse_moved(pos:Vector2i) :
	if State.current != State.RECIPE_MENU : return
	hint.position = Vector2(-200, 0)
	if pos.x > 150 or pos.x < 120 :
		return
	var scroll_y = $margins/scroll.get_v_scroll_bar().value
	var idx = int(floor((pos.y + scroll_y + 3)/31))
	hint.position = Vector2(160, idx*31 + 3 - scroll_y)
	hint.display(recipes[idx].result)
	
