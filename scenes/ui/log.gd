extends Label

const MAX_LINES = 4

var lines: Array[String] = []

func _ready() -> void:
	add("game started")

func add(line: String) :
	lines.append(line)
	if len(lines) > 4 :
		lines.pop_front()
	self.text = ""
	for l in lines :
		self.text += l + "\n"
	
