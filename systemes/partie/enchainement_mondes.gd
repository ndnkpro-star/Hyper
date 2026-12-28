# enchainement_mondes.gd
# QUEL MONDE APRÈS CELUI-CI ? (étape 576, demande du 28/12/2026) Une partie traverse toujours
# 4 mondes : les Ruines, le Glacier, la Crypte (ou son jumeau, l'Échiquier) et le Volcan ; le 4e
# fini, la partie est terminée. Deux exploits changent le monde SUIVANT (il prend la place de celui
# qui était prévu) :
# - le boss du 2e monde vaincu en moins de « temps_boss_pour_l_horlogerie » secondes : le 3e monde
#   est l'Horlogerie ;
# - assez de salles parfaites dans la partie (« salles_parfaites_pour_le_cirque ») : le prochain
#   monde est le Cirque des cauchemars ;
# - les deux en même temps : l'Horlogerie d'abord, puis le Cirque ;
# - le Cirque en 3e : le 4e est le Lac noir (dès que ce monde existera ; d'ici là, le Volcan).
# Ce nœud, enfant de la partie, tient aussi le CHRONO du boss : le temps où le héros peut bouger
# et où le boss est là (ni les pauses, ni son entrée en scène, ni sa colère).
# Jamais en coop, ni pendant une visite : ces mondes à part n'y sont pas prêts.
class_name EnchainementMondes
extends Node

const HORLOGERIE: String = "res://donnees/mondes/horlogerie.tres"
const CIRQUE: String = "res://donnees/mondes/cirque.tres"
const LAC_NOIR: String = "res://donnees/mondes/lac_noir.tres"
## La place du monde que le boss rapide ouvre (0 = le premier monde).
const PLACE_HORLOGERIE: int = 2
const COULEUR_PASSAGE: Color = Color(0.85, 0.65, 1.0)
## Le temps (s) de lire « Salle parfaite ! » avant la suite.
const DUREE_ANNONCE: float = 2.5

var partie: DeroulementPartie = null
## Le temps (s) passé contre le boss de la salle en cours.
var chrono: float = 0.0
# Les mondes à part chargés d'avance (en entrant chez un boss, derrière l'écran noir), par chemin :
# à la mort du boss, le jeu ne se fige pas pour les lire.
var charges: Dictionary = {}


# Un monde a parfois un JUMEAU (étape 528 : l'Échiquier, celui de la Crypte) : à chaque partie, on
# tire lequel des deux on va traverser. Appelé au début d'une partie, sauf en coop (l'Échiquier n'y
# est pas prêt) et pendant les essais de GitHub (ils passent toujours par les mêmes mondes).
func tirer_les_jumeaux() -> void:
	# (Une nouvelle liste : celle de la scène ne doit pas changer.)
	var liste: Array[Monde] = []
	for un_monde in partie.mondes:
		var tire: Monde = null
		if not un_monde.jumeau.is_empty() and partie.hasard.randf() < 0.5:
			tire = load(un_monde.jumeau) as Monde
		liste.append(tire if tire != null else un_monde)
	partie.mondes = liste


## Le héros entre chez un boss : le chrono repart de zéro, et les mondes qui peuvent s'ouvrir à sa
## mort sont chargés (en comptant cette salle parmi les parfaites).
func entrer_chez_le_boss() -> void:
	chrono = 0.0
	charges.clear()
	if not _actif() or partie.index_monde >= partie.mondes.size() - 1:
		return
	if partie.index_monde + 1 == PLACE_HORLOGERIE:
		_charger(HORLOGERIE)
	if partie.salles_parfaites.total + 1 >= partie.salles_parfaites_pour_le_cirque:
		_charger(CIRQUE)
	if _est_le_cirque(partie.monde) and partie.index_monde == PLACE_HORLOGERIE:
		_charger(LAC_NOIR)


func _physics_process(delta: float) -> void:
	var salle := partie.salle_actuelle
	if partie.monde == null or salle == null or partie.type_actuel != partie.monde.type_boss \
			or salle.est_terminee or partie.joueur == null or not partie.joueur.can_process():
		return
	if get_tree().get_first_node_in_group(CombatJoueur.GROUPE_CIBLES) != null:
		chrono += delta


