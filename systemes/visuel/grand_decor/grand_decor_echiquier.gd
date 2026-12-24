# grand_decor_echiquier.gd
# Le grand décor de l'Échiquier (étape 509) : derrière le mur du fond, une pièce d'échecs géante,
# cassée ou à moitié enterrée (dix au choix ; le grand cavalier pour la première salle), des
# étendards des deux camps, des souvenirs de bataille contre les murs, et à l'horizon, des pièces
# hautes comme des montagnes au-dessus de collines pâles.
class_name GrandDecorEchiquier
extends GrandDecor

## Le repère est derrière le mur du fond : de l'espace (m) entre le mur et le devant de la pièce.
const DERRIERE_LE_MUR: float = 2.6
## Derrière le mur : les étendards (m), les collines et les pièces de l'horizon.
const RECUL_ETENDARDS: float = 1.7
const RECUL_COLLINES: float = 24.0
const RECUL_HORIZON: float = 31.0
const COLLINES: Array[Color] = [Color(0.5, 0.5, 0.52), Color(0.55, 0.55, 0.57)]
const PIECE_LOIN := Color(0.61, 0.61, 0.63)
const PIECE_PRES := Color(0.55, 0.55, 0.57)
## Le profil des pièces de l'horizon : hauteur, rayon.
const PROFILS: Dictionary = {
	"fou": [[0.0, 2.2], [0.6, 2.0], [1.1, 1.6], [2.2, 1.04], [4.5, 0.74], [4.55, 1.24],
		[4.85, 1.24], [4.9, 0.88], [6.0, 1.46], [6.6, 1.4], [7.4, 1.02], [8.3, 0.12]],
	"roi": [[0.0, 2.3], [0.6, 2.1], [1.1, 1.7], [2.6, 1.05], [4.6, 0.86], [4.65, 1.4],
		[4.95, 1.4], [5.3, 1.1], [7.4, 1.46], [7.6, 1.46], [8.0, 0.4], [8.05, 0.2], [8.5, 0.2],
		[8.52, 0.62], [8.85, 0.62], [8.87, 0.2], [9.4, 0.2]],
	"dame": [[0.0, 2.2], [0.6, 2.0], [1.1, 1.6], [2.6, 1.0], [4.4, 0.82], [4.45, 1.32],
		[4.75, 1.32], [4.8, 0.96], [6.7, 1.45], [6.9, 1.5], [6.95, 1.0], [7.6, 0.3]],
	"pion": [[0.0, 1.7], [0.55, 1.5], [1.0, 1.2], [2.3, 0.66], [3.1, 0.56], [3.15, 1.0],
		[3.4, 1.0], [3.45, 0.6], [4.0, 1.0], [4.5, 1.12], [5.0, 1.0], [5.58, 0.1]],
	"tour": [[0.0, 2.7], [0.6, 2.4], [1.1, 2.0], [3.4, 1.62], [5.0, 1.62], [5.05, 2.2],
		[6.4, 2.25]],
}

@export_group("Pièces")
@export var etendards: PackedStringArray = ["etendard_blanc", "etendard_noir"]
@export var nombre_etendards: int = 4
## Contre les murs de chaque salle : un de chaque, s'il y a la place.
@export var souvenirs: PackedStringArray = ["trophee", "roue_de_char", "armes_a"]


func preparer(chantier: ConstructeurDecor) -> void:
	var boite := chantier._boite_des_sols()
	var nord := boite.position.y
	var cote := -1.0 if chantier.hasard.randf() < 0.5 else 1.0
	for repere in _tirer_les_reperes(chantier.hasard):
		var volume := chantier.boite_de(repere)
		var x := boite.get_center().x + cote * clampf(boite.size.x * 0.17, 2.0, 5.0)
		var lieu := Vector3(x, chantier.centre.y - 0.15, nord - DERRIERE_LE_MUR - volume.end.z)
		var tour := Basis(Vector3.UP, -cote * chantier.hasard.randf_range(0.04, 0.16))
		chantier.poser(repere, Transform3D(tour, lieu), true, false)
		# Aucun arbre devant la pièce, ni dedans.
		var demi := volume.size.x / 2.0 + 0.8
		chantier.dehors_pris.append(Rect2(x - demi, lieu.z + volume.position.z - 0.5, demi * 2.0,
			nord - lieu.z - volume.position.z + 0.5))
	_planter_les_etendards(chantier)
	for souvenir in souvenirs:
		_contre_un_mur(chantier, souvenir)


