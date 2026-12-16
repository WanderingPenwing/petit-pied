extends TextureRect

## GERE L'AFFICHAGE D'UN ITEM DANS UN SLOT

func update_display(item:Resource, quantity:int) -> void :
	# utilise par res://inventory/inventory_grid.gd
	$display.texture = item.texture
	$margins/number.text = str(quantity)
	$margins/number.visible = quantity > 1
