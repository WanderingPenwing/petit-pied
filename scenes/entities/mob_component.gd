extends Area3D

@export var stats: MobStats
@onready var log = get_tree().get_first_node_in_group("log")
@onready var ui = get_tree().get_first_node_in_group("ui")
@onready var inventory = get_tree().get_first_node_in_group("inventory")

var in_combat: bool = false
var health = 0

func _ready() :
	ui.left_attack.connect(left_attack)
	ui.right_attack.connect(right_attack)
	health = stats.health

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") :
		log.add("It's dinner time !")
		in_combat = true
		ui.start_combat_anim(stats.base_texture)
		get_parent().hide()

func left_attack() :
	if not in_combat : return
	log.add(inventory.items[0].name + " attack !")
	remove_health(1)

func right_attack() :
	if not in_combat : return
	log.add(inventory.items[1].name + " attack !")
	remove_health(1)

func remove_health(hit:int) :
	health -= hit
	if health <= 0 :
		log.add(stats.name + " defeated !")
		inventory.pickup(stats.dropped_item, stats.dropped_quantity)
		self.queue_free()
		ui.end_combat_anim()
