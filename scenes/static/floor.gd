extends Node3D

var setup = false

func _ready() -> void:
	var toppings = []
	for child in get_children() :
		if child.is_in_group("toppings") :
			toppings.append(child)
			child.hide()
	var topping = toppings.pick_random()
	topping.show()
	topping.rotation.y += PI/2 * randi_range(0, 3)
