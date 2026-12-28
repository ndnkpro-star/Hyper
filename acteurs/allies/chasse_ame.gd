# chasse_ame.gd
# Qui Âme sœur attaque (étape 581, demande du 28/12/2026 : « plus indépendante ») : elle mène son
# propre combat, dans toute la salle, sans s'occuper de l'ennemi qui attaque le héros.
# 1. Un BOSS d'abord (boss, mini-boss, M le Maudit, une des Deux Mains, le corps du Serpent) ;
# 2. sinon l'ennemi le plus proche d'ELLE.
# Tout est « static » : il n'y a rien à garder d'une image à l'autre.
class_name ChasseAme
extends RefCounted

const HAUTEUR_VUE: float = 1.0

# Ses tirs qui traversent les ennemis (une copie par tir de son combo, gardée).
static var _traversants: Dictionary = {}


# L'ennemi qu'elle attaque maintenant (null : il n'y a plus personne).
static func choisir(ame: AmeSoeur) -> Ennemi:
	var meilleure: Ennemi = null
	var meilleure_distance := INF
	var un_boss := false
	for noeud in ame.get_tree().get_nodes_in_group(&"ennemis"):
		var ennemi := noeud as Ennemi
		if not valable(ennemi):
			continue
		var boss := est_un_boss(ennemi)
		if un_boss and not boss:
			continue
		var distance := ame.global_position.distance_to(ennemi.global_position)
		if (boss and not un_boss) or distance < meilleure_distance:
			meilleure = ennemi
			meilleure_distance = distance
			un_boss = boss
	return meilleure


# Elle vise un boss (étape 584) : ses traits traversent les petits ennemis, qui ne peuvent plus lui
# servir de bouclier. (Son orbe explose toujours sur le premier qu'elle touche.)
static func tir_pour(attaque: Attaque, cible: Variant) -> Attaque:
	if attaque.rayon_explosion > 0.0 or not valable(cible) or not est_un_boss(cible as Ennemi):
		return attaque
	if not _traversants.has(attaque):
		var copie := attaque.copier()
		copie.perforant = true
		_traversants[attaque] = copie
	return _traversants[attaque] as Attaque


# (Variant : la cible peut être déjà libérée.)
static func valable(ennemi: Variant) -> bool:
	return is_instance_valid(ennemi) and (ennemi as Node).is_in_group(&"ennemis") \
		and (ennemi as Ennemi).peut_etre_touche()


static func est_un_boss(ennemi: Ennemi) -> bool:
	return ennemi is Boss or ennemi is MainGeante or ennemi is AnneauSerpent


# Rien de solide (mur, pilier) entre elle et lui ? Sinon, son tir s'écraserait dessus.
static func voit(ame: AmeSoeur, ennemi: Ennemi) -> bool:
	var depart := ame.global_position + Vector3.UP * HAUTEUR_VUE
	var arrivee := ennemi.global_position + Vector3.UP * HAUTEUR_VUE
	var espace := ame.get_world_3d().direct_space_state
	var ignores: Array[RID] = [ame.get_rid()]
	for essai in 5:
		var requete := PhysicsRayQueryParameters3D.create(depart, arrivee, 1, ignores)
		var resultat := espace.intersect_ray(requete)
		if resultat.is_empty() or resultat["collider"] == ennemi:
			return true
		if Projectile.est_un_obstacle(resultat["collider"] as Node3D):
			return false
		ignores.append(resultat["rid"])
	return true
