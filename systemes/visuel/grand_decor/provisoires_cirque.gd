# provisoires_cirque.gd
# Les pièces provisoires du Cirque des cauchemars (étape 464, voir PiecesProvisoires), en attendant
# celles de l'atelier 3D (docs/MODELES_DECORS.md) : les murs de toile, de rideau et de miroirs, les
# piliers (un mât, une caisse magique), la porte (une bouche de clown), et les objets.
# Un mur du kit : 4 m de large, 4 m de haut, 1 m d'épaisseur ; son devant regarde vers +Z.
class_name ProvisoiresCirque
extends RefCounted

const ROUGE := DessinsCirque.ROUGE
const ROUGE_SOMBRE := DessinsCirque.ROUGE_SOMBRE
const CREME := DessinsCirque.CREME
const OR := DessinsCirque.OR
const VIOLET := DessinsCirque.VIOLET
const NUIT := DessinsCirque.NUIT
const TURQUOISE := DessinsCirque.TURQUOISE
const BOIS := DessinsCirque.BOIS
const IVOIRE := DessinsCirque.IVOIRE
const BLANC := DessinsCirque.BLANC
const FER := Color(0.3, 0.27, 0.36)
const MIROIR := Color(0.6, 0.72, 0.82)


static func creer(nom: String) -> Dictionary:
	var f := FormesDecor.new()
	var lueur := FormesDecor.new()
	match nom:
		"mur_toile":
			_mur(f)
			_toile(f)
		"mur_rideau":
			_mur(f)
			_rideau(f, lueur)
		"mur_miroirs":
			_mur(f)
			_miroirs(f)
		"mat_chapiteau":
			_mat(f, lueur)
		"caisse_magique":
			_caisse_magique(f)
		"porte_cirque":
			var grille := FormesDecor.new()
			_porte(f, lueur, grille)
			return {"": f, "Lueur": lueur, "Grille": grille}
		"guirlande_ampoules":
			DessinsCirque.guirlande(f, lueur, Vector3(-1.9, 3.35, 0.16), Vector3(1.9, 3.35, 0.16),
				0.42, 8, 0.13)
		"guirlande_fanions":
			_fanions(f, lueur)
		"masque_clown":
			_masque(f, lueur)
		"affiche":
			_affiche(f)
		"lampadaire_cirque":
			_lampadaire(f, lueur)
		_:
			if not _objet(f, lueur, nom):
				return {}
	if lueur.points.is_empty():
		return {"": f}
	return {"": f, "Lueur": lueur}


# Les objets posés au sol ou éparpillés. Faux si ce nom n'en est pas un.
static func _objet(f: FormesDecor, lueur: FormesDecor, nom: String) -> bool:
	match nom:
		"ballon_etoile":
			_ballon(f)
		"boite_surprise":
			_boite_surprise(f, lueur)
		"cage_fauve":
			_cage(f, lueur)
		"cheval_manege":
			_cheval(f)
		"tambour":
			DessinsCirque.fut_raye(f, Vector3(0.0, 0.1, 0.0), 0.52, 0.52, 0.5, 10, ROUGE, OR)
			f.cone(Vector3.ZERO, 0.58, 0.58, 0.12, 10, BOIS)
			f.cone(Vector3(0.0, 0.58, 0.0), 0.58, 0.58, 0.1, 10, BOIS)
			f.cone(Vector3(0.0, 0.66, 0.0), 0.5, 0.5, 0.04, 10, CREME)
		"canon_cirque":
			_canon(f)
		"quille":
			f.cone(Vector3.ZERO, 0.07, 0.11, 0.2, 7, CREME)
			f.cone(Vector3(0.0, 0.2, 0.0), 0.11, 0.045, 0.16, 7, ROUGE)
			f.cone(Vector3(0.0, 0.36, 0.0), 0.045, 0.07, 0.12, 7, CREME)
		"balle_jongle":
			f.boule(Vector3(0.0, 0.12, 0.0), Vector3.ONE * 0.12, OR, 0.0, true)
		"carte_jouer":
			f.boite(_en(0.0, 0.01, 0.0, 0.5), Vector3(0.24, 0.02, 0.34), CREME)
			f.profil(DessinsCirque.losange(0.06, 0.1), 0.012,
				Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, -PI * 0.5),
				Vector3(0.0, 0.034, 0.0)), ROUGE)
		_:
			return false
	return true


