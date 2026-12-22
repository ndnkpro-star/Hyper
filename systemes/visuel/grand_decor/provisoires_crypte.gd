# provisoires_crypte.gd
# Les pièces provisoires de la Crypte (voir PiecesProvisoires) : le portail en ogive et sa herse,
# les vitraux, les arcs brisés, les départs de voûte, les colonnes torsadées et les gargouilles.
class_name ProvisoiresCrypte
extends RefCounted

const PIERRE := Color(0.46, 0.42, 0.58)
const PIERRE_SOMBRE := Color(0.34, 0.31, 0.45)
const FER := Color(0.2, 0.19, 0.26)
const COULEUR_OS := Color(0.86, 0.83, 0.74)


static func creer(nom: String) -> Dictionary:
	var f := FormesDecor.new()
	match nom:
		"porte_crypte":
			var grille := FormesDecor.new()
			_porte(f, grille)
			return {"": f, "Grille": grille}
		"vitrail_a", "vitrail_b", "vitrail_c":
			var verre := FormesDecor.new()
			_vitrail(f, verre)
			return {"": f, "Verre": verre}
		"arc_ogive":
			_arc(f)
		"depart_voute":
			_depart_de_voute(f)
		"colonne_torsadee":
			_colonne_torsadee(f)
		"gargouille_a":
			_gargouille(f, false)
		"gargouille_b":
			_gargouille(f, true)
		_:
			return {}
	return {"": f}


static func _en(x: float, y: float, z: float, tour: float = 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, tour), Vector3(x, y, z))


static func _porte(f: FormesDecor, grille: FormesDecor) -> void:
	f.profil(FormesDecor.dessin_ogive(1.8, 1.05, 0.5), 0.7, _en(0.0, 0.0, 0.0), PIERRE)
	f.profil(FormesDecor.dessin_ogive(2.05, 1.05, 0.16), 0.9, _en(0.0, 0.0, 0.0), PIERRE_SOMBRE)
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(cote * 1.2, 0.0, 0.0), Vector3(0.74, 0.4, 1.0), PIERRE_SOMBRE)
		f.boite(_en(cote * 1.2, 1.0, 0.0), Vector3(0.7, 0.16, 0.98), PIERRE_SOMBRE)
		# Un crâne et un cierge éteint, au pied de chaque côté.
		var crane := Vector3(cote * 1.62, 0.18, 0.5)
		f.boule(crane, Vector3(0.2, 0.19, 0.21), COULEUR_OS, 0.0, true)
		f.boite(_en(crane.x, 0.02, crane.z + 0.12), Vector3(0.18, 0.12, 0.14), COULEUR_OS)
		for oeil: float in [-0.07, 0.07]:
			f.boule(crane + Vector3(oeil, 0.02, 0.17), Vector3(0.05, 0.06, 0.04),
			Color(0.1, 0.07, 0.12))
		f.cone(Vector3(cote * 1.95, 0.0, 0.3), 0.08, 0.07, 0.42, 6, COULEUR_OS)
	f.boule(Vector3(0.0, 3.55, 0.0), Vector3(0.16, 0.24, 0.16), PIERRE_SOMBRE)
	# La herse : elle suit la forme de l'ogive.
	for i in 5:
		var x := -0.68 + 0.34 * i
		var haut := 1.05 + sqrt(maxf(1.8 * 1.8 - pow(0.9 + absf(x), 2.0), 0.0))
		grille.boite(_en(x, 0.12, 0.0), Vector3(0.08, haut - 0.12, 0.08), FER)
		grille.cone(Vector3(x, 0.12, 0.0), 0.06, 0.0, -0.12, 4, FER)
	for y: float in [0.55, 1.15, 1.75]:
		grille.boite(_en(0.0, y, 0.0), Vector3(1.75 if y < 1.5 else 1.3, 0.08, 0.1), FER)


# Un cadre de pierre en ogive et sa plaque de verre (l'image a la même forme).
static func _vitrail(f: FormesDecor, verre: FormesDecor) -> void:
	f.profil(FormesDecor.dessin_ogive(1.32, 1.17, 0.15), 0.3, _en(0.0, 0.3, 0.1), PIERRE)
	f.boite(_en(0.0, 0.18, 0.12), Vector3(1.8, 0.16, 0.42), PIERRE_SOMBRE)
	var blanc: Array[Color] = [Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE]
	verre.image(Vector3(-0.72, 2.66, 0.1), Vector3(0.72, 2.66, 0.1), Vector3(0.72, 0.3, 0.1),
		Vector3(-0.72, 0.3, 0.1), Rect2(0.0, 0.0, 1.0, 1.0), blanc)


# Un grand arc brisé, cassé d'un côté : il manque un morceau entre la pointe et la pile de droite.
static func _arc(f: FormesDecor) -> void:
	var dedans := FormesDecor._ligne_ogive(2.0, 0.75)
	var dehors := FormesDecor._ligne_ogive(2.5, 0.75)
	for i in dedans.size() - 1:
		if i >= 9 and i <= 11:
			continue
		var pierre := PackedVector2Array([dedans[i], dedans[i + 1], dehors[i + 1], dehors[i]])
		f.profil(pierre, 0.7 if i % 2 == 0 else 0.78, _en(0.0, 0.0, 0.0),
			PIERRE if i % 2 == 0 else PIERRE_SOMBRE)
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(cote * 2.25, 0.0, 0.0), Vector3(0.72, 0.4, 0.95), PIERRE_SOMBRE)
		f.boite(_en(cote * 2.25, 2.6 if cote < 0.0 else 0.7, 0.0), Vector3(0.66, 0.16, 0.9),
				PIERRE_SOMBRE)


