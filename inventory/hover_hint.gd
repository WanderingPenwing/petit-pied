extends Control

# GERE L'AFFICHAGE DE LA DESCRIPTION DES ITEMS DANS L'INVENTAIRE

@export var name_label: Label
@export var description_label: Label
@export var effect_label: Label

func display(item: InvItem) :
	# mets a jour l'affichage de la description d'item, voir res://inventory/inventory_grid.gd, et res://inventory/recipes_menu.gd
	name_label.text = item.name
	description_label.text = item.description
	effect_label.text = item.hint_text() # voir res://inventory/inventory_item.gd
	reset_size()
