extends TileMapLayer


@export var containers : Dictionary[Vector2i, Inventory]
@export var panos: Dictionary[Vector2i, String]
@export var hints_zone: Dictionary[Vector2i, String]
@export var sound_zone: Dictionary[Vector2i, AudioStream]
@export var wyvern_egg: Vector2i
