extends TextureRect

func update_display(item:Resource, quantity:int) -> void :
	$display.texture = item.texture
	$margins/number.text = str(quantity)
	$margins/number.visible = quantity > 1
