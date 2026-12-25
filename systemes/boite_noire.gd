# boite_noire.gd
# LA BOÎTE NOIRE (étape 550), seulement sur la version web. Comme dans un avion : le jeu dit à la
# page, quatre fois par seconde, ce qui vient de se passer (le coup du héros, les effets, les tirs
# et les ennemis qui arrivent ou s'en vont). La page (outils/web/gardien.html) n'en garde que les
# dernières secondes : si l'image se coupe, son rapport dit ce qui se passait juste avant.
# Créée par Jeu au lancement. Elle ne change rien au jeu.
class_name BoiteNoire
extends Node

## On écrit au plus une ligne tous les tant de secondes (un appel à la page coûte un peu).
const INTERVALLE: float = 0.25

# Ce qui est arrivé (+) ou parti (-) depuis la dernière ligne : nom -> combien.
var arrives: Dictionary = {}
var partis: Dictionary = {}
var coups: PackedStringArray = PackedStringArray()
var attente: float = 0.0
# Le jeu était-il arrêté (un dialogue, un écran de choix, le menu Pause) ?
var en_pause: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(_quand_arrive)
	get_tree().node_removed.connect(_quand_part)


func _process(delta: float) -> void:
	attente -= delta
	if get_tree().paused != en_pause:
		en_pause = get_tree().paused
		PageWeb.noter_evenement("PAUSE" if en_pause else "REPRISE")
	if attente > 0.0 or (arrives.is_empty() and partis.is_empty() and coups.is_empty()):
		return
	attente = INTERVALLE
	var morceaux := PackedStringArray()
	if not coups.is_empty():
		morceaux.append("COUP " + ", ".join(coups))
	for liste: Array in [["+", arrives], ["-", partis]]:
		var noms := PackedStringArray()
		for nom: String in liste[1]:
			var combien := int((liste[1] as Dictionary)[nom])
			noms.append(nom if combien == 1 else "%s×%d" % [nom, combien])
		if not noms.is_empty():
			morceaux.append(str(liste[0]) + " ".join(noms))
	coups.clear()
	arrives.clear()
	partis.clear()
	PageWeb.noter_evenement(" ".join(morceaux))


func _quand_arrive(noeud: Node) -> void:
	_compter(noeud, arrives)
	if noeud is CombatJoueur:
		(noeud as CombatJoueur).attaque_lancee.connect(_quand_attaque)


func _quand_part(noeud: Node) -> void:
	_compter(noeud, partis)


# Seulement les objets 3D qui ont un script à nous : les effets, les tirs, les ennemis...
func _compter(noeud: Node, liste: Dictionary) -> void:
	if not noeud is Node3D:
		return
	var script := noeud.get_script() as Script
	if script == null:
		return
	# La scène dit mieux ce que c'est (« impact_feu ») ; sinon, le script (« lame_harpon »).
	var chemin := noeud.scene_file_path if not noeud.scene_file_path.is_empty() \
		else script.resource_path
	var nom := chemin.get_file().get_basename()
	liste[nom] = int(liste.get(nom, 0)) + 1


func _quand_attaque(attaque: Attaque) -> void:
	var elements := PackedStringArray()
	for element in attaque.elements:
		elements.append(element.nom)
	coups.append(attaque.nom + ("" if elements.is_empty() else " (%s)" % " ".join(elements)))
