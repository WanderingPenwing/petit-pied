extends Node2D

## GERES LES ANIMATIONS DE L'INTERFACE

@onready var log = get_tree().get_first_node_in_group("log")
@onready var player = get_tree().get_first_node_in_group("player")
@onready var inventory = get_tree().get_first_node_in_group("inventory")
@onready var hint = get_tree().get_first_node_in_group("hint")

const KNIFE_TEXTURE = preload("res://assets/ui/hands/Knife.png")
const FORK_TEXTURE = preload("res://assets/ui/hands/Fork.png")
const MALLET_TEXTURE = preload("res://assets/ui/hands/Mallet.png")
const EAT_SOUND = preload("res://assets/sound/mob_munch.wav")
const DASH_SOUND = preload("res://assets/sound/dash.wav")

const WEAPON_TEXTURE = {"Knife": KNIFE_TEXTURE, "Fork": FORK_TEXTURE, "Mallet": MALLET_TEXTURE}

# pour communiquer les attaques aux mobs pendant le combat
signal left_attack
signal right_attack

var last_state = 0

func _ready() -> void:
	player.moved.connect(player_moved) # pour le bobbing
	$Intro2.show() # pour etre sur de l'afficher au debut


func _on_inventory_clicked() -> void:
	# ouvre/ferme l'inventaire
	$inventory.visible = not $inventory.visible
	
	if $inventory.visible :
		# et ferme le menu des recettes si on ouvre l'inventaire
		$recipes.hide()
		$settings.hide()
		
		# si on est en combat on ouvre un inventaire de COMBAT x)  voir res://scenes/state.gd pour la gestion de l'etat du jeu
		if State.current != State.COMBAT_PLAYER_TURN :
			State.current = State.INVENTORY
		else :
			State.current = State.COMBAT_INVENTORY
	else :
		# si on ferme l'inventaire, on reset le menu hover
		hint.position = Vector2(-200, 0)
		
		# si on est en inventaire de COMBAT on revient au combat, voir res://scenes/state.gd pour la gestion de l'etat du jeu
		if State.current == State.INVENTORY :
			State.current = State.EXPLORING
		else :
			State.current = State.COMBAT_PLAYER_TURN


func _on_recipe_button_clicked() -> void:
	#on ouvre/ferme le menu des recettes
	$recipes.visible = not $recipes.visible
	
	if $recipes.visible :
		#si on ouvre le menu des recettes on cache l'inventaire
		$inventory.hide()
		$settings.hide()
		
		State.current = State.RECIPE_MENU	# voir res://scenes/state.gd pour la gestion de l'etat du jeu
		
		$recipes.update_recipes() # mise a jour des recettes (au cas ou)
	else :
		State.current = State.EXPLORING # si on ferme le menu on passe en exploration

func _on_settings_button_clicked() -> void:
	if State.current != State.SETTINGS :
		last_state = State.current
		State.current = State.SETTINGS
		$settings.show()
		$inventory.hide()
		$recipes.hide()
	else :
		State.current = last_state
		$settings.hide()


func player_moved(dir, _rot) :
	# animation de bobbing
	if dir == Vector2i.ZERO : return
	var tween = get_tree().create_tween()
	# monte
	tween.tween_property($left_hand, "position:y", 72, player.anim_time/2)
	tween.parallel().tween_property($right_hand, "position:y", 72, player.anim_time/2)
	# descend
	tween.tween_property($left_hand, "position:y", 87, player.anim_time/2)
	tween.parallel().tween_property($right_hand, "position:y", 87, player.anim_time/2)


