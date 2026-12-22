# reperes_horlogerie.gd
# Les grands REPÈRES provisoires de l'Horlogerie (étape 460), derrière le mur du fond ; chaque
# salle en tire un au hasard (GrandDecor.reperes) : une grande horloge, trois engrenages géants,
# un automate géant endormi, une fonderie à vapeur.
# Versions faites en code, en attendant celles de l'atelier 3D (docs/MODELES_DECORS.md) : même
# nom, même taille, même repère (l'origine au sol, au milieu ; le devant vers +Z).
class_name ReperesHorlogerie
extends RefCounted

const LAITON := DessinsRouages.LAITON
const CUIVRE := DessinsRouages.CUIVRE
const CUIVRE_SOMBRE := Color(0.52, 0.28, 0.19)
const ACIER := DessinsRouages.ACIER
const ACIER_SOMBRE := Color(0.26, 0.33, 0.37)
const BRIQUE := Color(0.58, 0.33, 0.26)
const BRIQUE_CLAIRE := Color(0.7, 0.44, 0.33)
const VERT_DE_GRIS := Color(0.38, 0.66, 0.58)
const FUMEE := Color(0.93, 0.86, 0.76)
const ENCRE := DessinsRouages.ENCRE
const BLANC := Color(1.0, 1.0, 1.0)


static func creer(nom: String) -> Dictionary:
	var f := FormesDecor.new()
	var lueur := FormesDecor.new()
	match nom:
		"grande_horloge":
			_grande_horloge(f, lueur)
		"rouages_geants":
			_rouages_geants(f)
		"automate_geant":
			_automate(f, lueur)
		"fonderie_vapeur":
			_fonderie(f, lueur)
		_:
			return {}
	if lueur.points.is_empty():
		return {"": f}
	return {"": f, "Lueur": lueur}


static func _en(x: float, y: float, z: float, tour: float = 0.0,
		roulis: float = 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, tour) * Basis(Vector3.BACK, roulis), Vector3(x, y, z))


# Une tour d'horloge : quatre cadrans allumés, un clocheton vert-de-gris, deux tourelles.
static func _grande_horloge(f: FormesDecor, lueur: FormesDecor) -> void:
	f.boite(_en(0.0, -0.1, 0.0), Vector3(5.2, 1.0, 5.2), ACIER_SOMBRE)
	f.boite(_en(0.0, 0.9, 0.0), Vector3(4.6, 0.2, 4.6), LAITON)
	f.boite(_en(0.0, 1.1, 0.0), Vector3(3.6, 4.3, 3.6), BRIQUE)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			f.boite(_en(x * 1.75, 1.1, z * 1.75), Vector3(0.55, 4.4, 0.55), CUIVRE)
	for i in 3:
		lueur.profil(FormesDecor.dessin_ogive_pleine(0.44, 0.7), 0.1, _en(-0.95 + 0.95 * i, 2.0, 1.8),
			BLANC)
	f.boite(_en(0.0, 3.75, 0.0), Vector3(3.9, 0.16, 3.9), LAITON)
	# La chambre des cadrans, plus large que la tour.
	f.boite(_en(0.0, 5.4, 0.0), Vector3(4.4, 0.3, 4.4), LAITON)
	f.boite(_en(0.0, 5.7, 0.0), Vector3(4.0, 3.5, 4.0), BRIQUE_CLAIRE)
	f.boite(_en(0.0, 9.2, 0.0), Vector3(4.6, 0.3, 4.6), LAITON)
	DessinsRouages.cadran(f, lueur, _en(0.0, 7.45, 2.08), 1.35, 10.15)
	for cote: float in [-1.0, 1.0]:
		DessinsRouages.cadran(f, lueur, _en(cote * 2.08, 7.45, 0.0, cote * PI * 0.5), 1.35, 10.15)
	# Le toit, en deux pentes, et sa flèche.
	f.boite(_en(0.0, 9.5, 0.0), Vector3(4.2, 1.5, 4.2), VERT_DE_GRIS, 0.42)
	f.boite(_en(0.0, 11.0, 0.0), Vector3(1.6, 0.9, 1.6), CUIVRE)
	lueur.boite(_en(0.0, 11.2, 0.0), Vector3(1.66, 0.5, 0.7), BLANC)
	f.cone(Vector3(0.0, 11.9, 0.0), 1.35, 0.0, 1.9, 4, VERT_DE_GRIS, _en(0.0, 0.0, 0.0, PI * 0.25))
	# Une tourelle basse de chaque côté, reliée par un engrenage.
	for cote: float in [-1.0, 1.0]:
		f.cone(Vector3(cote * 3.3, -0.2, 0.7), 1.0, 0.9, 3.4 if cote < 0.0 else 2.5, 10, BRIQUE)
		f.cone(Vector3(cote * 3.3, 3.2 if cote < 0.0 else 2.3, 0.7), 1.25, 0.0, 1.8, 10, CUIVRE)
		DessinsRouages.engrenage(f, _en(cote * 2.3, 1.5, 2.1), 1.05, 12, 0.3, LAITON)