## Une salle parfaite de plus : le passage vers le Cirque vient-il de s'ouvrir ?
func annoncer_les_salles_parfaites() -> void:
	if partie.salles_parfaites.total != partie.salles_parfaites_pour_le_cirque or not _actif() \
			or partie.index_monde >= partie.mondes.size() - 1:
		return
	var quand := "s'ouvre !" if partie.type_actuel == partie.monde.type_boss \
		else "s'ouvrira après le boss..."
	partie.hud.annoncer("%d salles parfaites !\nLe Cirque des cauchemars %s"
		% [partie.salles_parfaites.total, quand], COULEUR_PASSAGE)


## Le boss du monde est vaincu : les mondes gagnés prennent la place des suivants. (Salle parfaite :
## on laisse d'abord lire cette annonce-là.)
func choisir_la_suite(salle_parfaite: bool) -> void:
	if not _actif():
		return
	var place := partie.index_monde + 1
	if place == PLACE_HORLOGERIE and place < partie.mondes.size():
		var limite := partie.temps_boss_pour_l_horlogerie
		if chrono <= limite:
			_annoncer("Boss vaincu en %s !\nL'Horlogerie s'ouvre..." % _duree(chrono),
				salle_parfaite)
			_mettre(HORLOGERIE, place)
			place += 1
		else:
			_annoncer("Boss vaincu en %s\n(un passage s'ouvre en moins de %s)"
				% [_duree(chrono), _duree(limite)], salle_parfaite)
	if partie.salles_parfaites.total >= partie.salles_parfaites_pour_le_cirque:
		_mettre(CIRQUE, place)
	if partie.mondes.size() == 4 and _est_le_cirque(partie.mondes[PLACE_HORLOGERIE]):
		_mettre(LAC_NOIR, 3)
	charges.clear()


## Le Cirque est-il le dernier monde de la partie ? (son écran de fin a un autre titre)
func finit_au_cirque() -> bool:
	return _est_le_cirque(partie.monde)


## Le compte des salles parfaites et le défi du boss, pour le menu Pause.
func texte_des_defis() -> String:
	if not _actif() or partie.index_monde >= partie.mondes.size() - 1:
		return ""
	var texte := "\nSalles parfaites : %d / %d" \
		% [partie.salles_parfaites.total, partie.salles_parfaites_pour_le_cirque]
	if partie.index_monde + 1 == PLACE_HORLOGERIE:
		texte += "\nBats le boss en moins de %s : un passage s'ouvre." \
			% _duree(partie.temps_boss_pour_l_horlogerie)
	return texte


func _annoncer(texte: String, plus_tard: bool) -> void:
	if plus_tard:
		await get_tree().create_timer(DUREE_ANNONCE, false).timeout
	partie.hud.annoncer(texte, COULEUR_PASSAGE)


func _actif() -> bool:
	return not partie.en_visite and not Reseau.en_coop()


func _est_le_cirque(monde: Monde) -> bool:
	return monde != null and monde.resource_path == CIRQUE


# Met ce monde à cette place de la partie, s'il existe et n'y est pas déjà.
func _mettre(chemin: String, place: int) -> void:
	if place >= partie.mondes.size():
		return
	for un_monde in partie.mondes:
		if un_monde.resource_path == chemin:
			return
	var nouveau := _charger(chemin)
	if nouveau == null:
		return
	# On travaille sur une COPIE de la liste : l'originale sert aussi aux parties suivantes.
	var liste: Array[Monde] = []
	liste.assign(partie.mondes)
	liste[place] = nouveau
	partie.mondes = liste


func _charger(chemin: String) -> Monde:
	if not charges.has(chemin):
		charges[chemin] = load(chemin) as Monde if ResourceLoader.exists(chemin) else null
	return charges[chemin] as Monde


# 75 → « 1 min 15 s » ; 48 → « 48 s ».
func _duree(secondes: float) -> String:
	var total := floori(secondes)
	return "%d s" % total if total < 60 else "%d min %02d s" % [total / 60, total % 60]