func start_combat_anim(mob: Texture) :
	# animation de debut de combat

	# on passe en combat
	State.current = State.COMBAT_PLAYER_TURN # voir res://scenes/state.gd pour la gestion de l'etat du jeu
	
	# on setup le sprite du mob
	$mob_texture.texture = mob
	$mob_texture.show()
	$mob_texture.position = Vector2(2, 0)
	$mob_texture.rotation = 0
	$mob_texture/splatter.hide()
	
	# 0 c'est le slot arme gauche, 1 c'est le slot arme droite
	var hands_weapon = [$left_hand/weapon, $right_hand/weapon]
	var hands_item = [$left_hand/item, $right_hand/item]
	for i in range(2) :
		if inventory.items[i].weapon :
			hands_weapon[i].texture = WEAPON_TEXTURE[inventory.items[i].name]
		else :
			hands_item[i].texture = inventory.items[i].texture
	
	# disparition des mains
	var tween = get_tree().create_tween()
	tween.tween_property($left_hand, "position:y", 240, 0.8)
	tween.parallel().tween_property($right_hand, "position:y", 240, 0.8)
	
	# si des armes dans les slots on les affiches
	if inventory.items[0].weapon :
		tween.tween_callback($left_hand/weapon.show)
	elif inventory.items[0].name != "" :
		tween.tween_callback($left_hand/item.show)
	
	if inventory.items[1].weapon :
		tween.tween_callback($right_hand/weapon.show)
	elif inventory.items[1].name != "" :
		tween.tween_callback($right_hand/item.show)
	
	# apparition bieeen lente des mains
	tween.tween_property($left_hand, "position:y", 72, 0.8)
	tween.parallel().tween_property($right_hand, "position:y", 72, 0.8)
	# on affiche les boutons
	tween.tween_callback($left_attack_button.show)
	tween.tween_callback($right_attack_button.show)

func mob_splatter() :
	# affiche les tache de sang quand le mob est a moins de 50% de sa vie
	$mob_texture/splatter.show()
	$mob_texture/splatter.size = Vector2(120, 120)
	var tween = get_tree().create_tween()
	tween.tween_property($mob_texture/splatter, "size", Vector2(100, 100), 0.2)

func end_combat_anim() :
	# animation de fin de combat
	
	#on cache les boutons
	$left_attack_button.hide()
	$right_attack_button.hide()
	
	var tween = get_tree().create_tween()
	# animation de la mort du mob
	tween.tween_property($mob_texture, "position", Vector2(20, 100), 0.8)
	tween.parallel().tween_property($mob_texture, "rotation", PI/4, 0.8)
	
	# animation des mains qui range les armes
	tween.tween_property($right_hand, "position:y", 240, 0.8)
	tween.parallel().tween_property($left_hand, "position:y", 240, 0.8)
	tween.tween_callback($left_hand/weapon.hide)
	tween.tween_callback($right_hand/weapon.hide)
	tween.tween_callback($mob_texture.hide)
	tween.tween_property($left_hand, "position:y", 72, 0.8)
	tween.parallel().tween_property($right_hand, "position:y", 72, 0.8)
	tween.tween_callback(end_combat_state)

func end_combat_state() :
	# on repasse en exploration
	State.current = State.EXPLORING # voir res://scenes/state.gd pour la gestion de l'etat du jeu


func mob_attack(base_texture: Texture, attack_texture: Texture) :
	# ! attention animation synchronisee avec mob_attack() de res://scenes/entities/mob_component.gd
	# animation de l'attaque d'un mob sur le joueur
	var tween = get_tree().create_tween()
	tween.tween_interval(0.8)
	tween.tween_property($mob_texture, "position:y", -15, 0.3)
	tween.tween_property($mob_texture, "position:y", 0, 0.1)
	tween.tween_callback(change_mob_texture.bind(attack_texture))
	tween.tween_interval(0.2)
	tween.tween_callback(change_mob_texture.bind(base_texture))

