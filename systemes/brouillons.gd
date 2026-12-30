# brouillons.gd
# LA MÉMOIRE DES SCRIPTS (étape 631), pour que le téléphone ne ferme plus la page du jeu.
# Avant de pouvoir jouer un script, Godot le lit et en fait un « brouillon » : un grand arbre qui
# décrit chaque mot. Il en tire la version qu'il exécute... et devrait jeter le brouillon. Mais nos
# scripts parlent tous les uns des autres (le héros connaît les ennemis, qui connaissent les coups,
# qui connaissent le héros) : chaque brouillon en retient d'autres, et aucun n'est jamais jeté.
#
# Le moteur de la page web (fabriqué par GitHub, outils/moteur/) sait les rendre tous d'un coup :
# free_parsers(). Il faut le faire quand TOUS les scripts sont lus : un script lu plus tard
# devrait relire ceux dont il parle, en pleine partie. On les lit donc tous au lancement, derrière
# la barre de chargement de la page.
# Avec le Godot ordinaire (l'éditeur, un ordinateur), cette fonction n'existe pas : rien ne change.
class_name Brouillons
extends RefCounted

const FONCTION: StringName = &"free_parsers"
const DOSSIERS: Array[String] = [
	"res://acteurs", "res://interface", "res://niveaux", "res://systemes",
]
## Les essais de GitHub : lus seulement quand ils servent.
const DOSSIER_IGNORE: String = "res://systemes/verification"


## Lit tous les scripts du jeu, puis rend leurs brouillons (à faire une fois, au lancement).
static func tout_lire_et_rendre(un_script: GDScript) -> void:
	if not un_script.has_method(FONCTION):
		return
	var debut := Time.get_ticks_msec()
	var nombre := 0
	for dossier in DOSSIERS:
		nombre += _lire(dossier)
	var lus := Time.get_ticks_msec()
	var avant := OS.get_static_memory_usage()
	var rendus := int(un_script.call(FONCTION))
	print("BROUILLONS %d scripts lus en %d ms ; %d brouillons rendus en %d ms : %.0f Mo -> %.0f Mo" % [
		nombre, lus - debut, rendus, Time.get_ticks_msec() - lus, avant / 1048576.0,
		OS.get_static_memory_usage() / 1048576.0])


# Lit les scripts de ce dossier et de ceux qu'il contient. (Dans le jeu publié, les fichiers ont
# d'autres noms : ResourceLoader.list_directory donne les vrais.)
static func _lire(dossier: String) -> int:
	if dossier == DOSSIER_IGNORE:
		return 0
	var nombre := 0
	for nom in ResourceLoader.list_directory(dossier):
		if nom.ends_with("/"):
			nombre += _lire(dossier.path_join(nom.trim_suffix("/")))
		elif nom.get_extension() == "gd":
			load(dossier.path_join(nom))
			nombre += 1
	return nombre
