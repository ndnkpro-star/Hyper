# bouton_sur.gd
# Un bouton qui demande « sûr ? » (étape 587) : le 1er toucher change son texte, le 2e, dans les
# 2,5 secondes, agit vraiment. Pour ce qui efface quelque chose (remplacer un set, remettre le
# combo d'origine) sans ouvrir une fenêtre de plus.
# On écoute « confirme », pas « pressed ».
class_name BoutonSur
extends Button

signal confirme

const DELAI: float = 2.5

## Ce qu'il affiche en attendant le 2e toucher.
@export var question: String = "Sûr ?"

var en_attente: bool = false
var _texte_normal: String = ""
var _numero: int = 0


func _init() -> void:
	pressed.connect(_quand_touche)


func _quand_touche() -> void:
	if en_attente:
		_desarmer()
		confirme.emit()
		return
	en_attente = true
	_texte_normal = text
	# (Il garde sa largeur : ses voisins ne bougent pas.)
	custom_minimum_size.x = maxf(custom_minimum_size.x, size.x)
	text = question
	_numero += 1
	var numero := _numero
	await get_tree().create_timer(DELAI, true, false, true).timeout
	if en_attente and numero == _numero:
		_desarmer()


func _desarmer() -> void:
	en_attente = false
	text = _texte_normal
