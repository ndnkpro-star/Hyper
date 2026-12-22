# provisoires_ruines.gd
# Les pièces provisoires des Ruines (voir PiecesProvisoires) : la porte de pierre moussue, le temple
# effondré, les statues, les fresques, l'arbre géant et ses racines, le bassin.
class_name ProvisoiresRuines
extends RefCounted

const PIERRE := Color(0.68, 0.66, 0.6)
const PIERRE_SOMBRE := Color(0.55, 0.54, 0.5)
const MOUSSE := Color(0.42, 0.56, 0.22)
const ECORCE := Color(0.42, 0.3, 0.2)
const FEUILLES: Array[Color] = [Color(0.3, 0.5, 0.18), Color(0.38, 0.58, 0.2),
	Color(0.47, 0.64, 0.24)]


static func creer(nom: String) -> Dictionary:
	var f := FormesDecor.new()
	match nom:
		"porte_ruines":
			_porte(f)
		"fronton_temple":
			_temple(f)
		"colonne_couchee":
			_colonne_couchee(f)
		"statue_gardien_a":
			_statue(f)
		"statue_gardien_b":
			_statue_brisee(f)
		"fresque_a", "fresque_b":
			return {"Fresque": _fresque(f)}
		"arbre_geant":
			var feuillage := FormesDecor.new()
			_arbre(f, feuillage)
			return {"": f, "Feuillage": feuillage}
		"racine_mur":
			_racine_mur(f)
		"racine_sol_a":
			_racine_sol(f, 0.55)
		"racine_sol_b":
			_racine_sol(f, -0.8)
		"margelle_droite":
			f.boite(_en(-0.5, 0.0, 0.0), Vector3(0.97, 0.15, 0.5), PIERRE)
			f.boite(_en(0.5, 0.0, 0.0), Vector3(0.95, 0.13, 0.46), PIERRE_SOMBRE)
		"margelle_angle":
			f.boite(_en(0.0, 0.0, 0.0), Vector3(0.54, 0.19, 0.54), PIERRE)
		"nenuphar_a":
			_nenuphar(f, false)
		"nenuphar_b":
			_nenuphar(f, true)
		"roseaux":
			_roseaux(f)
		_:
			return {}
	return {"": f}


static func _en(x: float, y: float, z: float, tour: float = 0.0,
		roulis: float = 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, tour) * Basis(Vector3.BACK, roulis), Vector3(x, y, z))


# Deux piles de pierres un peu de travers, un arc de 7 pierres, de la mousse et du lierre.
static func _porte(f: FormesDecor) -> void:
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(cote * 1.22, 0.0, 0.0, 0.05 * cote), Vector3(0.68, 0.62, 0.9), PIERRE_SOMBRE)
		f.boite(_en(cote * 1.2, 0.62, 0.02, -0.07), Vector3(0.6, 0.56, 0.84), PIERRE)
		f.boite(_en(cote * 1.22, 1.18, 0.0, 0.06), Vector3(0.64, 0.56, 0.86), PIERRE_SOMBRE)
	for i in 7:
		var debut := PI * i / 7.0 + 0.012
		var fin := PI * (i + 1) / 7.0 - 0.012
		var pierre := PackedVector2Array([
			Vector2.from_angle(debut) * 0.9, Vector2.from_angle(debut) * 1.52,
			Vector2.from_angle(fin) * 1.52, Vector2.from_angle(fin) * 0.9,
		])
		var couleur := PIERRE if i % 2 == 0 else PIERRE_SOMBRE
		f.profil(pierre, 0.84 + 0.08 * (i % 3), _en(0.0, 1.74, 0.0), couleur)
	for place: Vector3 in [Vector3(-0.8, 2.98, 0.1), Vector3(0.1, 3.24, -0.05),
		Vector3(1.05, 2.72, 0.12)]:
		f.boule(place, Vector3(0.42, 0.12, 0.4), MOUSSE, 0.12)
	var lierre := PackedVector3Array([
		Vector3(1.1, 2.8, 0.45), Vector3(1.22, 2.1, 0.5), Vector3(1.12, 1.4, 0.5),
		Vector3(1.25, 0.8, 0.49)
	])
	f.tube(lierre, PackedFloat32Array([0.06, 0.05, 0.04, 0.02]), 5, MOUSSE.darkened(0.25))
	for i in 7:
		var place := lierre[mini(i / 2, 3)] + Vector3(sin(i * 2.4) * 0.16, -0.16 * (i % 2), 0.05)
		f.boule(place, Vector3(0.15, 0.13, 0.07), MOUSSE, 0.1)
	f.boite(_en(-1.75, 0.0, 0.55, 0.6), Vector3(0.45, 0.3, 0.4), PIERRE)
	f.boite(_en(1.7, 0.0, 0.7, -0.4), Vector3(0.34, 0.22, 0.32), PIERRE_SOMBRE)


