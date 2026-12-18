# provocation.gd
# La PROVOCATION de The Loved (étape 403) : les ennemis provoqués ne visent plus que lui, tant
# qu'il provoque (sa variable « provoque » est vraie) et qu'il est debout. Le provocateur est
# noté sur l'ennemi (meta « provoque_par ») ; Ennemi._choisir_cible() demande d'abord ici.
# Ce n'est pas un nœud : juste des fonctions « static ».
# (En coop, les ennemis sont dirigés par le serveur : la provocation n'y change rien pour
# l'instant, voir PEAUFINAGE.)
class_name Provocation
extends RefCounted

const META: StringName = &"provoque_par"


# Provoque les ennemis à moins de « rayon » m de « centre ». Rend ceux qui sont provoqués.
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
		provoques.append(ennemi)
	return provoques


# L'ennemi est-il provoqué (par un provocateur encore debout, qui provoque encore) ?
static func est_provoque(ennemi: Ennemi) -> bool:
	if not ennemi.has_meta(META):
		return false
	var provocateur: Variant = ennemi.get_meta(META)
	if is_instance_valid(provocateur):
		var noeud := provocateur as Node
		if noeud.is_in_group(Ennemi.GROUPE_ALLIES) and bool(noeud.get(&"provoque")):
			return true
	ennemi.remove_meta(META)
	return false


# Celui qui le provoque (à n'appeler qu'après est_provoque()).
static func cible_imposee(ennemi: Ennemi) -> Node3D:
	return ennemi.get_meta(META) as Node3D
