extends ColorRect

const CLICKED_ANIM = 0.1

var mouse_pos: Vector2 = Vector2(0, 0)

@export var hovered_color: Color
@export var base_color: Color

var hovered = false
var state_whitelist = [State.EXPLORING, State.INVENTORY, State.RECIPE_MENU, State.COOKING]

signal clicked

func _ready() -> void:
	get_tree().get_first_node_in_group("canvas").mouse_moved.connect(mouse_moved)
	self.color = base_color

func _process(delta: float) -> void:
	if not State.current in state_whitelist : return
	if Input.is_action_just_pressed("click") and hovered :
		clicked.emit()
		self.color = base_color
		var tween = get_tree().create_tween()
		tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_interval(CLICKED_ANIM)
		tween.tween_callback(update_color)

func mouse_moved(pos: Vector2i) :
	if not State.current in state_whitelist : return
	var new_hovered = not (pos.x < self.position.x or pos.x > self.position.x + self.size.x or pos.y < self.position.y or pos.y > self.position.y + self.size.y)
	if new_hovered != hovered :
		hovered = new_hovered
		update_color()

func update_color() :
	if hovered :
		self.color = hovered_color
	else :
		self.color = base_color