# Des marches, 5 colonnes (2 cassées), un morceau de fronton encore debout.
static func _temple(f: FormesDecor) -> void:
	for i in 3:
		var marche := Vector3(10.0 - 0.7 * i, 0.3, 3.0 - 0.4 * i)
		f.boite(_en(0.0, 0.3 * i, 0.0), marche, PIERRE if i % 2 == 0 else PIERRE_SOMBRE)
	var hauteurs: Array[float] = [3.3, 3.3, 3.3, 1.9, 0.9]
	for i in 5:
		var x := -3.8 + 1.9 * i
		f.boite(_en(x, 0.9, 0.0), Vector3(1.0, 0.22, 1.0), PIERRE_SOMBRE)
		f.cone(Vector3(x, 1.1, 0.0), 0.42, 0.36, hauteurs[i], 9, PIERRE)
		if hauteurs[i] > 3.0:
			f.boite(_en(x, 4.3, 0.0), Vector3(1.0, 0.2, 1.0), PIERRE_SOMBRE)
	f.boite(_en(-1.75, 4.5, 0.0), Vector3(5.5, 0.55, 1.35), PIERRE)
	var fronton := PackedVector2Array([
		Vector2(-4.8, 0.0), Vector2(1.0, 0.0), Vector2(0.55, 0.62), Vector2(0.75, 0.95),
		Vector2(0.1, 1.2), Vector2(0.0, 1.75), Vector2(-0.35, 1.68),
	])
	f.profil(fronton, 1.2, _en(0.0, 5.05, 0.0), PIERRE_SOMBRE)
	f.profil(PackedVector2Array([Vector2(-3.3, 0.18), Vector2(-0.2, 0.18), Vector2(-0.3, 1.2)]),
			1.3,
		_en(0.0, 5.05, 0.0), PIERRE)
	f.boite(_en(3.1, 0.6, 1.5, 0.5, 0.25), Vector3(1.7, 0.6, 1.0), PIERRE)
	f.boite(_en(4.6, 0.0, 1.9, -0.3, 0.1), Vector3(0.9, 0.55, 0.8), PIERRE_SOMBRE)
	for place: Vector3 in [Vector3(-3.2, 5.15, 0.6), Vector3(-0.9, 5.1, 0.6),
		Vector3(3.0, 1.35, 1.4),
			Vector3(1.9, 3.0, 0.0), Vector3(-4.2, 0.95, 0.9)]:
		f.boule(place, Vector3(0.65, 0.14, 0.45), MOUSSE, 0.15)


static func _colonne_couchee(f: FormesDecor) -> void:
	var bouts: Array[Vector4] = [
		Vector4(-2.2, -0.85, 0.0, 0.0), Vector4(-0.72, 0.62, 0.1, 0.05),
		Vector4(0.85, 1.9, -0.12, 0.12)
	]
	for i in 3:
		var chemin := PackedVector3Array([
			Vector3(bouts[i].x, 0.42, bouts[i].z), Vector3(bouts[i].y, 0.42, bouts[i].w)
		])
		f.tube(chemin, PackedFloat32Array([0.45, 0.43]), 9, PIERRE if i != 1 else PIERRE_SOMBRE)
	f.boite(_en(2.15, 0.0, 0.1, 0.12), Vector3(0.24, 0.92, 0.92), PIERRE_SOMBRE)
	f.boule(Vector3(-1.4, 0.86, 0.0), Vector3(0.5, 0.1, 0.28), MOUSSE, 0.12)


