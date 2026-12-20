extends TileMapLayer

## GERES LA MINIMAP SUR L'UI
@export var player_icon: Node

func _ready() -> void:
	# au demarrage, copie le layout dans sa tilemap
	var layout = get_tree().get_first_node_in_group("map_layout")
	var limits: Rect2i = layout.get_used_rect()
	
	for ix in range(limits.position.x-1, limits.position.x+limits.size.x+2) :
		for iy in range(limits.position.y-1, limits.position.y+limits.size.y+2) :
			var pos: Vector2i = Vector2i(ix, iy)
			if layout.get_cell_atlas_coords(pos) != Vector2i(-1, -1) :
				self.set_cell(pos, 0, Vector2i(0, 0))
	
	for pos in layout.panos :
		self.set_cell(pos, 0, Vector2i(1, 0))
	
	# lie l'event d'un mouvement de joueur a sa fonction player_moved
	get_tree().get_first_node_in_group("player").moved.connect(player_moved)


func player_moved(move: Vector2i, rot: float) :
	# bouge la map dans l'affichage
	self.position -= Vector2(move.x*6, move.y*6)
	player_icon.rotation = -rot