# Des étendards des deux camps juste derrière le mur du fond : ils dépassent des remparts.
func _planter_les_etendards(chantier: ConstructeurDecor) -> void:
	var murs := chantier._murs_du_nord()
	if murs.is_empty() or etendards.is_empty():
		return
	for i in nombre_etendards:
		var bande := murs[i % murs.size()]
		var part := (i + chantier.hasard.randf_range(0.3, 0.7)) / nombre_etendards - 0.5
		var lieu := bande.bas + bande.le_long * part * bande.longueur
		if chantier._pres_d_une_porte(lieu, 2.4):
			continue
		lieu -= bande.normale * RECUL_ETENDARDS
		lieu.y = chantier.centre.y
		var tour := Basis(Vector3.BACK, chantier.hasard.randf_range(-0.12, 0.12))
		tour = tour * Basis(Vector3.UP, chantier.hasard.randf_range(-0.3, 0.3))
		chantier.poser(etendards[i % etendards.size()], Transform3D(tour, lieu), true, false)


func _contre_un_mur(chantier: ConstructeurDecor, nom: String) -> void:
	var piece := chantier._piece(nom)
	if piece == null or chantier.murs_du_fond.is_empty():
		return
	var rang := chantier.hasard.randi_range(0, chantier.murs_du_fond.size() - 1)
	chantier._poser_contre(piece, chantier.murs_du_fond[rang])


func _ajouter_le_reste(chantier: ConstructeurDecor, boite: Node3D) -> void:
	var sols := chantier._boite_des_sols()
	var nord := Vector3(sols.get_center().x, chantier.centre.y, sols.position.y)
	var loin := FormesDecor.new()
	var fond := nord + Vector3.FORWARD * RECUL_HORIZON
	for place: Array in [["dame", -21.0, 2.0], ["roi", 7.0, 2.3], ["fou", 27.0, 1.9],
			["tour", -38.0, 2.0], ["pion", 42.0, 2.2]]:
		_dresser_une_piece(loin, place[0], fond + Vector3(place[1], -1.0, 0.0), place[2],
			PIECE_LOIN)
	for place: Array in [["pion", -11.0, 1.35], ["pion", 17.5, 1.5], ["pion", -30.0, 1.5],
			["tour", 34.0, 1.2]]:
		_dresser_une_piece(loin, place[0], fond + Vector3(place[1], -1.0, 3.5), place[2],
			PIECE_PRES)
	for i in range(-5, 6):
		var recul := RECUL_COLLINES + 3.0 * absf(sin(i * 2.1))
		var centre := nord + Vector3(i * 9.0, -1.4, -recul)
		loin.boule(centre, Vector3(8.0, 3.4 + 1.3 * sin(i * 1.3), 4.0), COLLINES[absi(i) % 2],
			0.03, true)
	FormesDecor.montrer(boite, loin.fermer(FormesDecor.materiau_aplat())).name = "Lointain"


# La silhouette d'une pièce, découpée à plat, debout au loin.
func _dresser_une_piece(
	loin: FormesDecor, nom: String, pied: Vector3, echelle: float, couleur: Color
) -> void:
	var profil: Array = PROFILS[nom]
	for i in profil.size() - 1:
		var bas: Array = profil[i]
		var haut: Array = profil[i + 1]
		loin.carre(
			pied + Vector3(-float(bas[1]), bas[0], 0.0) * echelle,
			pied + Vector3(float(bas[1]), bas[0], 0.0) * echelle,
			pied + Vector3(float(haut[1]), haut[0], 0.0) * echelle,
			pied + Vector3(-float(haut[1]), haut[0], 0.0) * echelle, Vector3.BACK, couleur
		)
	if nom == "tour":
		var sommet: float = profil[-1][0]
		for x: float in [-1.75, 0.0, 1.75]:
			loin.carre(
				pied + Vector3(x - 0.5, sommet, 0.0) * echelle,
				pied + Vector3(x + 0.5, sommet, 0.0) * echelle,
				pied + Vector3(x + 0.5, sommet + 0.9, 0.0) * echelle,
				pied + Vector3(x - 0.5, sommet + 0.9, 0.0) * echelle, Vector3.BACK, couleur
			)
