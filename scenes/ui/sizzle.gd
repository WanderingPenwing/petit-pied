extends TextureRect

var sequence: Array[float] = []

signal finished(float)

func set_sequence(sequence: String) :
	#self.show()
	finished.emit(1)