static func _en(x: float, y: float, z: float, tour: float = 0.0,
		roulis: float = 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, tour) * Basis(Vector3.BACK, roulis), Vector3(x, y, z))


# --- Les murs ----------------------------------------------------------------------------

# Le mur commun : de la toile sombre, une plinthe de bois peinte, une barre dorée en haut.
static func _mur(f: FormesDecor) -> void:
	f.boite(_en(0.0, 0.0, -0.12), Vector3(3.99, 3.9, 0.74), ROUGE_SOMBRE)
	f.boite(_en(0.0, 0.0, 0.0), Vector3(4.0, 0.6, 1.0), VIOLET)
	f.boite(_en(0.0, 0.6, 0.0), Vector3(4.0, 0.1, 0.94), OR)
	f.boite(_en(0.0, 3.62, 0.0), Vector3(4.0, 0.38, 1.0), VIOLET)
	f.boite(_en(0.0, 3.52, 0.0), Vector3(4.0, 0.1, 0.94), OR)
	for i in 4:
		f.profil(DessinsCirque.etoile(0.17), 0.05, _en(-1.5 + 1.0 * i, 0.3, 0.5), OR)


# De la toile rayée, tendue, avec des festons qui pendent du haut.
static func _toile(f: FormesDecor) -> void:
	for i in 8:
		var couleur := ROUGE if i % 2 == 0 else CREME
		f.boite(_en(-1.75 + 0.5 * i, 0.7, 0.28), Vector3(0.5, 2.82, 0.08), couleur)
		var gauche := Vector3(-2.0 + 0.5 * i, 3.55, 0.46)
		f.triangle(gauche, gauche + Vector3(0.5, 0.0, 0.0), gauche + Vector3(0.25, -0.5, 0.0),
			Vector3.BACK, CREME if i % 2 == 0 else ROUGE)
	# Une déchirure recousue.
	f.profil(DessinsCirque.losange(0.1, 0.55), 0.04, _en(0.75, 1.9, 0.33, 0.0, 0.3), NUIT)
	for k in 4:
		f.boite(_en(0.87 - 0.1 * k, 1.5 + 0.24 * k, 0.36, 0.0, 0.3), Vector3(0.3, 0.05, 0.04), NUIT)


# Un lourd rideau de velours entrouvert : dans le noir, des yeux regardent.
static func _rideau(f: FormesDecor, lueur: FormesDecor) -> void:
	f.boite(_en(0.0, 0.7, 0.24), Vector3(1.5, 2.82, 0.06), NUIT)
	for cote: float in [-1.0, 1.0]:
		for i in 4:
			var x := cote * (0.52 + 0.4 * i)
			f.cone(Vector3(x, 0.7, 0.3), 0.24, 0.2, 2.82, 7, ROUGE if i % 2 == 0 else ROUGE.darkened(0.2))
		f.cone(Vector3(cote * 0.78, 1.55, 0.46), 0.3, 0.3, 0.14, 7, OR)
	for i in 5:
		f.cone(Vector3(-1.6 + 0.8 * i, 3.12, 0.4), 0.42, 0.42, 0.42, 7, ROUGE.lightened(0.05))
	for yeux: Vector2 in [Vector2(-0.08, 2.35), Vector2(0.12, 1.5)]:
		for cote: float in [-1.0, 1.0]:
			lueur.profil(DessinsCirque.losange(0.08, 0.05), 0.05,
				_en(yeux.x + cote * 0.12, yeux.y, 0.29, 0.0, cote * 0.5), BLANC)


# Des miroirs déformants dans des cadres dorés.
static func _miroirs(f: FormesDecor) -> void:
	for i in 3:
		var place := _en(-1.28 + 1.28 * i, 2.05, 0.3)
		var haut := 1.25 if i == 1 else 1.05
		f.profil(_ovale(0.56, haut + 0.12, 14), 0.12, place, OR)
		f.profil(_ovale(0.45, haut, 14), 0.15, place, MIROIR)
		f.profil(DessinsCirque.losange(0.07, haut * 0.6), 0.17,
			place * _en(-0.14, 0.15, 0.0, 0.0, -0.35), BLANC)
		f.profil(DessinsCirque.etoile(0.16), 0.14, place * _en(0.0, haut + 0.14, 0.02), OR)


