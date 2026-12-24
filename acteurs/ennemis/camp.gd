# camp.gd
# Les deux CAMPS de l'Échiquier (étape 510) : les pièces blanches et les pièces noires. Chaque
# ennemi de ce monde a une variable « camp ». Les outils communs à toutes les pièces sont ici, en
# « static » : on les appelle sur la classe (Camp.attend(self)).
# La règle du monde (voir tour_de_jeu.gd) : chacun son tour. Une pièce qui attend le sien porte le
# statut « Attend son tour » : elle ne bouge plus, n'attaque plus, et reçoit 30 % de dégâts en plus.
class_name Camp
extends RefCounted

enum { SANS = -1, BLANC, NOIR }

const ATTEND: Statut = preload("res://donnees/statuts/attend_son_tour.tres")
const NOMS: Array[String] = ["Blancs", "Noirs"]
## La couleur des textes et des effets de chaque camp.
const COULEURS: Array[Color] = [Color(1.0, 0.95, 0.8), Color(0.72, 0.62, 1.0)]


## Le camp de cet ennemi (SANS : ce n'est pas une pièce d'échecs).
static func de(ennemi: Node) -> int:
	var valeur: Variant = ennemi.get(&"camp")
	return int(valeur) if valeur is int else SANS


## Est-ce au tour de l'autre camp ? (Il finit quand même l'attaque qu'il a commencée.)
static func attend(ennemi: Ennemi) -> bool:
	return ennemi.statuts != null and ennemi.statuts.a_le_statut(ATTEND.tag)


## Toutes les pièces debout de ce camp.
static func pieces(noeud: Node, camp: int) -> Array[Ennemi]:
	var liste: Array[Ennemi] = []
	if not noeud.is_inside_tree():
		return liste
	for candidat in noeud.get_tree().get_nodes_in_group(&"ennemis"):
		var ennemi := candidat as Ennemi
		if ennemi != null and ennemi.etat != Ennemi.Etat.MORT and Camp.de(ennemi) == camp:
			liste.append(ennemi)
	return liste


## Le camp d'une pièce qui existe dans les deux couleurs : celui qui a le moins de monde, pour
## qu'il y ait toujours des blancs ET des noirs (au hasard s'ils sont autant).
static func le_moins_nombreux(ennemi: Ennemi) -> int:
	var blancs := Camp.pieces(ennemi, BLANC)
	var noirs := Camp.pieces(ennemi, NOIR)
	blancs.erase(ennemi)
	noirs.erase(ennemi)
	if blancs.size() == noirs.size():
		return randi_range(BLANC, NOIR)
	return BLANC if blancs.size() < noirs.size() else NOIR


static func adverse(camp: int) -> int:
	return NOIR if camp == BLANC else BLANC


static func couleur(camp: int) -> Color:
	return COULEURS[clampi(camp, BLANC, NOIR)]


## Un endroit du sol tout près de ce point où il n'y a personne (deux corps au même endroit se
## repousseraient très fort). Vector3.INF s'il n'y a de place nulle part autour.
static func place_libre(noeud: Node3D, point: Vector3, rayon: float = 0.95) -> Vector3:
	var carte := noeud.get_world_3d().navigation_map
	var sans_carte := NavigationServer3D.map_get_regions(carte).is_empty()
	for distance: float in [0.0, 1.1, 1.9]:
		for i in (1 if distance <= 0.0 else 8):
			var essai := point + Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 8.0) * distance
			if not sans_carte:
				var sol := NavigationServer3D.map_get_closest_point(carte, essai)
				if Vector2(sol.x - essai.x, sol.z - essai.z).length() > 0.3:
					continue
				essai = sol
			if _personne_autour(noeud, essai, rayon):
				return essai
	return Vector3.INF


static func _personne_autour(noeud: Node3D, point: Vector3, rayon: float) -> bool:
	for groupe: StringName in [&"ennemis", Ennemi.GROUPE_CIBLES, Ennemi.GROUPE_ALLIES]:
		for autre in noeud.get_tree().get_nodes_in_group(groupe):
			var corps := autre as Node3D
			if corps == null or corps == noeud:
				continue
			var ecart := corps.global_position - point
			if Vector2(ecart.x, ecart.z).length() < rayon:
				return false
	return true
