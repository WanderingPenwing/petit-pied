extends Node2D

func _on_inventory_clicked() -> void:
	$inventory.visible = not $inventory.visible
	get_tree().paused = $inventory.visible
	if $inventory.visible :
		$recipes.hide()


func _on_recipe_button_clicked() -> void:
	$recipes.visible = not $recipes.visible
	get_tree().paused = $recipes.visible
	if $recipes.visible :
		$inventory.hide()