static func _ovale(large: float, haut: float, cotes: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for k in cotes:
		var sens := Vector2.from_angle(TAU * k / cotes)
		points.append(Vector2(sens.x * large, sens.y * haut))
	return points


# --- Les piliers -------------------------------------------------------------------------

# Le pied d'un mât de chapiteau : un gros socle étoilé, un fût rayé, une couronne d'ampoules.
static func _mat(f: FormesDecor, lueur: FormesDecor) -> void:
	f.cone(Vector3.ZERO, 0.85, 0.75, 0.5, 8, VIOLET)
	f.cone(Vector3(0.0, 0.5, 0.0), 0.78, 0.78, 0.1, 8, OR)
	DessinsCirque.fut_raye(f, Vector3(0.0, 0.6, 0.0), 0.5, 0.44, 1.9, 10, ROUGE, CREME)
	f.cone(Vector3(0.0, 2.5, 0.0), 0.72, 0.72, 0.3, 8, VIOLET)
	f.cone(Vector3(0.0, 2.8, 0.0), 0.72, 0.1, 0.4, 8, OR)
	for k in 8:
		var sens := Vector2.from_angle(TAU * (k + 0.5) / 8.0) * 0.72
		lueur.boite(_en(sens.x, 2.58, sens.y), Vector3(0.13, 0.14, 0.13), BLANC, 0.7)
	f.profil(DessinsCirque.etoile(0.26), 0.08, _en(0.0, 0.26, 0.77), OR)


# La caisse d'un magicien, percée d'épées.
static func _caisse_magique(f: FormesDecor) -> void:
	f.boite(_en(0.0, 0.0, 0.0), Vector3(1.5, 0.25, 1.5), OR.darkened(0.25))
	f.boite(_en(0.0, 0.25, 0.0), Vector3(1.32, 2.2, 1.32), VIOLET)
	f.boite(_en(0.0, 2.45, 0.0), Vector3(1.5, 0.2, 1.5), OR)
	f.boite(_en(0.0, 2.65, 0.0), Vector3(1.1, 0.3, 1.1), VIOLET, 0.5)
	for cote: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			f.boite(_en(cote * 0.64, 0.25, z * 0.64), Vector3(0.14, 2.2, 0.14), OR)
	f.profil(DessinsCirque.etoile(0.46), 0.08, _en(0.0, 1.5, 0.67), OR)
	f.profil(DessinsCirque.disque(0.16, 8), 0.1, _en(0.0, 1.5, 0.68), NUIT)
	for epee: Array in [[0.55, 0.35], [1.1, -0.25], [1.95, 0.2]]:
		var haut: float = epee[0]
		var place := Transform3D(Basis(Vector3.BACK, PI * 0.5 + float(epee[1])),
			Vector3(1.05, 0.35 + haut, 0.1))
		f.boite(place, Vector3(0.09, 2.1, 0.04), MIROIR, 0.3)
		f.boite(place * _en(0.0, -0.05, 0.0), Vector3(0.36, 0.07, 0.1), OR)
		f.boite(place * _en(0.0, -0.3, 0.0), Vector3(0.07, 0.26, 0.07), ROUGE_SOMBRE)


# --- La porte ----------------------------------------------------------------------------

# Une gigantesque bouche de clown : on entre entre ses dents. Une langue de tapis rouge sort.
static func _porte(f: FormesDecor, lueur: FormesDecor, grille: FormesDecor) -> void:
	f.profil(FormesDecor.dessin_plein_cintre(1.8, 1.65, 0.3, 0.2), 0.75, _en(0.0, 0.0, 0.0), ROUGE)
	# Le visage : tout autour de la bouche, puis les joues et le front.
	f.profil(FormesDecor.dessin_plein_cintre(2.3, 1.75, 0.42, 0.55), 0.5, _en(0.0, 0.0, -0.08), IVOIRE)
	for cote: float in [-1.0, 1.0]:
		f.boule(Vector3(cote * 1.42, 1.35, 0.12), Vector3(0.38, 0.42, 0.3), ROUGE.lightened(0.2),
			0.0, true)
		for k in 3:
			f.boule(Vector3(cote * (1.5 - 0.12 * k), 2.2 + 0.42 * k, -0.1),
				Vector3.ONE * (0.48 - 0.04 * k), VIOLET if k == 1 else VIOLET.lightened(0.12), 0.0, true)
		var oeil := _en(cote * 0.62, 3.02, 0.2)
		f.profil(DessinsCirque.losange(0.22, 0.34), 0.14, oeil, NUIT)
		lueur.profil(DessinsCirque.disque(0.15, 8), 0.2, oeil, BLANC)
	f.boite(_en(0.0, 2.7, -0.08), Vector3(2.3, 0.8, 0.5), IVOIRE, 0.72)
	f.boule(Vector3(0.0, 2.75, 0.36), Vector3(0.3, 0.3, 0.3), ROUGE, 0.0, true)
	# Les dents du haut suivent l'arc de la bouche.
	for k in 7:
		var angle := PI * (k + 1) / 8.0
		var sens := Vector2.from_angle(angle)
		f.boite(_en(sens.x * 0.9, 1.65 + sens.y * 0.9, 0.3, 0.0, angle + PI * 0.5),
			Vector3(0.24, 0.26, 0.12), IVOIRE.lightened(0.3), 0.6)
	# Un petit chapeau de travers.
	var chapeau := _en(-0.42, 3.44, -0.05, 0.0, 0.25)
	f.cone(Vector3.ZERO, 0.44, 0.44, 0.08, 9, NUIT, chapeau)
	f.cone(Vector3(0.0, 0.08, 0.0), 0.26, 0.3, 0.4, 9, NUIT, chapeau)
	f.cone(Vector3(0.0, 0.1, 0.0), 0.29, 0.29, 0.12, 9, ROUGE, chapeau)
	# Les dents du bas, qui se baissent quand la porte s'ouvre.
	for i in 6:
		var haut := 1.35 if i in [0, 5] else 1.0
		grille.boite(_en(-0.75 + 0.3 * i, 0.0, 0.05), Vector3(0.27, haut, 0.2), IVOIRE, 0.7)
	for i in 5:
		grille.boite(_en(-0.6 + 0.3 * i, 1.35, 0.0), Vector3(0.05, 0.9, 0.05), FER)


# --- Ce qui s'accroche ou se dresse ------------------------------------------------------

static func _fanions(f: FormesDecor, lueur: FormesDecor) -> void:
	DessinsCirque.guirlande(f, lueur, Vector3(-1.9, 3.3, 0.14), Vector3(1.9, 3.3, 0.14), 0.3, 1, 0.1)
	var couleurs: Array[Color] = [ROUGE, OR, TURQUOISE, CREME]
	for i in 7:
		var part := (i + 0.5) / 7.0
		var x := lerpf(-1.8, 1.8, part)
		var haut := 3.3 - 1.2 * part * (1.0 - part)
		f.triangle(Vector3(x - 0.2, haut, 0.15), Vector3(x + 0.2, haut, 0.15),
			Vector3(x, haut - 0.45, 0.17), Vector3.BACK, couleurs[i % 4])


# Un grand masque de clown accroché au mur, qui sourit trop.
static func _masque(f: FormesDecor, lueur: FormesDecor) -> void:
	var place := _en(0.0, 2.15, 0.05)
	DessinsCirque.clown(f, lueur, place, 0.75)
	DessinsCirque.sourire(f, place * _en(0.0, -0.2, 0.47), 0.95, 0.36)


# Une affiche de cirque un peu arrachée : une étoile et une silhouette à haut-de-forme.
static func _affiche(f: FormesDecor) -> void:
	f.boite(_en(0.0, 1.1, 0.02, 0.0, 0.03), Vector3(1.3, 1.9, 0.04), CREME)
	f.boite(_en(0.0, 1.2, 0.04, 0.0, 0.03), Vector3(1.14, 1.7, 0.03), TURQUOISE)
	f.profil(DessinsCirque.etoile(0.55, 8, 0.72), 0.03, _en(-0.02, 2.05, 0.07), OR)
	f.profil(DessinsCirque.disque(0.2, 9), 0.03, _en(-0.02, 2.0, 0.09), NUIT)
	f.boite(_en(-0.02, 2.14, 0.09), Vector3(0.52, 0.05, 0.03), NUIT)
	f.boite(_en(-0.02, 2.16, 0.09), Vector3(0.32, 0.3, 0.03), NUIT)
	f.boite(_en(-0.02, 1.35, 0.08), Vector3(0.9, 0.16, 0.03), ROUGE)


# Un lampadaire rayé comme un sucre d'orge, et sa boule allumée.
static func _lampadaire(f: FormesDecor, lueur: FormesDecor) -> void:
	f.cone(Vector3.ZERO, 0.32, 0.2, 0.28, 8, VIOLET)
	for i in 6:
		f.cone(Vector3(0.0, 0.28 + 0.29 * i, 0.0), 0.085, 0.085, 0.29, 6, ROUGE if i % 2 == 0 else CREME)
	f.cone(Vector3(0.0, 2.02, 0.0), 0.2, 0.2, 0.08, 8, OR)
	lueur.boule(Vector3(0.0, 2.32, 0.0), Vector3(0.23, 0.23, 0.23), BLANC, 0.0, true)
	f.cone(Vector3(0.0, 2.52, 0.0), 0.16, 0.0, 0.3, 6, OR)


# --- Les objets --------------------------------------------------------------------------

# Un gros ballon d'équilibriste, à étoiles.
static func _ballon(f: FormesDecor) -> void:
	f.boule(Vector3(0.0, 0.62, 0.0), Vector3(0.62, 0.62, 0.62), TURQUOISE, 0.0, true)
	f.cone(Vector3(0.0, 0.5, 0.0), 0.64, 0.64, 0.24, 12, CREME)
	for k in 5:
		var tour := _en(0.0, 0.62, 0.0, TAU * k / 5.0)
		f.profil(DessinsCirque.etoile(0.15), 0.05, tour * _en(0.0, 0.0, 0.64), ROUGE)


# Une boîte à surprise ouverte : un clown à ressort en sort.
static func _boite_surprise(f: FormesDecor, lueur: FormesDecor) -> void:
	f.boite(_en(0.0, 0.0, 0.0, 0.25), Vector3(0.8, 0.7, 0.8), VIOLET)
	f.boite(_en(0.0, 0.7, 0.0, 0.25), Vector3(0.88, 0.08, 0.88), OR)
	f.profil(DessinsCirque.etoile(0.24), 0.05, _en(0.0, 0.35, 0.0, 0.25) * _en(0.0, 0.0, 0.41), OR)
	var couvercle := Basis(Vector3.UP, 0.25) * Basis(Vector3.RIGHT, -1.1)
	f.boite(Transform3D(couvercle, Vector3(-0.1, 0.78, -0.4)), Vector3(0.84, 0.07, 0.84), OR)
	var chemin := PackedVector3Array()
	var rayons := PackedFloat32Array()
	for k in 25:
		var sens := Vector2.from_angle(TAU * k / 8.0) * 0.17
		chemin.append(Vector3(sens.x + 0.004 * k, 0.75 + 0.026 * k, sens.y))
		rayons.append(0.035)
	f.tube(chemin, rayons, 4, FER.lightened(0.3))
	DessinsCirque.clown(f, lueur, _en(0.1, 1.62, 0.0, 0.1), 0.3)


# La cage d'un fauve sur ses roues : dedans, il n'y a plus que deux yeux.
static func _cage(f: FormesDecor, lueur: FormesDecor) -> void:
	f.boite(_en(0.0, 0.32, 0.0), Vector3(1.9, 0.22, 1.15), ROUGE)
	f.boite(_en(0.0, 1.62, 0.0), Vector3(1.9, 0.2, 1.15), ROUGE)
	f.boite(_en(0.0, 1.82, 0.0), Vector3(1.7, 0.18, 0.95), OR, 0.7)
	f.boite(_en(0.0, 0.54, -0.2), Vector3(1.7, 1.08, 0.6), NUIT)
	for i in 7:
		f.boite(_en(-0.84 + 0.28 * i, 0.54, 0.5), Vector3(0.06, 1.1, 0.06), OR)
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(cote * 0.86, 0.54, -0.5), Vector3(0.1, 1.1, 0.1), OR)
		for z: float in [-0.62, 0.62]:
			var roue := _en(cote * 0.62, 0.3, z)
			f.profil(DessinsCirque.disque(0.3, 10), 0.1, roue, OR)
			f.profil(DessinsCirque.etoile(0.22, 6), 0.14, roue, ROUGE)
		lueur.profil(DessinsCirque.losange(0.1, 0.06), 0.05, _en(cote * 0.16 - 0.2, 1.05, 0.13), BLANC)


