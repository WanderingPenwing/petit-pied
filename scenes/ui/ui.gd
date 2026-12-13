extends Node2D

func _on_inventory_clicked() -> void:
	$inventory.visible = not $inventory.visible
	get_tree().paused = $inventory.visible
