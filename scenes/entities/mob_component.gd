extends Area3D

@export var stats: MobStats
@onready var log = get_tree().get_first_node_in_group("log")
@onready var ui = get_tree().get_first_node_in_group("ui")
@onready var inventory = get_tree().get_first_node_in_group("inventory")

const ATTACK_HINTS: Array[String] = [", it is not very effective...", "", ", it is very effective !"]
var in_combat: bool = false
var health: float = 0

func _ready() :
	ui.left_attack.connect(left_attack)
	ui.right_attack.connect(right_attack)
	health = float(stats.health)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") :
		log.add("It's dinner time !")
		in_combat = true
		ui.start_combat_anim(stats.base_texture)
		get_parent().hide()

func compute_resistance(item:InvItem) :
	if item.name == "Knife" :
		return stats.cutting
	elif item.name == "Mallet" :
		return stats.blunting
	else : 
		return stats.piercing

func left_attack() :
	if not in_combat : return
	var resistance = compute_resistance(inventory.items[0])
	log.add(inventory.items[0].name + " attack" + ATTACK_HINTS[resistance])
	remove_health(2**(resistance -1))
	if health > 0 :
		mob_attack()

func right_attack() :
	if not in_combat : return
	var resistance = compute_resistance(inventory.items[1])
	log.add(inventory.items[1].name + " attack" + ATTACK_HINTS[resistance])
	remove_health(2**(resistance -1))
	if health > 0 :
		mob_attack()

func mob_attack() :
	State.current = State.COMBAT_MOB_TURN
	ui.mob_attack(stats.base_texture, stats.attack_texture)
	var tween = get_tree().create_tween()
	tween.tween_interval(1.2)
	tween.tween_callback(damage_player)
	tween.tween_interval(0.3)
	tween.tween_callback(end_attack)

func damage_player() :
	log.add(stats.name + " dealt " + str(stats.attack_damage) + " points of damage")
	State.hurt_player(stats.attack_damage)

func end_attack() :
	if State.current == State.DEAD : return
	State.current = State.COMBAT_PLAYER_TURN

func remove_health(hit:int) :
	health -= hit
	if health <= 0 :
		log.add(stats.name + " defeated !")
		inventory.pickup(stats.dropped_item, stats.dropped_quantity)
		self.queue_free()
		ui.end_combat_anim()