# Un cheval de manège sur sa barre torsadée, la peinture écaillée.
static func _cheval(f: FormesDecor) -> void:
	f.cone(Vector3.ZERO, 0.45, 0.4, 0.15, 9, VIOLET)
	f.cone(Vector3(0.0, 0.15, 0.0), 0.045, 0.045, 2.1, 6, OR)
	f.boule(Vector3(0.0, 2.3, 0.0), Vector3(0.1, 0.1, 0.1), OR)
	f.boule(Vector3(0.0, 1.05, 0.0), Vector3(0.56, 0.3, 0.27), IVOIRE, 0.0, true)
	f.tube(PackedVector3Array([
		Vector3(0.36, 1.1, 0.0), Vector3(0.62, 1.42, 0.0), Vector3(0.72, 1.65, 0.0),
	]), PackedFloat32Array([0.21, 0.15, 0.13]), 6, IVOIRE)
	f.tube(PackedVector3Array([
		Vector3(0.66, 1.72, 0.0), Vector3(0.88, 1.6, 0.0), Vector3(1.04, 1.44, 0.0),
	]), PackedFloat32Array([0.14, 0.12, 0.08]), 6, IVOIRE)
	for k in 5:
		f.boite(_en(0.28 + 0.1 * k, 1.22 + 0.13 * k, 0.0, 0.0, 0.7), Vector3(0.18, 0.2, 0.08), ROUGE)
	f.boite(_en(-0.05, 1.28, 0.0), Vector3(0.36, 0.1, 0.46), ROUGE)
	f.boite(_en(-0.05, 0.98, 0.0), Vector3(0.3, 0.3, 0.58), VIOLET)
	for jambe: Array in [
		[0.4, 0.14, 0.75], [0.36, -0.14, 0.3], [-0.42, 0.14, -0.7], [-0.4, -0.14, -0.3],
	]:
		var x: float = jambe[0]
		var penche: float = jambe[2]
		f.tube(PackedVector3Array([
			Vector3(x, 0.95, jambe[1]), Vector3(x + penche * 0.35, 0.68, jambe[1]),
			Vector3(x + penche * 0.2, 0.4, jambe[1]),
		]), PackedFloat32Array([0.1, 0.07, 0.06]), 5, IVOIRE)
	f.tube(PackedVector3Array([
		Vector3(-0.5, 1.15, 0.0), Vector3(-0.74, 1.05, 0.0), Vector3(-0.8, 0.7, 0.0),
	]), PackedFloat32Array([0.07, 0.1, 0.02]), 5, ROUGE)


