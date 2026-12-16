extends Node3D

const WALL: Resource = preload("res://scenes/static/wall.tscn")
const FLOOR: Resource = preload("res://scenes/static/floor.tscn")
const EGG: Resource = preload("res://scenes/static/egg.tscn")
const STRAWBERRYSAURUS: Resource = preload("res://scenes/entities/mobs/strawberrysaurus.tscn")
const CARROT_REX: Resource = preload("res://scenes/entities/mobs/carrot-rex.tscn")
const SALT: Resource = preload("res://scenes/static/salt.tscn")

const CELL_EMPTY: Vector2i = Vector2i(-1, -1)

const SPAWN_DICT = {Vector2i(1, 0): EGG, Vector2i(2, 0): CARROT_REX, Vector2i(3, 0): STRAWBERRYSAURUS, Vector2i(4, 0): SALT}

func _ready() -> void:
	var layout: TileMapLayer = get_tree().get_first_node_in_group("map_layout")
	var limits: Rect2i = layout.get_used_rect()
	
	for ix in range(limits.position.x-1, limits.position.x+limits.size.x+2) :
		for iy in range(limits.position.y-1, limits.position.y+limits.size.y+2) :
			var pos: Vector2i = Vector2i(ix, iy)
			if layout.get_cell_atlas_coords(pos) != CELL_EMPTY :
				var floor = FLOOR.instantiate()
				floor.position = Vector3(ix, 0, iy)
				self.add_child(floor)
				var cell = layout.get_cell_atlas_coords(pos)
				if cell in SPAWN_DICT.keys() :
					var entity = SPAWN_DICT[cell].instantiate()
					entity.position = Vector3(ix, 0, iy)
					self.add_child(entity)
			else :
				for dir in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)] :
					if layout.get_cell_atlas_coords(pos + dir) != CELL_EMPTY :
						var wall = WALL.instantiate()
						wall.position = Vector3(ix+0.4975*dir.x, 0, iy+0.4975*dir.y)
						self.add_child(wall)
						wall.rotate(Vector3(0, 1, 0), PI/2 - atan2(dir.y, dir.x))
