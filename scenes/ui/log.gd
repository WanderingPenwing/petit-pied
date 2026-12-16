extends Label

## GERES L'AFFICHAGE D'INFOS DANS LA ZONE DE TEXTE DEDIEE

const MAX_LINES = 4

var lines: Array[String] = []

func _ready() -> void:
	add("game started")


func add(line: String) :
	"""
	ajoute une ligne au log
	pour y avoir acces dans un script, tu peux recuperer le noeud log comme ceci
	@onready var log = get_tree().get_first_node_in_group("log")
	et puis
	log.add("message")
	"""
	
	if len(lines) > 0 and line in lines[-1] : # on regarde si c'est une ligne dupliquee pour afficher "x3"
		if line == lines[-1] :
			lines[-1] = line + " x2"
		else :
			lines[-1] = line + " x" + str(int(lines[-1][-2]+lines[-1][-1])+1)
	else : # si la ligne est nouvelle on l'ajoute juste
		lines.append(line)
		if len(lines) > 4 :
			lines.pop_front()
	
	# on met a jour le texte
	self.text = ""
	for l in lines :
		self.text += l + "\n"
	
