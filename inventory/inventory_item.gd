extends Resource

class_name InvItem

@export var name: String
@export var texture: Texture2D
@export_multiline var description: String
@export var weapon: bool = false
@export_enum("None", "Feed", "Heal", "Poison", "Burning", "Strong", "Weak", "Quick", "Cleanse", "Tendered", "Seasoned", "Basic") var consumed_effect = 0
