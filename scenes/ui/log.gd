extends Label

const MAX_LINES = 4

var lines: Array[String] = []

func _ready() -> void:
	add("game started")

func add(line: String) :
	if len(lines) > 0 and line in lines[-1] :
		if line == lines[-1] :
			lines[-1] = line + " x2"
		else :
			lines[-1] = line + " x" + str(int(lines[-1][-2]+lines[-1][-1])+1)
	else :
		lines.append(line)
		if len(lines) > 4 :
			lines.pop_front()
	self.text = ""
	for l in lines :
		self.text += l + "\n"
	
