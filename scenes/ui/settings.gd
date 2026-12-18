extends ColorRect

var volume: Dictionary[String, int] = {"Master": 50, "Music": 50, "Sfx": 50}
var bus_index: Dictionary[String, int] = {"Master": 0, "Music": 2, "Sfx": 1}
@export var volume_display: Dictionary[String, Node]
@export var toggle_anim_label: Node

func  _ready() -> void:
	update_sound()

func update_sound() :
	for bus in volume :
		volume[bus] = min(100, max(0, volume[bus]))
		volume_display[bus].text = str(volume[bus])
		AudioServer.set_bus_volume_linear(bus_index[bus], float(volume[bus])/100)


func _on_global_volume_increase_clicked() -> void:
	volume["Master"] += 5
	update_sound()

func _on_global_volume_decrease_clicked() -> void:
	volume["Master"] -= 5
	update_sound()


func _on_music_volume_decrease_clicked() -> void:
	volume["Music"] -= 5
	update_sound()


func _on_music_volume_increase_clicked() -> void:
	volume["Music"] += 5
	update_sound()


func _on_sfx_volume_decrease_clicked() -> void:
	volume["Sfx"] -= 5
	update_sound()


func _on_sfx_volume_increase_clicked() -> void:
	volume["Sfx"] += 5
	update_sound()


func _on_toggle_moving_anim_clicked() -> void:
	State.moving_animation = not State.moving_animation
	if State.moving_animation :
		toggle_anim_label.text = "ON"
	else :
		toggle_anim_label.text = "OFF"
