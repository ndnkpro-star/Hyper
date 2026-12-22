# provisoires_horlogerie.gd
# Les pièces provisoires du monde de l'Horlogerie (étape 460, voir PiecesProvisoires), en attendant
# celles de l'atelier 3D (docs/MODELES_DECORS.md) : les murs de cuivre, de tuyaux et de rouages, les
# piliers (une pendule, une chaudière), la porte, et les objets.
# Un mur du kit : 4 m de large, 4 m de haut, 1 m d'épaisseur ; son devant regarde vers +Z.
class_name ProvisoiresHorlogerie
extends RefCounted

const LAITON := DessinsRouages.LAITON
const CUIVRE := DessinsRouages.CUIVRE
const CUIVRE_SOMBRE := Color(0.52, 0.28, 0.19)
const ACIER := DessinsRouages.ACIER
const ACIER_SOMBRE := Color(0.26, 0.33, 0.37)
const EMAIL := DessinsRouages.EMAIL
const ENCRE := DessinsRouages.ENCRE
const ACAJOU := Color(0.45, 0.21, 0.15)
const ACAJOU_CLAIR := Color(0.6, 0.31, 0.2)
const VERT_DE_GRIS := Color(0.38, 0.66, 0.58)
const VERRE := Color(0.2, 0.17, 0.2)
const BLANC := Color(1.0, 1.0, 1.0)


static func creer(nom: String) -> Dictionary:
	var f := FormesDecor.new()
	var lueur := FormesDecor.new()
	match nom:
		"mur_cuivre":
			_mur(f)
			_plaques(f)
		"mur_tuyaux":
			_mur(f)
			_tuyaux(f)
		"mur_rouages":
			_mur(f)
			_niche_a_rouages(f)
		"pilier_pendule":
			_pendule(f, lueur)
		"pilier_chaudiere":
			_chaudiere(f, lueur)
		"porte_horlogerie":
			var grille := FormesDecor.new()
			_porte(f, lueur, grille)
			return {"": f, "Lueur": lueur, "Grille": grille}
		"cadran_mural":
			_cadran_mural(f, lueur)
		"cheminee_vapeur":
			_cheminee(f)
		"reverbere_horlogerie":
			_reverbere(f, lueur)
		_:
			if not _objet(f, lueur, nom):
				return {}
	if lueur.points.is_empty():
		return {"": f}
	return {"": f, "Lueur": lueur}


# Les objets posés au sol ou éparpillés. Faux si ce nom n'en est pas un.
static func _objet(f: FormesDecor, lueur: FormesDecor, nom: String) -> bool:
	match nom:
		"rouages_poses":
			_rouages_poses(f)
		"tas_rouages":
			_tas_de_rouages(f)
		"cle_geante":
			_cle(f)
		"pendulette":
			_pendulette(f, lueur)
		"ressort_geant":
			_ressort(f, 0.34, 1.05, 0.055, 5)
			f.cone(Vector3.ZERO, 0.46, 0.46, 0.1, 10, ACIER_SOMBRE)
			f.cone(Vector3(0.0, 1.1, 0.0), 0.42, 0.42, 0.1, 10, LAITON)
		"petit_rouage":
			DessinsRouages.engrenage(f, _couche(0.05, 0.0), 0.2, 8, 0.07, LAITON)
		"petit_ressort":
			_ressort(f, 0.09, 0.3, 0.025, 4)
		"ecrou":
			f.cone(Vector3.ZERO, 0.13, 0.13, 0.09, 6, ACIER)
			f.cone(Vector3(0.0, 0.085, 0.0), 0.07, 0.07, 0.01, 8, ENCRE)
		_:
			return false
	return true


static func _en(x: float, y: float, z: float, tour: float = 0.0,
		roulis: float = 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, tour) * Basis(Vector3.BACK, roulis), Vector3(x, y, z))


# Couché sur le sol (ce qui regardait vers +Z regarde vers le haut), à cette hauteur.
static func _couche(hauteur: float, tour: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, tour) * Basis(Vector3.RIGHT, -PI * 0.5),
		Vector3(0.0, hauteur, 0.0))


# --- Les murs ----------------------------------------------------------------------------

