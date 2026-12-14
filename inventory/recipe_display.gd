extends MarginContainer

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
	pass
