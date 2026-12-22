# regle_monde.gd
# La RÈGLE d'un monde (étape 461) : ce qui rend sa façon de jouer différente des autres (les tapis
# roulants de l'Horlogerie, les projecteurs du Cirque...). Une fiche (donnees/mondes/regle_*.tres),
# branchée dans Monde.regle ; vide = pas de règle (les 4 premiers mondes).
# Monde.habiller() l'installe dans chaque salle AVANT le décor : les objets du décor se rangent
# autour de ce qu'elle pose.
# Cette classe est la base : elle ne pose rien, mais sait trouver de la place dans une salle.
class_name RegleMonde
extends Resource

## Rien à moins de cette distance (m) du point d'arrivée et des portes.
const RAYON_DEPART: float = 2.6
const RAYON_PORTE: float = 3.0
## On reste à cette distance (m) des bords du sol (les murs) et des obstacles.
const MARGE_MURS: float = 0.75
const MARGE_OBSTACLES: float = 0.35


# Pose la règle dans la salle (crochet). « graine » : le même tirage chez tous en coop.
func installer(_salle: Node3D, _graine: int) -> void:
	pass


# Les morceaux du sol (vus de dessus : x et z), sans leurs bords.
static func sols_de(salle: Node3D) -> Array[Rect2]:
	var sols: Array[Rect2] = []
	for zone in _boites_sous(salle, ^"Sol"):
		sols.append(zone.grow(-MARGE_MURS))
	return sols


# Les endroits où l'on ne pose rien : obstacles, point d'arrivée, portes.
static func places_interdites(salle: Node3D) -> Array[Rect2]:
	var places: Array[Rect2] = []
	for zone in _boites_sous(salle, ^"Obstacles"):
		places.append(zone.grow(MARGE_OBSTACLES))
	var depart := salle.get_node_or_null(^"PointDepart") as Node3D
	if depart != null:
		places.append(_carre(_place_dans(salle, depart).origin, RAYON_DEPART))
	var portes := salle.get_node_or_null(^"PointsPortes")
	if portes != null:
		for porte in portes.get_children():
			places.append(_carre(_place_dans(salle, porte as Node3D).origin, RAYON_PORTE))
	return places


# Vrai si ce rectangle tient tout entier sur UN morceau du sol, sans rien toucher d'interdit.
static func est_libre(zone: Rect2, sols: Array[Rect2], interdites: Array[Rect2]) -> bool:
	for place in interdites:
		if place.intersects(zone):
			return false
	for sol in sols:
		if sol.encloses(zone):
			return true
	return false


static func _carre(point: Vector3, rayon: float) -> Rect2:
	return Rect2(point.x - rayon, point.z - rayon, rayon * 2.0, rayon * 2.0)


# Les boîtes solides sous ce nœud, vues de dessus.
static func _boites_sous(salle: Node3D, chemin: NodePath) -> Array[Rect2]:
	var zones: Array[Rect2] = []
	var racine := salle.get_node_or_null(chemin)
	if racine == null:
		return zones
	for noeud in racine.find_children("*", "CollisionShape3D", true, false):
		var forme := noeud as CollisionShape3D
		var boite := forme.shape as BoxShape3D
		if boite == null:
			continue
		var volume := _place_dans(salle, forme) * AABB(-boite.size / 2.0, boite.size)
		zones.append(Rect2(volume.position.x, volume.position.z, volume.size.x, volume.size.z))
	return zones


# La place d'un nœud dans la salle (qui n'est pas encore dans le jeu : pas de global_transform).
static func _place_dans(salle: Node3D, noeud: Node3D) -> Transform3D:
	var place := Transform3D.IDENTITY
	var courant := noeud
	while courant != null and courant != salle:
		place = courant.transform * place
		courant = courant.get_parent() as Node3D
	return place
