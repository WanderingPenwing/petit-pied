extends GridContainer

const EMPTY = preload("res://inventory/items/empty.tres")
const SLOT = preload("res://inventory/inventory_slot.tscn")
const N_SLOTS = 4*9

var items: Array[InvItem] = []
var item_quantities: Array[int] = []

var holding: int = -1
var hovering: int = -1

@onready var log = get_tree().get_first_node_in_group("log")
@onready var hint = get_tree().get_first_node_in_group("hint")
@onready var mouse_slot = get_tree().get_first_node_in_group("mouse_slot")
@onready var canvas = get_tree().get_first_node_in_group("canvas")

func _ready() -> void:
	for i in range(N_SLOTS) :
		self.add_child(SLOT.instantiate())
		items.append(EMPTY)
		item_quantities.append(0)
	update_display()
	get_tree().get_first_node_in_group("canvas").mouse_moved.connect(mouse_moved)

func _process(delta: float) -> void:
	if State.current != State.INVENTORY : return
	if holding == -1 and hovering != -1:
		if Input.is_action_just_pressed("click") :
			holding = hovering
			get_child(holding).update_display(EMPTY, 0)
			mouse_slot.update_display(items[holding], item_quantities[holding])
	elif holding != -1 :
		mouse_slot.position = Vector2(canvas.mouse_pos) - Vector2(12, 12)
		if Input.is_action_just_pressed("click") :
			if hovering == -1 :
				get_child(holding).update_display(items[holding], item_quantities[holding])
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
	for i in range(len(items)) :
		self.get_child(i).update_display(items[i], item_quantities[i])

func mouse_moved(pos: Vector2i) :
	hint.position = Vector2(-200, 0)
	hovering = -1
	if State.current != State.INVENTORY : return
	if pos.x > 220 or pos.y > 200 :
		return
	var idx = round(pos.x*9/220) + round(pos.y/24)*9
	if idx >= len(items) or idx < 0 : return
	hovering = idx
	if items[idx] == EMPTY : return
	if hovering == holding : return
	hint.position = Vector2((idx%9)*24 + 24, (idx/9)*24)
	hint.get_child(0).get_child(0).text = items[idx].name + "\n\n" + items[idx].description
