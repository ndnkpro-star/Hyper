# reglages_qualite.gd
# Section « Qualité de l'image » de l'onglet Options du menu Pause (étape 445, idée 11 du
# 22/12/2026) : trois boutons, Économe / Normale / Belle. Construite en code, comme la section
# Image. Le choix est gardé par l'autoload Options et se voit tout de suite derrière le menu.
extends VBoxContainer

const NOMS: Array[String] = ["Économe", "Normale", "Belle"]
const EXPLICATIONS: Array[String] = [
	"Le jeu le plus fluide : sans les grands décors, et une image 3D un peu moins fine. À choisir"
	+ " si le jeu rame ou si le téléphone chauffe.",
	"Tout le décor des mondes. Le meilleur équilibre.",
	"Encore plus de détails, et des bords plus lisses. Prend beaucoup plus de mémoire : à éviter"
	+ " si l'image du jeu s'est déjà coupée.",
]

var boutons: Array[Button] = []
var explication := Label.new()


func _ready() -> void:
	var titre := Label.new()
	titre.text = "Qualité de l'image"
	titre.theme_type_variation = &"Section"
	add_child(titre)
	var ligne := HBoxContainer.new()
	ligne.add_theme_constant_override("separation", 8)
	add_child(ligne)
	# Un groupe de boutons : un seul reste enfoncé à la fois.
	var groupe := ButtonGroup.new()
	for niveau in NOMS.size():
		var bouton := Button.new()
		bouton.text = NOMS[niveau]
		bouton.toggle_mode = true
		bouton.button_group = groupe
		bouton.theme_type_variation = &"SousOnglet"
		bouton.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bouton.custom_minimum_size.y = 44.0
		bouton.pressed.connect(Options.definir_qualite.bind(niveau))
		ligne.add_child(bouton)
		boutons.append(bouton)
	explication.theme_type_variation = &"Explication"
	explication.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(explication)
	Options.qualite_changee.connect(_afficher)
	_afficher()


func _afficher() -> void:
	for niveau in boutons.size():
		boutons[niveau].set_pressed_no_signal(niveau == Options.qualite)
	explication.text = EXPLICATIONS[Options.qualite]
