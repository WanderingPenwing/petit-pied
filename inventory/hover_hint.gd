extends Control

@export var name_label: Label
@export var description_label: Label
@export var effect_label: Label

func display(item: InvItem) :
	name_label.text = item.name
	description_label.text = item.description
	effect_label.text = item.hint_text()
