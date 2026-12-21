extends GridContainer

## GERE L'INVENTAIRE

const VICTORY_SOUND = preload("res://assets/sound/victory.wav")
const MUCH_SOUND = preload("res://assets/sound/player_munch.wav")
const EMPTY = preload("res://inventory/items/empty.tres") # item vide
const SLOT = preload("res://inventory/inventory_slot.tscn") # widget de slot (flemme de les mettre a la main)
const N_SLOTS = 4*9

# la liste items contient les deux slots d'arme (index 0 c'est gauche, index 1 c'est droite, puis tout le reste de l'inventaire)
# je donnes les armes de bases
var items: Array[InvItem] = [preload("res://inventory/items/knife.tres"), preload("res://inventory/items/fork.tres")]
var item_quantities: Array[int] = [1, 1, 1] # je range le nombre d'item dans un slot a part

var holding: int = -1 # index du slot que je tiens (quand je bouge un truc)
var hovering: int = -1 # index du slot que j'hover

# les slots d'armes geres a part
@export var slot_left: TextureRect
@export var slot_right: TextureRect

@onready var log = get_tree().get_first_node_in_group("log")
@onready var hint = get_tree().get_first_node_in_group("hint")
@onready var mouse_slot = get_tree().get_first_node_in_group("mouse_slot")
@onready var canvas = get_tree().get_first_node_in_group("canvas")
@onready var player_effect_component = get_tree().get_first_node_in_group("player_effect_component")
@onready var anim_player = get_tree().get_first_node_in_group("anim_player")
@onready var anim_mob = get_tree().get_first_node_in_group("anim_mob")
@onready var mob_combat_texture = get_tree().get_first_node_in_group("mob_combat_texture")

func _ready() -> void:
	# on ajoute les slots
	self.add_child(SLOT.instantiate())
	for i in range(N_SLOTS-1) :
		self.add_child(SLOT.instantiate())
		items.append(EMPTY)
		item_quantities.append(0)
	# on connecte les mouvement de la souris a la fonction "mouse_moved"
	get_tree().get_first_node_in_group("canvas").mouse_moved.connect(mouse_moved)
	# on met a jour visuellement les slots
	update_display()

func get_slot(index: int) :
	# les 2 premiers slots sont les slots d'armes, donc si je veux l'index du slot dans la grille, je doit soustraire 2 a l'index
	if index > 1 :
		return get_child(index-2)
	elif index == 0 :
		return slot_left
	else :
		return slot_right


func _process(delta: float) -> void:
	# si on est pas dans l'inventaire on s'interrompt, voir res://scenes/state.gd pour la gestion de l'etat du jeu
	if not State.current in [State.INVENTORY, State.COMBAT_INVENTORY] : 
		mouse_slot.position = Vector2(-200, 0)
		return
	
	if holding == -1 and hovering != -1 : # si on hover un slot et qu'on ne tient rien (pas en train de deplacer un truc)
		if Input.is_action_just_pressed("click") : # on pickup l'item
			holding = hovering
			get_slot(holding).update_display(EMPTY, 0) # on cache l'item du slot qu'on a pique
			mouse_slot.update_display(items[holding], item_quantities[holding]) # on affiche l'item dans le slot qui suit la souris
			
		if Input.is_action_just_pressed("right_click") :
			if items[hovering].name == "The Omelet" :
				SoundsManager.play_sound(MUCH_SOUND, "Sfx", 3)
				SoundsManager.play_sound(VICTORY_SOUND, "Sfx", 6)
				SoundsManager.clear_music()
				get_tree().get_first_node_in_group("win_screen").show()
				State.current = State.DEAD
			elif items[hovering].consumed_effect != 0 : # si c'est un consommable, on essaye de l'utiliser
				# voir res://inventory/inventory_item.gd pour l'implementation de use()
				# le if sert a verifier que l'item a bien ete utilise avant de l'enlever
				if items[hovering].use(player_effect_component, get_tree().get_first_node_in_group("ennemy_effect_component")) :
					SoundsManager.play_sound(MUCH_SOUND, "Sfx", true, 1.5)
					if State.current == State.COMBAT_INVENTORY : # si on est en combat on passe au tour du mob
						hint.position = Vector2(-200, 0)
						get_parent().get_parent().hide()
						get_tree().get_first_node_in_group("ennemy").player_end_turn()
						if items[hovering].effect_name() in ["Quick", "Strong"] :
							anim_player.play("anim_statup_player")
						elif items[hovering].effect_name() in ["Weak"] :
							var tween = get_tree().create_tween()
							anim_mob.play("anim_statdown_mob")
							blink_color_mob(0.4, Color.LIGHT_BLUE, 0.5)
						elif items[hovering].effect_name() in ["Seasoned"] :
							anim_mob.play("anim_seasoned_mob")
							blink_color_mob(0.6, Color.YELLOW_GREEN, 0.3)
						elif items[hovering].effect_name() in ["Poison"] :
							anim_mob.play("anim_poison_damage_mob")
							blink_color_mob(0.2, Color.MEDIUM_PURPLE, 0.4)
						elif items[hovering].effect_name() in ["Burning"] :
							anim_mob.play("anim_burning_damage_mob")
							blink_color_mob(0.5, Color.ORANGE_RED, 0.4)
					drop(items[hovering], 1)
	
	elif holding != -1 : # si on tient quelque chose
		mouse_slot.position = Vector2(canvas.mouse_pos) - Vector2(12, 12) # on met a jour la position du slot qui suit la souris
		
		if Input.is_action_just_pressed("click") : # on veut deposer un truc
			 # si on est au dessus du vide ou qu'on essaye de mettre un item classique dans un slot d'arme
			if hovering == -1 :
				get_slot(holding).update_display(items[holding], item_quantities[holding]) # on reaffiche le slot initial
			else :
				# beaucoup de ligne, mais c'est juste un swap des items a l'index holding et l'index hovering
				# si on swap avec un item vide, c'est dans les fait un deplacement simple
				var item_held = items[holding]
				var quantity_held = item_quantities[holding]
				items[holding] = items[hovering]
				item_quantities[holding] = item_quantities[hovering]
				items[hovering] = item_held
				item_quantities[hovering] = quantity_held
				update_display()
			# on reset le slot qui suit la souris
			holding = -1
			mouse_slot.position = Vector2(-200, 0)