# Trois engrenages géants dans une charpente d'acier : on dirait qu'ils entraînent le monde.
static func _rouages_geants(f: FormesDecor) -> void:
	_grand_engrenage(f, _en(-1.6, 3.2, 0.0), 3.9, 16, CUIVRE)
	_grand_engrenage(f, _en(3.35, 5.7, 0.5), 2.0, 9, LAITON)
	_grand_engrenage(f, _en(3.5, 1.7, 0.4), 2.1, 10, ACIER)
	for x: float in [-5.1, 1.55, 5.4]:
		var haut := 7.6 if x > 0.0 and x < 5.0 else 5.4
		f.boite(_en(x, -0.6, -1.0), Vector3(0.5, haut + 0.6, 0.6), ACIER_SOMBRE)
		f.boite(_en(x, -0.4, -1.0), Vector3(1.1, 0.7, 1.2), CUIVRE_SOMBRE)
	f.boite(_en(0.15, 5.0, -1.0), Vector3(10.9, 0.45, 0.5), ACIER_SOMBRE)
	f.boite(_en(-1.6, 3.0, -0.7), Vector3(7.4, 0.42, 0.5), ACIER_SOMBRE)
	# Une chaîne qui pend du plus haut des trois.
	for i in 7:
		f.boite(_en(5.15, 5.2 - 0.62 * i, 0.55, PI * 0.5 * (i % 2)), Vector3(0.34, 0.5, 0.12), LAITON)
	f.boite(_en(5.15, 0.3, 0.55, 0.3), Vector3(1.0, 0.75, 1.0), CUIVRE_SOMBRE, 0.8)


# Une roue ajourée : une jante dentée faite de morceaux, des rayons et un moyeu.
static func _grand_engrenage(f: FormesDecor, place: Transform3D, rayon: float, dents: int,
		couleur: Color) -> void:
	var pas := TAU / dents
	for k in dents:
		var debut := pas * (k - 0.5)
		var fin := pas * (k + 0.5)
		var jante := PackedVector2Array([
			Vector2.from_angle(debut) * rayon * 0.66, Vector2.from_angle(debut) * rayon * 0.86,
			Vector2.from_angle(fin) * rayon * 0.86, Vector2.from_angle(fin) * rayon * 0.66,
		])
		f.profil(jante, 0.7, place, couleur if k % 2 == 0 else couleur.darkened(0.1))
		var tour := Transform3D(Basis(Vector3.BACK, pas * k - PI * 0.5), Vector3.ZERO)
		f.boite(place * tour * _en(0.0, rayon * 0.82, 0.0),
			Vector3(rayon * pas * 0.5, rayon * 0.18, 0.62), couleur.darkened(0.06), 0.72)
	for k in 3:
		var tour := Transform3D(Basis(Vector3.BACK, PI * k / 3.0 + 0.2), Vector3.ZERO)
		f.boite(place * tour * _en(0.0, -rayon * 0.7, 0.0), Vector3(rayon * 0.13, rayon * 1.4, 0.42),
			couleur.darkened(0.16))
	f.profil(DessinsRouages.disque(rayon * 0.2, 10), 0.9, place, ACIER_SOMBRE)
	f.profil(DessinsRouages.disque(rayon * 0.11, 8), 1.05, place, LAITON)


