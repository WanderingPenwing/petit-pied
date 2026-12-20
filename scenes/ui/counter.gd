extends HBoxContainer

const NUMBERS = [
	preload("res://assets/ui/counter/0.png"),
	preload("res://assets/ui/counter/1.png"),
	preload("res://assets/ui/counter/2.png"),
	preload("res://assets/ui/counter/3.png"),
	preload("res://assets/ui/counter/4.png"),
	preload("res://assets/ui/counter/5.png"),
	preload("res://assets/ui/counter/6.png"),
	preload("res://assets/ui/counter/7.png"),
	preload("res://assets/ui/counter/8.png"),
	preload("res://assets/ui/counter/9.png"),
]

@export var initial_value: int = 100

func _ready() -> void:
	set_value(initial_value)

func set_value(value: int) :
	if value < 100 :
		$hundreds.hide()
	else :
		$hundreds.show()
	
	if value < 10 :
		$tens.hide()
	else :
		$tens.show()
		$tens.texture = NUMBERS[(value%100)/10]
	
	$units.texture = NUMBERS[(value%10)]
