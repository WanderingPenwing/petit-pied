extends GridContainer

const EMPTY = preload("res://inventory/items/empty.tres")
const SLOT = preload("res://inventory/inventory_slot.tscn")
const N_SLOTS = 4*9

var items: Array[InvItem] = [preload("res://inventory/items/knife.tres"), preload("res://inventory/items/fork.tres"), preload("res://inventory/items/mallet.tres")]
var item_quantities: Array[int] = [1, 1, 1]

var holding: int = -1
var hovering: int = -1

@export var slot_left: TextureRect
@export var slot_right: TextureRect

@onready var log = get_tree().get_first_node_in_group("log")
@onready var hint = get_tree().get_first_node_in_group("hint")
@onready var mouse_slot = get_tree().get_first_node_in_group("mouse_slot")
@onready var canvas = get_tree().get_first_node_in_group("canvas")
@onready var player_effect_component = get_tree().get_first_node_in_group("player_effect_component")


func _ready() -> void:
	self.add_child(SLOT.instantiate())
	for i in range(N_SLOTS-1) :
		self.add_child(SLOT.instantiate())
		items.append(EMPTY)
		item_quantities.append(0)
	update_display()
	get_tree().get_first_node_in_group("canvas").mouse_moved.connect(mouse_moved)

func get_slot(index: int) :
	if index > 1 :
		return get_child(index-2)
	elif index == 0 :
		return slot_left
	else :
		return slot_right

func _process(delta: float) -> void:
	if State.current != State.INVENTORY : return
	if holding == -1 and hovering != -1:
		if Input.is_action_just_pressed("click") :
			holding = hovering
			get_slot(holding).update_display(EMPTY, 0)
			mouse_slot.update_display(items[holding], item_quantities[holding])
		if Input.is_action_just_pressed("right_click") and items[hovering].consumed_effect != 0 :
			log.add("Ate " + items[hovering].name)
			if items[hovering].use(get_tree().get_first_node_in_group("ennemy_effect_component"), player_effect_component) :
				drop(items[hovering], 1)
	elif holding != -1 :
		mouse_slot.position = Vector2(canvas.mouse_pos) - Vector2(12, 12)
		if Input.is_action_just_pressed("click") :
			if hovering == -1 or (hovering < 2 and not items[holding].weapon) :
				get_slot(holding).update_display(items[holding], item_quantities[holding])
			else :
				var item_held = items[holding]
				var quantity_held = item_quantities[holding]
				items[holding] = items[hovering]
				item_quantities[holding] = item_quantities[hovering]
				items[hovering] = item_held
				item_quantities[hovering] = quantity_held
				update_display()
			holding = -1
			mouse_slot.position = Vector2(-200, 0)

func pickup(item: Resource, quantity: int) :
	log.add("Picked up "+str(quantity) + " " + item.name)
	for i in range(len(items)) :
		if items[i] == item :
			item_quantities[i] += quantity
			update_display()
			return
	for i in range(len(items)) :
		if items[i] == EMPTY :
			items[i] = item
			item_quantities[i] = quantity
			update_display()
			return

func update_display() :
	slot_left.update_display(items[0], item_quantities[0])
	slot_right.update_display(items[1], item_quantities[1])
	for i in range(2, len(items)) :
		self.get_child(i-2).update_display(items[i], item_quantities[i])
	

func mouse_moved(pos: Vector2i) :
	hint.position = Vector2(-200, 0)
	hovering = -1
	if State.current != State.INVENTORY : return
	if pos.x > 220 or pos.y > 200 :
		return
	var idx = round(pos.x*9/220) + round(pos.y/24)*9
	if idx > N_SLOTS :
		if pos.x > slot_left.global_position.x and pos.x < slot_left.global_position.x + slot_left.size.x and pos.y > slot_left.global_position.y and pos.y < slot_left.global_position.y + slot_left.size.y :
			idx = 0
		elif pos.x > slot_right.global_position.x and pos.x < slot_right.global_position.x + slot_right.size.x and pos.y > slot_right.global_position.y and pos.y < slot_right.global_position.y + slot_right.size.y :
			idx = 1
	else :
		idx += 2
	if idx >= len(items) or idx < 0 : return
	hovering = idx
	if items[idx] == EMPTY : return
	if hovering == holding : return
	var slot = get_slot(idx)
	hint.position = slot.position + Vector2(slot.size.x + 2, 2)
	hint.get_child(0).get_child(0).text = items[idx].name + "\n\n" + items[idx].get_description()

func has(item: InvItem, quantity: int) -> bool :
	for i in range(len(items)) :
		if items[i] != item : continue
		return item_quantities[i] >= quantity
	return false

func drop(item: InvItem, quantity:int) :
	for i in range(len(items)) :
		if items[i] != item : continue
		item_quantities[i] = max(0, item_quantities[i] - quantity)
		if item_quantities[i] == 0 :
			items[i] = EMPTY
		break
	update_display()