# Un automate assis derrière la salle : sa tête ronde, ses yeux allumés, sa clé dans le dos, et une
# aiguille d'horloge qu'il tient comme une lance.
static func _automate(f: FormesDecor, lueur: FormesDecor) -> void:
	# Le torse, son plastron et l'engrenage qui lui sert de cœur.
	f.cone(Vector3(0.0, -1.0, 0.0), 2.3, 2.7, 3.0, 10, CUIVRE_SOMBRE)
	f.cone(Vector3(0.0, 2.0, 0.0), 2.75, 2.1, 1.6, 10, CUIVRE)
	f.cone(Vector3(0.0, 3.6, 0.0), 2.15, 1.0, 0.5, 10, LAITON)
	f.cone(Vector3(0.0, 1.85, 0.0), 2.85, 2.85, 0.28, 10, LAITON)
	f.profil(DessinsRouages.disque(1.0, 12), 0.5, _en(0.0, 2.75, 2.2), ENCRE)
	DessinsRouages.engrenage(f, _en(0.0, 2.75, 2.42), 0.85, 10, 0.2, LAITON)
	# La tête : une boule de laiton, une visière, deux yeux, une mâchoire à vis.
	f.cone(Vector3(0.0, 4.0, 0.0), 0.7, 0.7, 0.6, 8, ACIER_SOMBRE)
	f.boule(Vector3(0.0, 5.75, 0.0), Vector3(1.6, 1.55, 1.5), LAITON, 0.0, true)
	f.cone(Vector3(0.0, 6.25, 0.0), 1.72, 1.72, 0.28, 12, CUIVRE)
	f.boite(_en(0.0, 4.45, 0.75), Vector3(1.5, 0.75, 1.3), CUIVRE)
	for i in 4:
		f.boite(_en(-0.51 + 0.34 * i, 4.72, 1.38), Vector3(0.2, 0.34, 0.12), ENCRE)
	for cote: float in [-1.0, 1.0]:
		f.profil(DessinsRouages.disque(0.46, 10), 0.4, _en(cote * 0.62, 5.72, 1.3), ACIER_SOMBRE)
		lueur.profil(DessinsRouages.disque(0.32, 10), 0.1, _en(cote * 0.62, 5.72, 1.52), BLANC)
		f.cone(Vector3.ZERO, 0.5, 0.4, 0.4, 8, CUIVRE,
			Transform3D(Basis(Vector3.BACK, -cote * PI * 0.5), Vector3(cote * 1.45, 5.7, 0.0)))
		f.boule(Vector3(cote * 2.9, 3.0, 0.0), Vector3(1.05, 1.05, 1.05), CUIVRE, 0.0, true)
	f.cone(Vector3(0.0, 7.1, 0.0), 0.5, 0.12, 0.9, 8, CUIVRE)
	# Le bras droit pend ; le gauche tient une aiguille géante.
	f.tube(PackedVector3Array([Vector3(-3.1, 2.7, 0.1), Vector3(-3.7, 1.0, 0.7),
		Vector3(-3.3, -0.4, 1.8)]), PackedFloat32Array([0.5, 0.42, 0.36]), 8, ACIER)
	f.boule(Vector3(-3.25, -0.1, 1.95), Vector3(0.7, 0.55, 0.7), LAITON)
	f.tube(PackedVector3Array([Vector3(3.1, 2.7, 0.1), Vector3(4.1, 1.7, 0.9),
		Vector3(3.9, 3.0, 1.9)]), PackedFloat32Array([0.5, 0.42, 0.36]), 8, ACIER)
	f.boule(Vector3(3.9, 3.1, 1.95), Vector3(0.6, 0.6, 0.6), LAITON)
	f.cone(Vector3(3.9, -0.6, 1.95), 0.14, 0.14, 7.2, 6, ENCRE)
	f.profil(PackedVector2Array([Vector2(-0.6, 0.0), Vector2(0.6, 0.0), Vector2(0.0, 2.1)]), 0.2,
		_en(3.9, 6.4, 1.95), ENCRE)
	f.profil(DessinsRouages.disque(0.45, 10), 0.24, _en(3.9, 6.35, 1.95), LAITON)
	# La clé de son dos, qui dépasse au-dessus de l'épaule.
	f.boite(_en(-1.9, 3.4, -1.6, 0.0, 0.5), Vector3(0.4, 3.0, 0.4), LAITON)
	for cote: float in [-1.0, 1.0]:
		f.profil(DessinsRouages.disque(0.85, 10), 0.3,
			_en(-3.3 + cote * 0.75, 6.2 + cote * 0.42, -1.6), LAITON)
		f.profil(DessinsRouages.disque(0.42, 8), 0.34,
			_en(-3.3 + cote * 0.75, 6.2 + cote * 0.42, -1.6), ENCRE)