# Une demi-colonne contre le mur, d'où partent trois nervures cassées net.
static func _depart_de_voute(f: FormesDecor) -> void:
	f.boite(_en(0.0, 0.0, 0.22), Vector3(0.95, 0.35, 0.7), PIERRE_SOMBRE)
	f.cone(Vector3(0.0, 0.35, 0.15), 0.34, 0.3, 2.45, 8, PIERRE)
	f.boite(_en(0.0, 2.8, 0.2), Vector3(0.95, 0.26, 0.75), PIERRE_SOMBRE)
	f.tube(PackedVector3Array([
		Vector3(0.0, 3.0, 0.2), Vector3(0.0, 3.7, 0.4), Vector3(0.0, 4.2, 0.85),
		Vector3(0.0, 4.5, 1.45)
	]), PackedFloat32Array([0.26, 0.24, 0.22, 0.21]), 6, PIERRE)
	for cote: float in [-1.0, 1.0]:
		f.tube(PackedVector3Array([
			Vector3(cote * 0.12, 3.0, 0.2), Vector3(cote * 0.5, 3.6, 0.35),
			Vector3(cote * 1.0, 4.0, 0.6)
		]), PackedFloat32Array([0.18, 0.17, 0.15]), 6, PIERRE_SOMBRE)


# Le fût tourne sur lui-même en montant : 4 bosses qui s'enroulent.
static func _colonne_torsadee(f: FormesDecor) -> void:
	f.boite(_en(0.0, 0.0, 0.0), Vector3(1.5, 0.3, 1.5), PIERRE_SOMBRE)
	f.boite(_en(0.0, 0.3, 0.0), Vector3(1.24, 0.16, 1.24), PIERRE)
	f.boite(_en(0.0, 2.54, 0.0), Vector3(1.24, 0.16, 1.24), PIERRE)
	f.boite(_en(0.0, 2.7, 0.0), Vector3(1.5, 0.3, 1.5), PIERRE_SOMBRE)
	var etages := 12
	var cotes := 16
	var anneaux: Array[PackedVector3Array] = []
	for etage in etages + 1:
		var part := float(etage) / etages
		var anneau := PackedVector3Array()
		for k in cotes:
			var angle := TAU * k / cotes
			var rayon := 0.46 + 0.1 * cos(4.0 * angle)
			var tourne := angle + part * PI * 1.25
			anneau.append(Vector3(cos(tourne) * rayon, 0.46 + part * 2.08, sin(tourne) * rayon))
		anneaux.append(anneau)
	for etage in etages:
		for k in cotes:
			var s := (k + 1) % cotes
			var a := anneaux[etage][k]
			var b := anneaux[etage][s]
			var c := anneaux[etage + 1][s]
			var d := anneaux[etage + 1][k]
			var vers := (a + c) * Vector3(1.0, 0.0, 1.0)
			# Une bosse sur deux est plus claire : la torsade se lit de loin.
			var couleur := PIERRE if floori(k / 4.0) % 2 == 0 else PIERRE_SOMBRE.lightened(0.08)
			# Le fût tourne : on coupe chaque carré de b à d (la diagonale la plus courte).
			f.carre(b, c, d, a, vers, couleur)


static func _gargouille(f: FormesDecor, ailes: bool) -> void:
	f.boite(_en(0.0, 0.0, 0.0), Vector3(0.8, 0.16, 0.9), PIERRE_SOMBRE)
	f.boule(Vector3(0.0, 0.5, -0.1), Vector3(0.32, 0.36, 0.42), PIERRE_SOMBRE, 0.06)
	f.boule(Vector3(0.0, 0.74, 0.46), Vector3(0.22, 0.21, 0.25), PIERRE)
	f.boite(_en(0.0, 0.58, 0.68), Vector3(0.2, 0.14, 0.24), PIERRE)
	for cote: float in [-1.0, 1.0]:
		f.cone(Vector3(cote * 0.13, 0.88, 0.4), 0.06, 0.0, 0.26, 4, COULEUR_OS)
		f.boule(Vector3(cote * 0.1, 0.8, 0.66), Vector3(0.045, 0.045, 0.04), Color(1.0, 0.55, 0.2))
		f.tube(PackedVector3Array([Vector3(cote * 0.24, 0.55, 0.2),
		Vector3(cote * 0.32, 0.16, 0.4)]),
			PackedFloat32Array([0.12, 0.08]), 5, PIERRE)
		f.boule(Vector3(cote * 0.3, 0.32, -0.2), Vector3(0.16, 0.22, 0.26), PIERRE)
		var bout := Vector3(cote * 0.85, 1.35, -0.35) if ailes else Vector3(cote * 0.36, 1.05, -0.5)
		var epaule := Vector3(cote * 0.16, 0.78, -0.1)
		f.triangle(epaule, bout, Vector3(cote * 0.42, 0.45, -0.5), Vector3(0.0, 0.4, 1.0), PIERRE)
		f.triangle(epaule, bout, Vector3(cote * 0.42, 0.45, -0.5), Vector3(0.0, -0.4, -1.0),
				PIERRE_SOMBRE)