# Le canon de l'homme-canon, sur ses deux roues.
static func _canon(f: FormesDecor) -> void:
	var fut := Transform3D(Basis(Vector3.BACK, -0.95), Vector3(-0.35, 0.55, 0.0))
	f.cone(Vector3(0.0, -0.3, 0.0), 0.36, 0.33, 1.5, 10, TURQUOISE, fut)
	f.cone(Vector3(0.0, 1.1, 0.0), 0.4, 0.4, 0.16, 10, OR, fut)
	f.cone(Vector3(0.0, 0.35, 0.0), 0.38, 0.38, 0.12, 10, OR, fut)
	f.cone(Vector3(0.0, 1.2, 0.0), 0.27, 0.27, 0.07, 10, NUIT, fut)
	f.boule(Vector3(0.0, -0.32, 0.0), Vector3(0.33, 0.22, 0.33), TURQUOISE, 0.0, true, fut)
	f.boite(_en(-0.1, 0.24, 0.0), Vector3(1.3, 0.18, 0.5), BOIS)
	for z: float in [-0.42, 0.42]:
		f.profil(DessinsCirque.disque(0.4, 10), 0.1, _en(0.05, 0.4, z), ROUGE)
		f.profil(DessinsCirque.etoile(0.32, 6, 0.5), 0.14, _en(0.05, 0.4, z), OR)
