extends Node3D

const WALL: Resource = preload("res://scenes/static/wall.tscn")
const FLOOR: Resource = preload("res://scenes/static/floor.tscn")
const EGG: Resource = preload("res://scenes/static/egg.tscn")
const DINO: Resource = preload("res://scenes/static/dino.tscn")

const CELL_EMPTY: Vector2i = Vector2i(-1, -1)
const CELL_DINO: Vector2i = Vector2i(1, 0)
const CELL_EGG: Vector2i = Vector2i(2, 0)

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
				if layout.get_cell_atlas_coords(pos) == CELL_EGG :
					var egg = EGG.instantiate()
					egg.position = Vector3(ix, 0, iy)
					self.add_child(egg)
				if layout.get_cell_atlas_coords(pos) == CELL_DINO :
					var dino = DINO.instantiate()
					dino.position = Vector3(ix, 0, iy)
					self.add_child(dino)
			else :
				for dir in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)] :
					if layout.get_cell_atlas_coords(pos + dir) != CELL_EMPTY :
						var wall = WALL.instantiate()
						wall.position = Vector3(ix+0.5*dir.x, 0, iy+0.5*dir.y)
						self.add_child(wall)
						if dir.x != 0 :
							wall.rotate(Vector3(0, 1, 0), PI/2)
