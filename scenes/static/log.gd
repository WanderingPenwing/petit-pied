extends Node3D

## LE CODE QUI GERE LES OEUFS ( les conteneurs qui peuvent drop des items)

const PICKUP_SOUND = preload("res://assets/sound/pickup.wav")

var inventory: Inventory
@onready var player_inventory = get_tree().get_first_node_in_group("inventory")

func _ready() -> void:
	$item.texture = inventory.items.keys()[0].texture

func _on_area_3d_body_entered(body: Node3D) -> void:
	# on detecte quand un truc rentre sur la case
	if not body.is_in_group("player") : return # c'est pas le joueur qui est detecte, on interrompt
	SoundsManager.play_sound(PICKUP_SOUND, "Sfx", true, 1)
	# on ajoute l'item a l'inventaire (voir res://inventory/inventory_grid.gd pour l'implementation de pickup() )
	for item in inventory.items :
		player_inventory.pickup(item, inventory.items[item]) 
	# on s'auto detruit
	self.queue_free()