# Un gardien de pierre sur son socle, l'épée plantée devant lui, un bras cassé.
static func _statue(f: FormesDecor) -> void:
	f.boite(_en(0.0, 0.0, 0.0), Vector3(1.4, 0.25, 1.2), PIERRE_SOMBRE)
	f.boite(_en(0.0, 0.25, 0.0), Vector3(1.1, 0.5, 0.95), PIERRE)
	f.cone(Vector3(0.0, 0.75, 0.0), 0.46, 0.3, 1.1, 8, PIERRE_SOMBRE)
	f.cone(Vector3(0.0, 1.8, 0.0), 0.32, 0.48, 0.62, 8, PIERRE)
	f.boule(Vector3(0.46, 2.36, 0.0), Vector3(0.24, 0.2, 0.24), PIERRE)
	f.boule(Vector3(-0.46, 2.36, 0.0), Vector3(0.26, 0.2, 0.26), PIERRE)
	f.boule(Vector3(0.0, 2.72, 0.02), Vector3(0.26, 0.32, 0.27), PIERRE, 0.0, true)
	f.boite(_en(0.0, 2.72, 0.02), Vector3(0.1, 0.42, 0.5), PIERRE_SOMBRE)
	f.boite(_en(0.0, 2.62, 0.24), Vector3(0.34, 0.08, 0.06), Color(0.2, 0.2, 0.2))
	f.tube(PackedVector3Array([Vector3(-0.5, 2.3, 0.05), Vector3(-0.42, 1.85, 0.4),
	Vector3(0.0, 1.9, 0.55)]),
		PackedFloat32Array([0.15, 0.12, 0.1]), 6, PIERRE)
	f.tube(PackedVector3Array([Vector3(0.52, 2.3, 0.0), Vector3(0.62, 2.0, 0.05)]),
		PackedFloat32Array([0.15, 0.13]), 6, PIERRE_SOMBRE)
	f.boite(_en(0.0, 0.75, 0.56), Vector3(0.16, 1.05, 0.06), PIERRE_SOMBRE)
	f.boite(_en(0.0, 1.8, 0.56), Vector3(0.44, 0.08, 0.1), PIERRE)
	f.boule(Vector3(-0.42, 2.54, 0.0), Vector3(0.26, 0.08, 0.24), MOUSSE, 0.15)
	f.boule(Vector3(0.3, 0.76, 0.3), Vector3(0.3, 0.07, 0.2), MOUSSE, 0.15)


static func _statue_brisee(f: FormesDecor) -> void:
	f.boite(_en(-0.25, 0.0, -0.1), Vector3(1.4, 0.25, 1.2), PIERRE_SOMBRE)
	f.boite(_en(-0.25, 0.25, -0.1), Vector3(1.1, 0.5, 0.95), PIERRE)
	f.cone(Vector3(-0.25, 0.75, -0.1), 0.46, 0.36, 0.75, 8, PIERRE_SOMBRE)
	var tete := Transform3D(Basis(Vector3(0.6, 0.3, 0.7).normalized(), 1.2),
		Vector3(0.72, 0.36, 0.45))
	f.boule(Vector3.ZERO, Vector3(0.4, 0.48, 0.4), PIERRE, 0.0, true, tete)
	f.boite(tete * _en(0.0, -0.1, 0.36), Vector3(0.5, 0.1, 0.1), Color(0.2, 0.2, 0.2))
	f.boite(tete * _en(0.0, -0.05, 0.0), Vector3(0.13, 0.62, 0.72), PIERRE_SOMBRE)
	f.boule(Vector3(-0.3, 1.5, -0.1), Vector3(0.3, 0.09, 0.28), MOUSSE, 0.15)


static func _fresque(f: FormesDecor) -> FormesDecor:
	var blanc: Array[Color] = [Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE]
	f.image(Vector3(-1.2, 2.5, 0.09), Vector3(1.2, 2.5, 0.09), Vector3(1.2, 0.7, 0.09),
		Vector3(-1.2, 0.7, 0.09), Rect2(0.0, 0.0, 1.0, 1.0), blanc)
	return f


static func _arbre(f: FormesDecor, feuillage: FormesDecor) -> void:
	f.tube(PackedVector3Array([
		Vector3(0.0, -0.3, 0.0), Vector3(0.1, 0.8, 0.0), Vector3(-0.1, 2.6, 0.1),
		Vector3(0.2, 4.6, 0.0),
		Vector3(0.1, 6.2, 0.1)
	]), PackedFloat32Array([1.7, 1.2, 0.95, 0.85, 0.5]), 9, ECORCE)
	for i in 5:
		var sens := Vector3(cos(TAU * i / 5.0 + 0.4), 0.0, sin(TAU * i / 5.0 + 0.4))
		f.tube(PackedVector3Array([Vector3.UP * 1.3 + sens * 0.6, Vector3.UP * 0.4 + sens * 1.7,
			sens * 2.9 + Vector3.DOWN * 0.1]), PackedFloat32Array([0.55, 0.42, 0.1]), 6,
			ECORCE.darkened(0.12))
	for bout: Vector3 in [Vector3(-2.4, 6.6, 0.4), Vector3(2.5, 6.4, 0.6), Vector3(0.4, 7.0, -2.0)]:
		f.tube(PackedVector3Array([Vector3(0.1, 4.0, 0.0), bout * Vector3(0.55, 0.85, 0.55), bout]),
			PackedFloat32Array([0.5, 0.36, 0.2]), 6, ECORCE)
	var boules: Array[Vector4] = [
		Vector4(0.0, 8.0, 0.0, 2.7), Vector4(-2.7, 6.9, 0.5, 2.1), Vector4(2.6, 6.8, 0.4, 2.2),
		Vector4(0.3, 6.9, 2.0, 2.0), Vector4(0.2, 7.0, -2.3, 2.1), Vector4(-1.6, 8.4, -0.8, 1.7),
		Vector4(1.7, 8.5, -0.3, 1.7),
	]
	for i in boules.size():
		var b := boules[i]
		feuillage.boule(Vector3(b.x, b.y, b.z), Vector3(b.w, b.w * 0.78, b.w), FEUILLES[i % 3],
				0.1, true)


