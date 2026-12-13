extends GridContainer

const EMPTY = preload("res://inventory/items/empty.tres")
const SLOT = preload("res://inventory/inventory_slot.tscn")
const N_SLOTS = 4*9

var items: Array[InvItem] = []
var item_quantities: Array[int] = []

@onready var log = get_tree().get_first_node_in_group("log")

func _ready() -> void:
	for i in range(N_SLOTS) :
		self.add_child(SLOT.instantiate())
		items.append(EMPTY)
		item_quantities.append(0)
	update_display()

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