# Une fonderie de brique : des fenêtres allumées, un toit en dents de scie, trois cheminées qui
# fument, une cuve de cuivre.
static func _fonderie(f: FormesDecor, lueur: FormesDecor) -> void:
	f.boite(_en(-0.6, -0.1, 0.0), Vector3(8.0, 3.6, 4.2), BRIQUE)
	f.boite(_en(-0.6, 3.5, 0.0), Vector3(8.3, 0.24, 4.5), LAITON)
	for i in 4:
		var x := -3.6 + 2.0 * i
		f.profil(PackedVector2Array([Vector2(-1.0, 0.0), Vector2(1.0, 0.0), Vector2(-1.0, 1.35)]),
			4.2, _en(x, 3.7, 0.0), ACIER)
		lueur.profil(FormesDecor.dessin_ogive_pleine(0.95, 1.15), 0.1, _en(x, 0.75, 2.12), BLANC)
		f.boite(_en(x, 0.75, 2.2), Vector3(0.09, 1.9, 0.09), ACIER_SOMBRE)
		f.boite(_en(x, 1.5, 2.2), Vector3(1.0, 0.09, 0.09), ACIER_SOMBRE)
		f.boite(_en(x + 1.0, -0.1, 2.15), Vector3(0.4, 3.6, 0.3), BRIQUE_CLAIRE)
	var cheminees: Array[Vector3] = [Vector3(-3.4, 7.8, -1.6), Vector3(-1.6, 9.2, -1.9),
		Vector3(0.4, 7.0, -1.6)]
	for i in cheminees.size():
		var c := cheminees[i]
		f.cone(Vector3(c.x, 0.0, c.z), 0.75, 0.5, c.y, 9, BRIQUE_CLAIRE)
		f.cone(Vector3(c.x, c.y - 0.9, c.z), 0.62, 0.62, 0.3, 9, LAITON)
		f.cone(Vector3(c.x, c.y - 0.1, c.z), 0.66, 0.7, 0.35, 9, ACIER_SOMBRE)
		for k in 4:
			var taille := 0.55 + 0.27 * k
			f.boule(Vector3(c.x + 0.45 * k + 0.12 * k * k, c.y + 0.75 + 0.75 * k, c.z),
				Vector3(taille, taille * 0.85, taille), FUMEE.darkened(0.04 * (i + k)), 0.12)
	# La cuve de cuivre, sur ses pieds, et le tuyau qui la relie au bâtiment.
	for x: float in [3.7, 5.5]:
		for z: float in [-0.7, 0.9]:
			f.boite(_en(x, -0.5, z), Vector3(0.24, 2.6, 0.24), ACIER_SOMBRE)
	f.cone(Vector3(4.6, 2.0, 0.1), 1.45, 1.45, 2.5, 12, CUIVRE)
	f.cone(Vector3(4.6, 4.5, 0.1), 1.6, 0.2, 1.1, 12, VERT_DE_GRIS)
	for y: float in [2.2, 3.2, 4.2]:
		f.cone(Vector3(4.6, y, 0.1), 1.52, 1.52, 0.16, 12, LAITON)
	f.tube(PackedVector3Array([Vector3(4.6, 1.95, 0.9), Vector3(4.6, 1.2, 1.4),
		Vector3(3.9, 0.9, 1.6), Vector3(3.2, 0.9, 1.6)]), PackedFloat32Array([0.24, 0.24, 0.24, 0.24]),
		7, LAITON)
	DessinsRouages.engrenage(f, _en(3.0, 2.6, 2.25), 1.0, 11, 0.25, CUIVRE)
