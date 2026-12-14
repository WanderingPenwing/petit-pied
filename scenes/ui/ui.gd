extends Node2D

func _on_inventory_clicked() -> void:
	$inventory.visible = not $inventory.visible
	if $inventory.visible :
		$recipes.hide()
		State.current = State.INVENTORY
	else :
		State.current = State.EXPLORING

func _on_recipe_button_clicked() -> void:
	$recipes.visible = not $recipes.visible
	if $recipes.visible :
		$inventory.hide()
		State.current = State.RECIPE_MENU
	else :
		State.current = State.EXPLORING
