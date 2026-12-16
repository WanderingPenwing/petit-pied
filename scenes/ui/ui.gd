extends Node2D

@onready var player = get_tree().get_first_node_in_group("player")
@onready var inventory = get_tree().get_first_node_in_group("inventory")
@onready var hint = get_tree().get_first_node_in_group("hint")

const KNIFE_TEXTURE = preload("res://assets/ui/hands/Knife.png")
const FORK_TEXTURE = preload("res://assets/ui/hands/Fork.png")
const MALLET_TEXTURE = preload("res://assets/ui/hands/Mallet.png")

signal left_attack
signal right_attack

func _ready() -> void:
	player.moved.connect(player_moved)
	$Intro.show()

func _on_inventory_clicked() -> void:
	$inventory.visible = not $inventory.visible
	if $inventory.visible :
		$recipes.hide()
		if State.current != State.COMBAT_PLAYER_TURN :
			State.current = State.INVENTORY
		else :
			State.current = State.COMBAT_INVENTORY
	else :
		hint.position = Vector2(-200, 0)
		if State.current == State.INVENTORY :
			State.current = State.EXPLORING
		else :
			State.current = State.COMBAT_PLAYER_TURN

func _on_recipe_button_clicked() -> void:
	$recipes.visible = not $recipes.visible
	if $recipes.visible :
		$inventory.hide()
		State.current = State.RECIPE_MENU
		$recipes.update_recipes()
		hint.position = Vector2(-200, 0)
	else :
		State.current = State.EXPLORING

func player_moved(_dir) :
	var tween = get_tree().create_tween()
	tween.tween_property($left_hand, "position:y", 72, player.anim_time/2)
	tween.parallel().tween_property($right_hand, "position:y", 72, player.anim_time/2)
	tween.tween_property($left_hand, "position:y", 87, player.anim_time/2)
	tween.parallel().tween_property($right_hand, "position:y", 87, player.anim_time/2)

func start_combat_anim(mob: Texture) :
	State.current = State.COMBAT_PLAYER_TURN
	$mob_texture.texture = mob
	$mob_texture.show()
	$mob_texture.position = Vector2(2, 0)
	$mob_texture.rotation = 0
	if inventory.items[0].name == "Knife" :
		$left_hand/weapon.texture = KNIFE_TEXTURE
	if inventory.items[0].name == "Mallet" :
		$left_hand/weapon.texture = MALLET_TEXTURE
	if inventory.items[0].name == "Fork" :
		$left_hand/weapon.texture = FORK_TEXTURE
	if inventory.items[1].name == "Knife" :
		$right_hand/weapon.texture = KNIFE_TEXTURE
	if inventory.items[1].name == "Mallet" :
		$right_hand/weapon.texture = MALLET_TEXTURE
	if inventory.items[1].name == "Fork" :
		$right_hand/weapon.texture = FORK_TEXTURE
	var tween = get_tree().create_tween()
	tween.tween_property($left_hand, "position:y", 240, 0.8)
	tween.parallel().tween_property($right_hand, "position:y", 240, 0.8)
	if inventory.items[0].name != "" :
		tween.tween_callback($left_hand/weapon.show)
	if inventory.items[1].name != "" :
		tween.tween_callback($right_hand/weapon.show)
	tween.tween_property($left_hand, "position:y", 72, 0.8)
	tween.parallel().tween_property($right_hand, "position:y", 72, 0.8)
	tween.tween_callback($left_attack_button.show)
	tween.tween_callback($right_attack_button.show)

func end_combat_anim() :
	$left_attack_button.hide()
	$right_attack_button.hide()
	var tween = get_tree().create_tween()
	tween.tween_property($mob_texture, "position", Vector2(20, 100), 0.8)
	tween.parallel().tween_property($mob_texture, "rotation", PI/4, 0.8)
	tween.tween_property($right_hand, "position:y", 240, 0.8)
	tween.parallel().tween_property($left_hand, "position:y", 240, 0.8)
	tween.tween_callback($left_hand/weapon.hide)
	tween.tween_callback($right_hand/weapon.hide)
	tween.tween_callback($mob_texture.hide)
	tween.tween_property($left_hand, "position:y", 72, 0.8)
	tween.parallel().tween_property($right_hand, "position:y", 72, 0.8)
	tween.tween_callback(end_combat_state)

func end_combat_state() :
	State.current = State.EXPLORING

func mob_attack(base_texture: Texture, attack_texture: Texture) :
	var tween = get_tree().create_tween()
	tween.tween_interval(0.8)
	tween.tween_property($mob_texture, "position:y", -15, 0.3)
	tween.tween_property($mob_texture, "position:y", 0, 0.1)
	tween.tween_callback(change_mob_texture.bind(attack_texture))
	tween.tween_interval(0.2)
	tween.tween_callback(change_mob_texture.bind(base_texture))

func mob_eat(food_texture: Texture) :
	$mob_texture/food_texture.texture_progress = food_texture
	$mob_texture/food_texture.value = 100
	var tween = get_tree().create_tween()
	tween.tween_interval(0.4)
	tween.tween_callback($mob_texture/food_texture.show)
	tween.tween_interval(0.2)
	for i in range(4) :
		tween.tween_callback($mob_texture/food_texture/particles.restart)
		tween.tween_property($mob_texture/food_texture, "value", 75 - i*25, 0.3)
	tween.tween_interval(0.2)
	tween.tween_callback($mob_texture/food_texture.hide)

func change_mob_texture(img: Texture) :
	$mob_texture.texture = img

func _on_left_attack_clicked() -> void:
	var tween = get_tree().create_tween()
	$left_attack_button.enabled = false
	tween.tween_property($left_hand, "position:x", 80, 0.4)
	tween.parallel().tween_property($left_hand, "rotation", -PI/6, 0.4)
	tween.tween_property($left_hand, "position", Vector2(112, 107), 0.1)
	tween.parallel().tween_property($left_hand, "rotation", PI/6, 0.1)
	tween.tween_callback(left_attack.emit)
	tween.tween_callback($mob_texture/particles.restart)
	tween.tween_property($left_hand, "rotation", 0, 0.2)
	tween.parallel().tween_property($left_hand, "position", Vector2(112, 87), 0.2)
	tween.tween_callback($left_attack_button.enable)


func _on_right_attack_clicked() -> void:
	var tween = get_tree().create_tween()
	$right_attack_button.enabled = false
	tween.tween_property($right_hand, "position:x", 144, 0.4)
	tween.parallel().tween_property($right_hand, "rotation", PI/6, 0.4)
	tween.tween_property($right_hand, "position", Vector2(112, 107), 0.1)
	tween.parallel().tween_property($right_hand, "rotation", -PI/6, 0.1)
	tween.tween_callback(right_attack.emit)
	tween.tween_callback($mob_texture/particles.restart)
	tween.tween_property($right_hand, "rotation", 0, 0.2)
	tween.parallel().tween_property($right_hand, "position", Vector2(112, 87), 0.2)
	tween.tween_callback($right_attack_button.enable)
