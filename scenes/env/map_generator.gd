extends Node3D

## GENERE LE MONDE 3D (oui le nom est pas explicite)

const WALL: Resource = preload("res://scenes/static/wall.tscn")
const FLOOR: Resource = preload("res://scenes/static/floor.tscn")
const LOG: Resource = preload("res://scenes/static/log.tscn")
const PANO: Resource = preload("res://scenes/static/pano.tscn")
const HINTS_ZONE: Resource = preload("res://scenes/static/hints_zone.tscn")
const SOUND_ZONE: Resource = preload("res://scenes/static/sound_zone.tscn")
const WYNVERN_EGG: Resource = preload("res://scenes/static/wyvern_egg.tscn")
const CORNER: Resource = preload("res://scenes/static/corner.tscn")

const STRAWBERRYSAURUS: Resource = preload("res://scenes/entities/mobs/strawberrysaurus.tscn")
const CARROT_REX: Resource = preload("res://scenes/entities/mobs/carrot-rex.tscn")
const DINO_SUS: Resource = preload("res://scenes/entities/mobs/dino_sus.tscn")
const JAPALENEROS: Resource = preload("res://scenes/entities/mobs/japalenerosaurus.tscn")
const NOTABOARD: Resource = preload("res://scenes/entities/mobs/notaboardsaurus.tscn")
const WYVERN: Resource = preload("res://scenes/entities/mobs/wyvern.tscn")

const CELL_EMPTY: Vector2i = Vector2i(-1, -1)

# correspondance entre l'atlas de la tilemap et quelle entitee faire spawner
const SPAWN_DICT = {Vector2i(2, 0): CARROT_REX, Vector2i(3, 0): STRAWBERRYSAURUS, Vector2i(5, 0): DINO_SUS, Vector2i(6, 0): JAPALENEROS, Vector2i(7, 0): NOTABOARD, Vector2i(8, 0): WYVERN}


func _ready() -> void:
	# generation de la map
	var layout: TileMapLayer = get_tree().get_first_node_in_group("map_layout")
	var limits: Rect2i = layout.get_used_rect()
	
	# on parcourt la map de reference
	for ix in range(limits.position.x-1, limits.position.x+limits.size.x+2) :
		for iy in range(limits.position.y-1, limits.position.y+limits.size.y+2) :
			
			var pos: Vector2i = Vector2i(ix, iy)
			
			if layout.get_cell_atlas_coords(pos) != CELL_EMPTY : # si la cellule n'est pas vide
				# on ajoute le sol
				var floor = FLOOR.instantiate()
				floor.position = Vector3(ix, 0, iy)
				self.add_child(floor)
				
				# on regarde si on doit ajouter une entitee
				var cell = layout.get_cell_atlas_coords(pos)
				if cell in SPAWN_DICT.keys() :
					var entity = SPAWN_DICT[cell].instantiate()
					entity.position = Vector3(ix, 0, iy)
					self.add_child(entity)
			
			else : # si la cellule est vide on regarde si on doit afficher un mur
				var edge = false
				for dir in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)] :
					if layout.get_cell_atlas_coords(pos + dir) != CELL_EMPTY :
						edge = true
						# si un voisin d'une case vide est une case pleine, on met un mur
						var wall = WALL.instantiate()
						wall.position = Vector3(ix+0.4975*dir.x, 0, iy+0.4975*dir.y)
						self.add_child(wall)
						wall.rotate(Vector3(0, 1, 0), PI/2 - atan2(dir.y, dir.x)) # bien orienter le mur
				if not edge :
					for delta in [Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, -1), Vector2i(-1, 1)] :
						if layout.get_cell_atlas_coords(pos + delta) != CELL_EMPTY :
							var corner = CORNER.instantiate()
							corner.position = Vector3(ix, 0, iy)
							self.add_child(corner)
							break
	
	for pos in layout.containers :
		var log = LOG.instantiate()
		log.position = Vector3(pos.x, 0, pos.y)
		log.inventory = layout.containers[pos]
		self.add_child(log)
	
	for pos in layout.panos :
		var pano = PANO.instantiate()
		pano.position = Vector3(pos.x, 0, pos.y)
		pano.text = layout.panos[pos]
		self.add_child(pano)
	
	for pos in layout.hints_zone :
		var hints_zone = HINTS_ZONE.instantiate()
		hints_zone.position = Vector3(pos.x, 0, pos.y)
		hints_zone.text = layout.hints_zone[pos]
		self.add_child(hints_zone)
	
	for pos in layout.sound_zone :
		var sound_zone = SOUND_ZONE.instantiate()
		sound_zone.position = Vector3(pos.x, 0, pos.y)
		sound_zone.sound = layout.sound_zone[pos]
		self.add_child(sound_zone)
	
	var wyvern_egg = WYNVERN_EGG.instantiate()
	wyvern_egg.position = Vector3(layout.wyvern_egg.x, 0, layout.wyvern_egg.y)
	self.add_child(wyvern_egg)
