# tirage_vedette.gd
# Les projecteurs du Cirque des cauchemars choisissent une VEDETTE (étape 476, demande du
# 23/12/2026) : toutes les 30 s, un tirage au sort parmi TOUS ceux qui sont là (le héros, ses
# alliés, chaque ennemi), chacun avec la même chance. Les trois projecteurs se mettent alors à le
# suivre, et il fait 30 % de dégâts en plus jusqu'au tirage suivant (statut vedette.tres).
# - Le premier tirage a lieu dès que les premiers ennemis sont là.
# - La vedette est vaincue ? Les projecteurs se promènent, sans bonus pour personne, jusqu'au
#   tirage suivant : il vient toujours à son heure.
# - Personne à combattre : pas de tirage.
# - Un boss peut IMPOSER la vedette : le Marché noir laisse la lumière au héros, puis la prend pour
#   lui quand il s'énerve (MarcheNoirBoss.vedette_des_projecteurs).
# Un seul nœud par salle, posé par RegleProjecteurs avec les projecteurs qu'il commande.
class_name TirageVedette
extends Node

const GROUPE: StringName = &"tirage_vedette"
const VEDETTE: Statut = preload("res://donnees/statuts/vedette.tres")
## Les ennemis arrivent : le tirage attend ce temps (s), pour que toute la vague soit là.
const ATTENTE_ENNEMIS: float = 1.0
## On vérifie tout ça tant de fois par seconde (en s entre deux fois).
const INTERVALLE: float = 0.2

var projecteurs: Array[Projecteur] = []
## Le temps (s) entre deux tirages : la vedette garde la lumière tout ce temps.
var duree: float = 30.0
var hasard := RandomNumberGenerator.new()
# Celui que les projecteurs suivent (null = personne), et combien de temps encore.
var vedette: Node3D = null
var temps_restant: float = 0.0
var avant_tirage: float = ATTENTE_ENNEMIS
var avant_controle: float = 0.0


func _ready() -> void:
	add_to_group(GROUPE)


# La salle disparaît : le héros ne garde pas son bonus dans la suivante.
func _exit_tree() -> void:
	_eteindre()


func _physics_process(delta: float) -> void:
	temps_restant -= delta
	avant_tirage -= delta
	avant_controle -= delta
	if avant_controle > 0.0:
		return
	avant_controle = INTERVALLE
	if get_tree().get_nodes_in_group(&"ennemis").is_empty():
		avant_tirage = maxf(avant_tirage, ATTENTE_ENNEMIS)
	var imposee := _vedette_imposee()
	if imposee != null:
		_garder(imposee)
	elif avant_tirage <= 0.0:
		tirer()
	elif not _est_la(vedette) or temps_restant <= 0.0:
		_eteindre()
	_poser_le_bonus()


## Tire une nouvelle vedette au sort, tout de suite.
func tirer() -> void:
	avant_tirage = duree
	var liste := entites()
	if liste.is_empty():
		_eteindre()
	else:
		_designer(liste[hasard.randi_range(0, liste.size() - 1)])


## Tous ceux qui peuvent être tirés au sort : le héros, ses alliés debout, chaque ennemi.
func entites() -> Array[Node3D]:
	var liste: Array[Node3D] = []
	for groupe: StringName in [Ennemi.GROUPE_CIBLES, Ennemi.GROUPE_ALLIES, &"ennemis"]:
		for noeud in get_tree().get_nodes_in_group(groupe):
			var corps := noeud as Node3D
			if corps != null and corps.get(&"statuts") is Statuts and _est_la(corps) \
				and not corps in liste:
				liste.append(corps)
	return liste


## Tous les projecteurs se tournent vers lui à l'instant, même si le jeu est figé (la cinématique
## de colère du Marché noir : il leur arrache la lumière).
func braquer(corps: Node3D) -> void:
	_garder(corps)
	for projecteur in projecteurs:
		projecteur.bouger_en_pause()


# La vedette que le boss de la salle impose, ou null.
func _vedette_imposee() -> Node3D:
	for noeud in get_tree().get_nodes_in_group(BarreBoss.GROUPE):
		if noeud.has_method(&"vedette_des_projecteurs") and _est_la(noeud):
			var choisie := noeud.call(&"vedette_des_projecteurs") as Node3D
			return choisie if _est_la(choisie) else null
	return null


# Encore debout ? Un ennemi vaincu, un allié K.O. ou un héros mort quittent leur groupe.
# (Variant : la vedette peut avoir disparu du jeu entre-temps.)
func _est_la(corps: Variant) -> bool:
	if not is_instance_valid(corps) or (corps as Node).is_queued_for_deletion():
		return false
	var noeud := corps as Node
	return noeud.is_in_group(&"ennemis") or noeud.is_in_group(Ennemi.GROUPE_CIBLES) \
		or noeud.is_in_group(Ennemi.GROUPE_ALLIES)


# Une vedette imposée : la lumière ne la quitte pas.
func _garder(corps: Node3D) -> void:
	if not is_instance_valid(vedette) or corps != vedette:
		_designer(corps)
	temps_restant = duree
	avant_tirage = duree


func _designer(corps: Node3D) -> void:
	_eteindre()
	vedette = corps
	temps_restant = duree
	for i in projecteurs.size():
		projecteurs[i].suivre(corps, TAU * i / projecteurs.size())
	_poser_le_bonus()


# Plus de vedette : les projecteurs se promènent.
func _eteindre() -> void:
	if is_instance_valid(vedette):
		var statuts := vedette.get(&"statuts") as Statuts
		if statuts != null:
			statuts.retirer(VEDETTE.tag)
	vedette = null
	for projecteur in projecteurs:
		if is_instance_valid(projecteur):
			projecteur.suivre(null)


# Le bonus dure ce qu'il reste à la vedette : son carré se vide jusqu'au prochain tirage.
func _poser_le_bonus() -> void:
	if not _est_la(vedette):
		return
	var statuts := vedette.get(&"statuts") as Statuts
	if statuts != null:
		statuts.appliquer(VEDETTE, null, null, 1, maxf(temps_restant, INTERVALLE) - VEDETTE.duree)