# Elle arrive de derrière le mur, passe par-dessus et retombe dans la salle.
static func _racine_mur(f: FormesDecor) -> void:
	f.tube(PackedVector3Array([
		Vector3(0.0, 0.8, -1.7), Vector3(0.05, 2.7, -0.95), Vector3(0.0, 3.1, -0.1),
		Vector3(0.12, 2.7, 0.62),
		Vector3(0.2, 1.3, 0.8), Vector3(0.35, 0.3, 1.1), Vector3(0.6, 0.02, 1.8)
	]), PackedFloat32Array([0.42, 0.42, 0.38, 0.34, 0.3, 0.24, 0.06]), 7, ECORCE)
	f.tube(PackedVector3Array([
		Vector3(-0.7, 1.4, -1.2), Vector3(-0.6, 3.0, -0.4),
		Vector3(-0.75, 2.6, 0.55), Vector3(-0.95, 1.2, 0.66),
		Vector3(-1.25, 0.15, 0.95), Vector3(-1.5, -0.02, 1.5)
	]), PackedFloat32Array([0.24, 0.25, 0.22, 0.19, 0.15, 0.03]), 6, ECORCE.darkened(0.12))


static func _racine_sol(f: FormesDecor, courbe: float) -> void:
	var chemin := PackedVector3Array()
	var rayons := PackedFloat32Array()
	for i in 8:
		var t := i / 7.0
		chemin.append(Vector3(sin(t * 5.0) * courbe * t, 0.05 + 0.08 * sin(t * 9.0), 4.0 * t))
		rayons.append(lerpf(0.26, 0.04, t))
	f.tube(chemin, rayons, 6, ECORCE)
	f.tube(PackedVector3Array([chemin[3], chemin[4] + Vector3(-courbe, 0.0, 0.1),
		chemin[5] + Vector3(-courbe * 1.8, -0.06, 0.2)]), PackedFloat32Array([0.14, 0.1, 0.02]), 5,
		ECORCE.darkened(0.12))


static func _nenuphar(f: FormesDecor, fleur: bool) -> void:
	var milieu := Vector3(0.0, 0.03, 0.0)
	for i in 9:
		var a := Vector2.from_angle(TAU * (i + 0.4) / 10.0) * 0.35
		var b := Vector2.from_angle(TAU * (i + 1.4) / 10.0) * 0.35
		f.triangle(milieu, Vector3(a.x, 0.045, a.y), Vector3(b.x, 0.045, b.y), Vector3.UP,
			Color(0.3, 0.56, 0.24) if i % 2 == 0 else Color(0.36, 0.62, 0.28))
	if not fleur:
		return
	for i in 7:
		var sens := Vector3(cos(TAU * i / 7.0), 0.0, sin(TAU * i / 7.0))
		var cote := Vector3(-sens.z, 0.0, sens.x) * 0.07
		var pointe := sens * 0.2 + Vector3.UP * 0.18
		f.triangle(milieu + cote, milieu - cote, pointe, Vector3.UP + sens, Color(0.96, 0.6, 0.74))
	f.boule(Vector3(0.0, 0.1, 0.0), Vector3(0.05, 0.05, 0.05), Color(1.0, 0.85, 0.35))


static func _roseaux(f: FormesDecor) -> void:
	for i in 8:
		var angle := i * 2.4
		var pied := Vector3(cos(angle), 0.0, sin(angle)) * (0.06 + 0.035 * i)
		var haut := pied * 1.9 + Vector3.UP * (0.8 + 0.09 * ((i * 3) % 6))
		f.tube(PackedVector3Array([pied, haut]), PackedFloat32Array([0.035, 0.012]), 4,
		Color(0.42, 0.58, 0.26))
		if i % 3 == 0:
			f.tube(PackedVector3Array([haut * 0.86, haut]), PackedFloat32Array([0.055, 0.05]), 5,
				Color(0.42, 0.26, 0.14))