func pickup(item: Resource, quantity: int) :
	# ajoute des items a l'inventaire
	# voir res://scenes/static/egg.gd, res://scenes/entities/mob_component.gd et res://inventory/recipe_display.gd
	# pour des scripts qui l'utilisent
	log.add("Picked up "+str(quantity) + " " + item.name) # voir res://scenes/ui/log.gd pour l'implementation du log texte
	
	for i in range(len(items)) : # on essaye de trouver un slot qui contient deja l'item
		if items[i] == item :
			item_quantities[i] += quantity # si on a trouve, on ajoute la quantite
			update_display()
			return
	
	# si on a pas trouve de slot avec l'item, on cherche un slot vide
	for i in range(len(items)) :
		if items[i] == EMPTY :
			items[i] = item
			item_quantities[i] = quantity
			update_display()
			return
	# si on a pas trouve de slot vide
	log.add("Could not pickup " + item.name + " inventory full")


func mouse_moved(pos: Vector2i) :
	hovering = -1 
	# si on n'est pas dans l'inventaire on s'arrete la, voir res://scenes/state.gd pour la gestion de l'etat du jeu
	if not State.current in [State.INVENTORY, State.COMBAT_INVENTORY] : return
	hint.position = Vector2(-200, 0)
	if pos.x > 220 or pos.y > 200 :
		return
		
	var idx = round(pos.x*9/220) + round(pos.y/24)*9
	if idx > N_SLOTS :
		# on verifie qu'on est pas en combat avant de toucher aux slots d'armes
		if State.current != State.COMBAT_INVENTORY : # voir res://scenes/state.gd pour la gestion de l'etat du jeu
			if pos.x > slot_left.global_position.x and pos.x < slot_left.global_position.x + slot_left.size.x and pos.y > slot_left.global_position.y and pos.y < slot_left.global_position.y + slot_left.size.y :
				idx = 0
			elif pos.x > slot_right.global_position.x and pos.x < slot_right.global_position.x + slot_right.size.x and pos.y > slot_right.global_position.y and pos.y < slot_right.global_position.y + slot_right.size.y :
				idx = 1
	else :
		idx += 2
	
	if idx >= len(items) or idx < 0 : return # le slot n'existe pas
	
	hovering = idx # on hover un truc
	if items[idx] == EMPTY : return 
	if hovering == holding : return
	# si on hover un truc qu'on est pas en train de deplacer, on affiche la description
	var slot = get_slot(idx)
	hint.position = slot.position + Vector2(slot.size.x + 2, 2)
	hint.display(items[idx]) # voir res://inventory/hover_hint.gd

func has(item: InvItem, quantity: int) -> bool :
	# regarde si l'inventaire contient bien une quantitee donnee d'un item,
	# sert pour la cuisine (dans update_stock() de res://inventory/recipe_display.gd)
	for i in range(len(items)) : # cherche un slot qui contient l'item, et si on trouve le slot on regarde la quantitee
		if items[i] != item : continue
		return item_quantities[i] >= quantity
	return false

func drop(item: InvItem, quantity:int) :
	# enleve une quantitee d'item de l'inventaire (pour la cuisine, et les consommables)
	# utlise par cook() dans res://inventory/recipe_display.gd
	# et par l'inventaire (quand on gere les clicks dans process)
	for i in range(len(items)) :
		if items[i] != item : continue
		item_quantities[i] = max(0, item_quantities[i] - quantity) # pour pas finir en negatif
		if item_quantities[i] == 0 :
			items[i] = EMPTY # conversion en empty si plus d'items
		break
	update_display()


func update_display() :
	# mets a jour visuellement les slots
	# appelle la fonction updtate_display de res://inventory/inventory_slot.gd
	slot_left.update_display(items[0], item_quantities[0])
	slot_right.update_display(items[1], item_quantities[1])
	
	for i in range(2, len(items)) : # pour les slots normaux
		self.get_child(i-2).update_display(items[i], item_quantities[i])
	

func blink_color_mob(blink_time, blink_color, duration):
	var tween = get_tree().create_tween()
	tween.tween_interval(blink_time)
	tween.tween_callback(mob_combat_texture.set_modulate.bind(blink_color))
	tween.tween_interval(duration) 
	tween.tween_callback(mob_combat_texture.set_modulate.bind(Color.WHITE))