# Le mur commun : des plaques d'acier sombre, un pied et une corniche de cuivre, des rivets.
static func _mur(f: FormesDecor) -> void:
	f.boite(_en(0.0, 0.0, -0.12), Vector3(3.99, 3.9, 0.74), ACIER_SOMBRE)
	f.boite(_en(0.0, 0.0, 0.0), Vector3(4.0, 0.55, 1.0), CUIVRE_SOMBRE)
	f.boite(_en(0.0, 0.55, 0.0), Vector3(4.0, 0.12, 0.94), LAITON)
	f.boite(_en(0.0, 3.5, 0.0), Vector3(4.0, 0.14, 0.94), LAITON)
	f.boite(_en(0.0, 3.64, 0.0), Vector3(4.0, 0.36, 1.0), CUIVRE)
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(cote * 1.9, 0.67, 0.27), Vector3(0.2, 2.83, 0.16), CUIVRE)
	for i in 4:
		_rivet(f, Vector3(-1.5 + 1.0 * i, 3.82, 0.5), 0.07)


static func _rivet(f: FormesDecor, lieu: Vector3, rayon: float) -> void:
	f.cone(Vector3.ZERO, rayon, rayon * 0.6, rayon * 0.6, 6, LAITON.lightened(0.15),
		Transform3D(Basis(Vector3.RIGHT, PI * 0.5), lieu))


# Deux grandes plaques de cuivre rivetées, l'une un peu de travers.
static func _plaques(f: FormesDecor) -> void:
	f.boite(_en(-0.88, 0.9, 0.29), Vector3(1.55, 2.4, 0.1), CUIVRE)
	f.boite(_en(0.9, 0.95, 0.31, 0.0, 0.035), Vector3(1.5, 2.3, 0.1), CUIVRE_SOMBRE.lightened(0.12))
	for x: float in [-1.52, -0.24, 0.3, 1.5]:
		for y: float in [1.08, 3.1]:
			_rivet(f, Vector3(x, y, 0.36), 0.075)
	f.boite(_en(-0.88, 1.95, 0.35), Vector3(1.55, 0.1, 0.05), LAITON)


# Des tuyaux de cuivre, une vanne rouge de rouille et un manomètre.
static func _tuyaux(f: FormesDecor) -> void:
	for tuyau: Array in [[-1.3, 0.17, CUIVRE], [-0.85, 0.11, VERT_DE_GRIS], [1.25, 0.2, CUIVRE]]:
		var x: float = tuyau[0]
		var rayon: float = tuyau[1]
		f.cone(Vector3(x, 0.6, 0.32), rayon, rayon, 2.95, 8, tuyau[2])
		for y: float in [1.1, 2.7]:
			f.cone(Vector3(x, y, 0.32), rayon + 0.05, rayon + 0.05, 0.14, 8, LAITON)
	f.tube(PackedVector3Array([
		Vector3(-1.3, 2.05, 0.34), Vector3(-0.2, 2.05, 0.36), Vector3(0.12, 1.85, 0.36),
		Vector3(0.12, 0.6, 0.34),
	]), PackedFloat32Array([0.13, 0.13, 0.13, 0.13]), 7, LAITON.darkened(0.18))
	var vanne := _en(0.12, 1.35, 0.46)
	f.profil(DessinsRouages.disque(0.3, 10), 0.07, vanne, Color(0.72, 0.24, 0.18))
	f.profil(DessinsRouages.disque(0.17, 8), 0.09, vanne, ENCRE)
	f.boite(_en(0.12, 1.06, 0.48), Vector3(0.07, 0.58, 0.05), Color(0.72, 0.24, 0.18))
	f.boite(_en(0.12, 1.32, 0.48), Vector3(0.58, 0.07, 0.05), Color(0.72, 0.24, 0.18))
	var manometre := _en(0.42, 2.75, 0.36)
	f.profil(DessinsRouages.disque(0.4, 12), 0.14, manometre, LAITON)
	f.profil(DessinsRouages.disque(0.31, 12), 0.17, manometre, EMAIL)
	DessinsRouages.aiguille(f, _en(0.42, 2.75, 0.42), 0.26, 0.08, -0.9)


