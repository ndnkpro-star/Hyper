# provocation.gd
# Le CHARME de The Loved (étape 403 ; un charme depuis l'étape 581) : les ennemis charmés ne visent
# plus que lui, avancent deux fois moins vite (statut « Charmé ») et marchent jusqu'à lui, même les
# tireurs, tant qu'il charme (sa variable « provoque » est vraie) et qu'il est debout.
# Le charmeur est noté sur l'ennemi (meta « provoque_par ») ; Ennemi._choisir_cible() et le pas des
# ennemis (Ennemi._physics_process) demandent d'abord ici.
# Un BOSS change de cible et ralentit, mais il garde sa façon de se battre.
# Ce n'est pas un nœud : juste des fonctions « static ».
# (En coop, les ennemis sont dirigés par le serveur : le charme n'y change rien pour l'instant,
# voir PEAUFINAGE.)
class_name Provocation
extends RefCounted

const META: StringName = &"provoque_par"
const STATUT_CHARME: Statut = preload("res://donnees/statuts/charme.tres")
## Arrivé à cette distance (m) de celui qui le charme, l'ennemi se bat de nouveau normalement.
const DISTANCE_COLLE: float = 2.6


# Charme les ennemis à moins de « rayon » m de « centre ». Rend ceux qui sont charmés.
# À rappeler toutes les secondes : le statut ne dure pas plus longtemps que le charmeur.
static func provoquer(provocateur: Node3D, centre: Vector3, rayon: float) -> Array[Ennemi]:
	var provoques: Array[Ennemi] = []
	for noeud in provocateur.get_tree().get_nodes_in_group(&"ennemis"):
		var ennemi := noeud as Ennemi
		if ennemi == null or ennemi.miroir or not ennemi.peut_etre_touche():
			continue
		if ennemi.global_position.distance_to(centre) > rayon:
			continue
		ennemi.set_meta(META, provocateur)
		# Il change de cible tout de suite (sans attendre son prochain choix).
		ennemi.cible = provocateur
		ennemi.statuts.appliquer(STATUT_CHARME, null)
		provoques.append(ennemi)
	return provoques


# L'ennemi est-il charmé (par un charmeur encore debout, qui charme encore) ?
static func est_provoque(ennemi: Ennemi) -> bool:
	if not ennemi.has_meta(META):
		return false
	var provocateur: Variant = ennemi.get_meta(META)
	if is_instance_valid(provocateur):
		var noeud := provocateur as Node
		if noeud.is_in_group(Ennemi.GROUPE_ALLIES) and bool(noeud.get(&"provoque")):
			return true
	ennemi.remove_meta(META)
	ennemi.statuts.retirer(STATUT_CHARME.tag)
	return false


# Celui qui le charme (à n'appeler qu'après est_provoque()).
static func cible_imposee(ennemi: Ennemi) -> Node3D:
	return ennemi.get_meta(META) as Node3D


# Le pas d'un ennemi qui poursuit sa cible (appelé à chaque pas par Ennemi) : charmé et encore loin,
# il ne pense plus à attaquer, il marche vers celui qui le charme ; sinon, il fait comme d'habitude.
static func marche(ennemi: Ennemi, delta: float) -> Vector3:
	if ennemi is Boss or not est_provoque(ennemi) or Camp.attend(ennemi):
		return ennemi._poursuivre(delta)
	var charmeur := cible_imposee(ennemi)
	var ecart := charmeur.global_position - ennemi.global_position
	ecart.y = 0.0
	if ecart.length() <= DISTANCE_COLLE:
		return ennemi._poursuivre(delta)
	ennemi.cible = charmeur
	ennemi._tourner_vers_cible(delta)
	return ennemi.direction_vers(charmeur.global_position, delta) * ennemi.vitesse