func mob_eat(food_texture: Texture) :
	# ! attention animation synchronisee avec mob_attack() de res://scenes/entities/mob_component.gd
	
	# animation du mob qui mange son giga burger
	$mob_texture/food_texture.texture_progress = food_texture
	$mob_texture/food_texture.value = 100
	
	var tween = get_tree().create_tween()
	tween.tween_interval(0.4)
	tween.tween_callback($mob_texture/food_texture.show)
	tween.tween_interval(0.2)
	
	# pour faire 4 etapes de grignotage
	for i in range(4) :
		tween.tween_callback($mob_texture/food_texture/particles.restart)
		tween.tween_callback(SoundsManager.play_sound.bind(EAT_SOUND, "Sfx", true))
		tween.tween_property($mob_texture/food_texture, "value", 75 - i*25, 0.3)
	
	tween.tween_interval(0.2)
	tween.tween_callback($mob_texture/food_texture.hide)

func change_mob_texture(img: Texture) :
	# pour marcher avec les tween
	$mob_texture.texture = img

func _on_left_attack_clicked() -> void:
	# animation de l'attaque de la main gauche
	var tween = get_tree().create_tween()
	$left_attack_button.enabled = false
	tween.tween_property($left_hand, "position:x", 80, 0.4)
	tween.parallel().tween_property($left_hand, "rotation", -PI/6, 0.4)
	tween.tween_property($left_hand, "position", Vector2(112, 107), 0.1)
	tween.parallel().tween_property($left_hand, "rotation", PI/6, 0.1)
	tween.tween_callback(left_attack.emit) # evennt de l'attaque
	tween.tween_callback($mob_texture/particles.restart)
	tween.tween_property($left_hand, "rotation", 0, 0.2)
	tween.parallel().tween_property($left_hand, "position", Vector2(112, 87), 0.2)
	tween.tween_callback($left_attack_button.enable)


func _on_right_attack_clicked() -> void:
	# animation de l'attaque de la main droite
	var tween = get_tree().create_tween()
	$right_attack_button.enabled = false
	tween.tween_property($right_hand, "position:x", 144, 0.4)
	tween.parallel().tween_property($right_hand, "rotation", PI/6, 0.4)
	tween.tween_property($right_hand, "position", Vector2(112, 107), 0.1)
	tween.parallel().tween_property($right_hand, "rotation", -PI/6, 0.1)
	tween.tween_callback(right_attack.emit) # evennt de l'attaque
	tween.tween_callback($mob_texture/particles.restart)
	tween.tween_property($right_hand, "rotation", 0, 0.2)
	tween.parallel().tween_property($right_hand, "position", Vector2(112, 87), 0.2)
	tween.tween_callback($right_attack_button.enable)


func _on_flee_button_clicked() -> void:
	# fuite du joueur
	SoundsManager.play_sound(DASH_SOUND, "Sfx", false, 2)
	
	if not State.current in [State.COMBAT_INVENTORY, State.COMBAT_PLAYER_TURN] :
		# si on est pas en combat, on recule
		player.move_player("ui_down")
		return
	if State.food <= 30 : 
		log.add("Need at least a third of the stamina to flee...")
		return # on verifie que le joueur a assez de stamina
	State.tire(30) # on retire 30 de stamina
	log.add("Player fled combat")
	
	#on cache les boutons
	$left_attack_button.hide()
	$right_attack_button.hide()
	$mob_texture.hide()
	
	# on dit au mob adversaire de se reset
	get_tree().get_first_node_in_group("ennemy").escape_combat()
	
	var tween = get_tree().create_tween()
	# animation on fait revenir le joueur sur sa case
	tween.tween_property(player, "position", player.last_pos, 0.4)
	player.update_2d_pos(player.last_pos - player.position)
	
	# animation des mains qui range les armes
	tween.parallel().tween_property($right_hand, "position:y", 240, 0.4)
	tween.parallel().tween_property($left_hand, "position:y", 240, 0.4)
	tween.tween_callback($left_hand/weapon.hide)
	tween.tween_callback($right_hand/weapon.hide)
	tween.tween_property($left_hand, "position:y", 72, 0.4)
	tween.parallel().tween_property($right_hand, "position:y", 72, 0.4)
	tween.tween_callback(end_combat_state)

func _on_intro_button_clicked() -> void:
	State.finish_intro()