# Une grande niche ronde, où trois engrenages se touchent.
static func _niche_a_rouages(f: FormesDecor) -> void:
	f.profil(DessinsRouages.disque(1.46, 16), 0.12, _en(0.0, 2.05, 0.27), LAITON)
	f.profil(DessinsRouages.disque(1.32, 16), 0.14, _en(0.0, 2.05, 0.27), VERRE)
	DessinsRouages.engrenage(f, _en(-0.42, 2.25, 0.4), 0.82, 12, 0.1, LAITON)
	DessinsRouages.engrenage(f, _en(0.62, 1.55, 0.4, 0.0, 0.2), 0.52, 8, 0.1, CUIVRE)
	DessinsRouages.engrenage(f, _en(0.62, 2.62, 0.4, 0.0, 0.1), 0.38, 7, 0.1, ACIER)


# --- Les piliers -------------------------------------------------------------------------

# Une haute pendule d'acajou : son cadran allumé, et son balancier derrière une vitre.
static func _pendule(f: FormesDecor, lueur: FormesDecor) -> void:
	f.boite(_en(0.0, 0.0, 0.0), Vector3(1.5, 0.5, 1.5), ACAJOU)
	f.boite(_en(0.0, 0.5, 0.0), Vector3(1.36, 0.08, 1.36), LAITON)
	f.boite(_en(0.0, 0.58, 0.0), Vector3(1.1, 1.2, 1.1), ACAJOU_CLAIR)
	f.boite(_en(0.0, 1.78, 0.0), Vector3(1.42, 0.92, 1.42), ACAJOU)
	f.boite(_en(0.0, 2.7, 0.0), Vector3(1.5, 0.1, 1.5), LAITON)
	f.boite(_en(0.0, 2.8, 0.0), Vector3(1.3, 0.2, 1.3), ACAJOU, 0.6)
	# Des quatre côtés : la caméra la voit surtout de face et du dessus.
	f.boite(_en(0.0, 0.68, 0.54), Vector3(0.62, 1.0, 0.06), VERRE)
	f.boite(_en(0.0, 0.95, 0.58), Vector3(0.05, 0.72, 0.03), LAITON)
	f.profil(DessinsRouages.disque(0.17, 10), 0.05, _en(0.06, 0.92, 0.6), LAITON)
	DessinsRouages.cadran(f, lueur, _en(0.0, 2.24, 0.7), 0.36, 10.15)
	for cote: float in [-1.0, 1.0]:
		f.cone(Vector3(cote * 0.62, 0.58, 0.62), 0.07, 0.07, 1.2, 6, LAITON)


# Une chaudière ronde cerclée de laiton, sa porte de four rougeoyante et son manomètre.
static func _chaudiere(f: FormesDecor, lueur: FormesDecor) -> void:
	f.boite(_en(0.0, 0.0, 0.0), Vector3(1.5, 0.28, 1.5), ACIER_SOMBRE)
	f.cone(Vector3(0.0, 0.28, 0.0), 0.7, 0.7, 2.1, 12, CUIVRE)
	f.cone(Vector3(0.0, 2.38, 0.0), 0.7, 0.3, 0.42, 12, CUIVRE.lightened(0.12))
	f.cone(Vector3(0.0, 2.8, 0.0), 0.2, 0.2, 0.2, 8, ACIER_SOMBRE)
	for y: float in [0.5, 1.4, 2.2]:
		f.cone(Vector3(0.0, y, 0.0), 0.75, 0.75, 0.13, 12, LAITON)
	f.boite(_en(0.0, 0.7, 0.6), Vector3(0.62, 0.55, 0.28), ACIER_SOMBRE)
	for i in 3:
		lueur.boite(_en(-0.16 + 0.16 * i, 0.8, 0.72), Vector3(0.09, 0.34, 0.06), BLANC)
	var manometre := _en(0.0, 1.85, 0.68)
	f.profil(DessinsRouages.disque(0.22, 10), 0.14, manometre, LAITON)
	f.profil(DessinsRouages.disque(0.16, 10), 0.18, manometre, EMAIL)
	DessinsRouages.aiguille(f, _en(0.0, 1.85, 0.75), 0.14, 0.05, 0.8)


# --- La porte ----------------------------------------------------------------------------

