extends Resource

## ENUMERE LES STATS D'un MOB

class_name MobStats

@export var name: String
@export var base_texture: Texture2D
@export var attack_texture: Texture2D
@export var health: float = 10
@export_enum("resistant", "neutral", "weak") var blunting: int = 0
@export_enum("resistant", "neutral", "weak") var cutting: int = 0
@export_enum("resistant", "neutral", "weak") var piercing: int = 0
@export var dropped_item: InvItem
@export var dropped_quantity: int = 1
@export var attack_item: InvItem
@export var attack_damage: float = 0
@export var attacks_before_item: int = -1
