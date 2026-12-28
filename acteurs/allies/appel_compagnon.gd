# appel_compagnon.gd
# Le nœud qui fait venir le compagnon d'une carte Ébullition (étape 402), ajouté au joueur par
# AmeliorationCompagnon.appliquer(). Il n'y a qu'UN compagnon à la fois.
# - The Lover vient quand le joueur LANCE SON SORT (signal LanceurSort.sort_lance), ou le relance :
#   avec un sort qui garde le bouton pour lui (Âme sœur, Rouquine, Résurgence...), chaque appui
#   compte aussi (étape 581, signal sort_relance). Avant, il ne pouvait plus revenir.
# - The Loved vient tout de suite, et revient tout seul.
# Mort, le compagnon ne peut pas revenir avant « delai_retour » secondes (30 s).
class_name AppelCompagnon
extends Node

const NOM_NOEUD: String = "AppelCompagnon"

var joueur: Joueur
var reglages: AmeliorationCompagnon
var compagnon: CompagnonAmour = null
# Secondes avant qu'il puisse revenir (après sa mort).
var avant_retour: float = 0.0


# Ajoute l'appel au joueur (ou change ses réglages s'il existe déjà).
static func ajouter(le_joueur: Joueur, ses_reglages: AmeliorationCompagnon) -> void:
	var appel := de(le_joueur)
	if appel != null:
		appel._changer_de_carte(ses_reglages)
		return
	appel = AppelCompagnon.new()
	appel.name = NOM_NOEUD
	appel.reglages = ses_reglages
	le_joueur.add_child(appel)


# L'appel du joueur, ou null s'il n'a pas de carte de compagnon.
static func de(le_joueur: Node) -> AppelCompagnon:
	if not is_instance_valid(le_joueur):
		return null
	return le_joueur.get_node_or_null(NodePath(NOM_NOEUD)) as AppelCompagnon


func _ready() -> void:
	joueur = get_parent() as Joueur
	joueur.lanceur_sort.sort_lance.connect(_quand_sort_lance)
	joueur.lanceur_sort.sort_relance.connect(_quand_sort_relance)
	if not reglages.vient_au_sort():
		_faire_venir.call_deferred()


func _physics_process(delta: float) -> void:
	# Le compagnon vient de mourir : il ne peut pas revenir tout de suite.
	if compagnon != null and (not is_instance_valid(compagnon) or compagnon.est_mort):
		compagnon = null
		avant_retour = reglages.delai_retour
	if compagnon != null or avant_retour <= 0.0:
		return
	avant_retour -= delta
	if avant_retour <= 0.0 and not reglages.vient_au_sort():
		_faire_venir()


# The Lover : chaque lancer du sort l'appelle (s'il n'est pas déjà là et peut revenir).
func _quand_sort_lance(_sort: Sort) -> void:
	if not reglages.vient_au_sort() or compagnon != null:
		return
	if avant_retour > 0.0:
		ChiffreDegats.afficher_texte(joueur, "%s : %d s" % [reglages.nom, ceili(avant_retour)],
			reglages.couleur)
		return
	_faire_venir()


# Un sort déjà en cours est relancé : pareil (sans rappeler l'attente à chaque appui).
func _quand_sort_relance() -> void:
	if avant_retour <= 0.0:
		_quand_sort_lance(null)


# Une autre carte de compagnon. Le même compagnon en mieux (The Loved 2, étape 428) : il garde
# sa place, ses PV et son délai de retour, avec ses nouveaux réglages. Un autre compagnon
# (seulement au bac à sable : The Lover et The Loved sont incompatibles) : l'ancien s'en va, le
# nouveau peut venir tout de suite.
func _changer_de_carte(ses_reglages: AmeliorationCompagnon) -> void:
	if ses_reglages == reglages:
		return
	var meme_compagnon: bool = ses_reglages.get_script() == reglages.get_script()
	reglages = ses_reglages
	if meme_compagnon:
		if compagnon != null and is_instance_valid(compagnon):
			compagnon.reglages = ses_reglages
		return
	if compagnon != null and is_instance_valid(compagnon):
		compagnon.renvoyer()
	compagnon = null
	avant_retour = 0.0
	if not reglages.vient_au_sort():
		_faire_venir.call_deferred()


func _faire_venir() -> void:
	if joueur.est_mort or not joueur.is_inside_tree():
		return
	compagnon = reglages.creer_compagnon()
	if compagnon == null:
		return
	compagnon.joueur = joueur
	compagnon.reglages = reglages
	compagnon.top_level = true
	joueur.add_child(compagnon)
	ChiffreDegats.afficher_texte(joueur, "%s !" % reglages.nom, reglages.couleur)
	CinematiqueCombinaison.declencher(joueur, reglages.scene_arrivee, compagnon)