# Une arche de cuivre dans un demi-engrenage, une horloge au-dessus ; sa grille de rouages se lève.
static func _porte(f: FormesDecor, lueur: FormesDecor, grille: FormesDecor) -> void:
	f.profil(FormesDecor.dessin_plein_cintre(1.8, 1.65, 0.34, 0.2), 0.7, _en(0.0, 0.0, 0.0), CUIVRE)
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(cote * 1.2, 0.0, 0.0), Vector3(0.78, 0.42, 1.0), ACIER_SOMBRE)
		f.boite(_en(cote * 1.2, 0.42, 0.0), Vector3(0.7, 0.1, 0.92), LAITON)
		f.cone(Vector3(cote * 1.62, 0.0, 0.05), 0.17, 0.17, 2.7, 8, VERT_DE_GRIS)
		for y: float in [0.6, 1.5, 2.4]:
			f.cone(Vector3(cote * 1.62, y, 0.05), 0.23, 0.23, 0.14, 8, LAITON)
		DessinsRouages.engrenage(f, _en(cote * 1.36, 2.55, 0.36), 0.48, 9, 0.14, LAITON)
	# Les dents du grand engrenage, tout autour de l'arche.
	for k in 7:
		var angle := PI * (k + 1) / 8.0
		var sens := Vector2.from_angle(angle)
		f.boite(_en(sens.x * 1.36, 1.65 + sens.y * 1.36, 0.0, 0.0, angle - PI * 0.5),
			Vector3(0.36, 0.3, 0.6), CUIVRE_SOMBRE, 0.75)
	DessinsRouages.cadran(f, lueur, _en(0.0, 3.05, 0.4), 0.5, 4.6)
	for i in 5:
		grille.boite(_en(-0.7 + 0.35 * i, 0.1, 0.0), Vector3(0.09, 2.2, 0.08), ACIER_SOMBRE)
	grille.boite(_en(0.0, 0.5, 0.0), Vector3(1.75, 0.1, 0.1), LAITON)
	DessinsRouages.engrenage(grille, _en(0.0, 1.35, 0.06), 0.55, 10, 0.1, LAITON)


# --- Ce qui s'accroche ou se dresse ------------------------------------------------------

# Un grand cadran allumé contre le mur (son dos à z = 0), au bout d'un tuyau.
static func _cadran_mural(f: FormesDecor, lueur: FormesDecor) -> void:
	f.cone(Vector3(0.0, 0.0, 0.14), 0.1, 0.1, 1.3, 7, CUIVRE)
	f.profil(DessinsRouages.dessin(1.12, 14, 0.14), 0.16, _en(0.0, 2.15, 0.1), CUIVRE_SOMBRE)
	DessinsRouages.cadran(f, lueur, _en(0.0, 2.15, 0.22), 0.78, 7.2)


# Une cheminée de cuivre qui sort du haut du mur, et crache de la vapeur (origine : à son pied).
static func _cheminee(f: FormesDecor) -> void:
	f.cone(Vector3.ZERO, 0.34, 0.3, 1.3, 9, CUIVRE)
	f.cone(Vector3(0.0, 0.2, 0.0), 0.4, 0.4, 0.13, 9, LAITON)
	f.cone(Vector3(0.0, 1.3, 0.0), 0.42, 0.42, 0.2, 9, LAITON)
	f.cone(Vector3(0.0, 1.49, 0.0), 0.3, 0.3, 0.03, 9, ENCRE)


# Un réverbère : un pied de fonte et un globe dans une cage de laiton.
static func _reverbere(f: FormesDecor, lueur: FormesDecor) -> void:
	f.cone(Vector3.ZERO, 0.3, 0.2, 0.3, 8, ACIER_SOMBRE)
	f.cone(Vector3(0.0, 0.3, 0.0), 0.08, 0.07, 1.75, 7, ACIER_SOMBRE)
	f.cone(Vector3(0.0, 1.0, 0.0), 0.13, 0.13, 0.1, 7, LAITON)
	f.cone(Vector3(0.0, 2.05, 0.0), 0.24, 0.24, 0.08, 8, LAITON)
	lueur.boule(Vector3(0.0, 2.33, 0.0), Vector3(0.2, 0.22, 0.2), BLANC, 0.0, true)
	f.cone(Vector3(0.0, 2.52, 0.0), 0.27, 0.05, 0.22, 8, CUIVRE)
	for k in 4:
		var sens := Vector2.from_angle(TAU * (k + 0.5) / 4.0) * 0.22
		f.cone(Vector3(sens.x, 2.1, sens.y), 0.025, 0.025, 0.44, 4, LAITON)


