extends GridContainer

const EFFECT_SLOT = preload("res://scenes/ui/effect.tscn")
const TEXTURES = {
	"Poison" : preload("res://assets/ui/effects/poison.png"),
	"Burning" : preload("res://assets/ui/effects/burning.png"),
	"Strong" : preload("res://assets/ui/effects/strong.png"),
	"Weak" : preload("res://assets/ui/effects/weak.png"),
	"Quick" : preload("res://assets/ui/effects/quick.png"),
	"Seasoned" : preload("res://assets/ui/effects/seasoned.png"),
	"Tenderised" : preload("res://assets/ui/effects/tenderised.png")
}
const NUMBERS = [
	preload("res://assets/ui/effects/1.png"),
	preload("res://assets/ui/effects/1.png"),
	preload("res://assets/ui/effects/2.png"),
	preload("res://assets/ui/effects/3.png"),
	preload("res://assets/ui/effects/4.png"),
	preload("res://assets/ui/effects/5.png"),
	preload("res://assets/ui/effects/combat.png"),
]

func _ready() -> void:
	clear()

func clear() :
	for child in get_children() :
		child.queue_free()

func update_effects_list(effects: Array[String], effect_timers: Array[float]) :
	clear()
	
	for i in range(len(effects)) :
		var slot = EFFECT_SLOT.instantiate()
		slot.get_child(1).texture = TEXTURES[effects[i]]
		slot.get_child(2).texture = NUMBERS[min(6, int(effect_timers[i]))]
		self.add_child(slot)