# --- Les objets --------------------------------------------------------------------------

# Deux grands engrenages adossés au mur, l'un devant l'autre.
static func _rouages_poses(f: FormesDecor) -> void:
	var penche := Basis(Vector3.RIGHT, -0.28)
	DessinsRouages.engrenage(f, Transform3D(penche, Vector3(-0.25, 0.72, -0.12)), 0.74, 11, 0.16,
		CUIVRE)
	DessinsRouages.engrenage(f, Transform3D(Basis(Vector3.UP, -0.2) * penche,
		Vector3(0.52, 0.44, 0.22)), 0.45, 9, 0.14, LAITON)


# Des engrenages à plat, empilés de travers.
static func _tas_de_rouages(f: FormesDecor) -> void:
	DessinsRouages.engrenage(f, _couche(0.07, 0.3), 0.6, 11, 0.14, ACIER)
	DessinsRouages.engrenage(f, _couche(0.2, 0.9).translated(Vector3(0.12, 0.0, -0.05)), 0.46, 9,
		0.13, CUIVRE)
	var dessus := Transform3D(Basis(Vector3.RIGHT, -1.25), Vector3(-0.05, 0.4, 0.05))
	DessinsRouages.engrenage(f, dessus, 0.34, 8, 0.11, LAITON)


# Une clé de remontoir plus haute qu'un enfant, plantée dans son socle.
static func _cle(f: FormesDecor) -> void:
	f.cone(Vector3.ZERO, 0.42, 0.34, 0.24, 8, ACIER_SOMBRE)
	f.cone(Vector3(0.0, 0.24, 0.0), 0.11, 0.11, 0.62, 8, LAITON)
	f.cone(Vector3(0.0, 0.3, 0.0), 0.17, 0.17, 0.1, 8, CUIVRE)
	for cote: float in [-1.0, 1.0]:
		var anneau := PackedVector3Array()
		var rayons := PackedFloat32Array()
		for k in 11:
			var sens := Vector2.from_angle(TAU * k / 10.0)
			anneau.append(Vector3(cote * 0.33 + sens.x * 0.27, 1.12 + sens.y * 0.32, 0.0))
			rayons.append(0.085)
		f.tube(anneau, rayons, 6, LAITON)
	f.boule(Vector3(0.0, 1.05, 0.0), Vector3(0.16, 0.2, 0.14), LAITON.lightened(0.15))


# Une petite pendule sur une caisse.
static func _pendulette(f: FormesDecor, lueur: FormesDecor) -> void:
	f.boite(_en(0.0, 0.0, 0.0), Vector3(0.9, 0.55, 0.7), ACAJOU)
	f.boite(_en(0.0, 0.18, 0.0), Vector3(0.94, 0.08, 0.74), LAITON)
	f.boite(_en(0.0, 0.55, 0.0, 0.12), Vector3(0.62, 0.1, 0.36), ACAJOU_CLAIR)
	f.boite(_en(0.0, 0.65, 0.0, 0.12), Vector3(0.52, 0.56, 0.28), ACAJOU_CLAIR)
	f.boite(_en(0.0, 1.21, 0.0, 0.12), Vector3(0.6, 0.14, 0.34), LAITON, 0.5)
	DessinsRouages.cadran(f, lueur, _en(0.02, 0.94, 0.14, 0.12), 0.18, 1.3)


# Un ressort : un tube qui monte en tournant.
static func _ressort(f: FormesDecor, rayon: float, hauteur: float, fil: float, tours: int) -> void:
	var chemin := PackedVector3Array()
	var rayons := PackedFloat32Array()
	var pas := tours * 9
	for k in pas + 1:
		var sens := Vector2.from_angle(TAU * k / 9.0) * rayon
		chemin.append(Vector3(sens.x, fil + 0.05 + hauteur * k / pas, sens.y))
		rayons.append(fil)
	f.tube(chemin, rayons, 5, ACIER.lightened(0.15))
