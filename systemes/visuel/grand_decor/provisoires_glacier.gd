# provisoires_glacier.gd
# Les pièces provisoires du Glacier (voir PiecesProvisoires) : la porte de glace, et les créatures
# prises dans la glace (un mammouth, un drakkar, des guerriers), les congères.
class_name ProvisoiresGlacier
extends RefCounted

const NEIGE := Color(0.95, 0.98, 1.0)
const GLACE_CLAIRE := Color(0.95, 1.0, 1.0)
const GLACE_SOMBRE := Color(0.62, 0.82, 0.98)
const ROCHE := Color(0.5, 0.66, 0.86)
const POIL := Color(0.45, 0.28, 0.19)
const IVOIRE := Color(0.95, 0.9, 0.78)
const BOIS := Color(0.44, 0.29, 0.19)


static func creer(nom: String) -> Dictionary:
	var f := FormesDecor.new()
	var glace := FormesDecor.new()
	match nom:
		"porte_glacier":
			_porte(f, glace)
		"bloc_mammouth":
			_mammouth(f)
			_bloc(glace, Vector3(4.7, 3.5, 2.7), 0.86, 0.0)
		"bloc_navire":
			_navire(f, glace)
		"bloc_guerrier_a":
			_guerrier(f, true)
			_bloc(glace, Vector3(1.45, 2.4, 1.15), 0.8, 0.12)
		"bloc_guerrier_b":
			_guerrier(f, false)
			_bloc(glace, Vector3(1.5, 2.2, 1.2), 0.84, -0.1)
		"congere_a":
			f.boule(Vector3(0.0, 0.0, 0.1), Vector3(1.25, 0.55, 0.85), NEIGE, 0.12)
			f.boule(Vector3(0.6, 0.0, 0.3), Vector3(0.7, 0.36, 0.65), NEIGE, 0.12)
			return {"": f}
		"congere_b":
			f.boule(Vector3(0.0, 0.0, 0.1), Vector3(0.8, 0.4, 0.68), NEIGE, 0.12)
			return {"": f}
		_:
			return {}
	return {"": f, "Glace": glace}


static func _en(x: float, y: float, z: float, tour: float = 0.0,
		roulis: float = 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, tour) * Basis(Vector3.BACK, roulis), Vector3(x, y, z))


# Un gros bloc taillé à grands coups : le bloc, et deux éclats de travers contre lui.
static func _bloc(glace: FormesDecor, taille: Vector3, pincement: float, tour: float) -> void:
	glace.boite(_en(0.0, 0.0, 0.0, tour), taille, GLACE_CLAIRE, pincement)
	glace.boite(_en(taille.x * 0.36, 0.0, taille.z * 0.32, 0.5, -0.14),
		Vector3(taille.x * 0.34, taille.y * 0.55, taille.z * 0.5), GLACE_SOMBRE, 0.6)
	glace.boite(_en(-taille.x * 0.4, 0.0, taille.z * 0.24, -0.4, 0.16),
		Vector3(taille.x * 0.28, taille.y * 0.7, taille.z * 0.45), GLACE_SOMBRE, 0.55)


static func _porte(f: FormesDecor, glace: FormesDecor) -> void:
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(cote * 1.18, 0.0, -0.05), Vector3(0.5, 2.7, 0.6), ROCHE)
		glace.boite(_en(cote * 1.24, 0.0, 0.05, 0.08 * cote), Vector3(0.7, 1.25, 0.9),
				GLACE_CLAIRE, 0.92)
		glace.boite(_en(cote * 1.2, 1.25, 0.02, -0.1 * cote), Vector3(0.62, 1.4, 0.8),
				GLACE_SOMBRE, 0.9)
		f.boule(Vector3(cote * 1.4, 0.0, 0.45), Vector3(0.5, 0.26, 0.4), NEIGE, 0.12)
		# Un grand cristal de travers de chaque côté.
		glace.cone(Vector3.ZERO, 0.24, 0.0, 1.5 - 0.3 * cote, 5, GLACE_CLAIRE,
			_en(cote * 1.72, 0.0, 0.2, 0.0,
			-0.3 * cote))
	f.boite(_en(0.0, 2.62, -0.05), Vector3(2.86, 0.45, 0.6), ROCHE)
	glace.boite(_en(0.0, 2.6, 0.04), Vector3(3.0, 0.62, 0.86), GLACE_CLAIRE, 0.93)
	for i in 5:
		f.boule(Vector3(-1.15 + 0.58 * i, 3.2, 0.0), Vector3(0.46, 0.2 + 0.05 * (i % 2), 0.46),
				NEIGE, 0.1)
	for i in 7:
		var x := -0.78 + 0.26 * i
		glace.cone(Vector3(x, 2.62, 0.18), 0.09, 0.0, -0.3 - 0.22 * ((i * 2) % 3), 4, GLACE_SOMBRE)


# De profil (la tête vers +x) : c'est ainsi qu'on le reconnaît le mieux.
static func _mammouth(f: FormesDecor) -> void:
	f.boule(Vector3(-0.35, 1.7, 0.0), Vector3(1.35, 0.95, 0.8), POIL, 0.05, true)
	f.boule(Vector3(0.5, 2.15, 0.0), Vector3(0.85, 0.85, 0.75), POIL, 0.05, true)
	f.boule(Vector3(1.25, 2.25, 0.0), Vector3(0.55, 0.65, 0.52), POIL.lightened(0.08), 0.04, true)
	f.boule(Vector3(1.15, 2.85, 0.0), Vector3(0.34, 0.26, 0.3), POIL.darkened(0.2))
	for x: float in [-1.1, 0.35]:
		for z: float in [-0.42, 0.42]:
			f.cone(Vector3(x + z * 0.3, 0.1, z), 0.27, 0.32, 1.3, 7, POIL.darkened(0.15))
	f.tube(PackedVector3Array([
		Vector3(1.65, 2.15, 0.0), Vector3(1.95, 1.6, 0.0), Vector3(1.95, 0.95, 0.05),
		Vector3(2.15, 0.55, 0.1)
	]), PackedFloat32Array([0.24, 0.19, 0.14, 0.09]), 6, POIL.lightened(0.08))
	for cote: float in [-1.0, 1.0]:
		f.tube(PackedVector3Array([
			Vector3(1.55, 1.85, 0.3 * cote), Vector3(2.0, 1.35, 0.55 * cote),
			Vector3(2.55, 1.4, 0.6 * cote),
			Vector3(2.8, 1.85, 0.45 * cote)
		]), PackedFloat32Array([0.12, 0.11, 0.08, 0.02]), 6, IVOIRE)
		f.boule(Vector3(1.05, 2.2, 0.52 * cote), Vector3(0.26, 0.34, 0.08), POIL.darkened(0.2))
	f.boule(Vector3(1.62, 2.42, 0.4), Vector3(0.06, 0.07, 0.05), Color(0.08, 0.06, 0.08))


# La proue d'un drakkar qui sort de la glace, vers la salle (+z).
static func _navire(f: FormesDecor, glace: FormesDecor) -> void:
	# Des tranches de coque, de l'arrière vers l'avant : demi-largeur, bas, haut, place en z.
	var tranches: Array[Vector4] = [
		Vector4(1.35, 0.5, 1.9, -1.4), Vector4(1.3, 0.5, 1.95, -0.4),
		Vector4(0.95, 0.65, 2.15, 0.6),
		Vector4(0.4, 1.0, 2.5, 1.35), Vector4(0.06, 1.5, 2.9, 1.75)
	]
	for i in tranches.size() - 1:
		var a := tranches[i]
		var b := tranches[i + 1]
		for cote: float in [-1.0, 1.0]:
			var teinte := BOIS if i % 2 == 0 else BOIS.lightened(0.07)
			var vers := Vector3(cote, 0.1, 0.4)
			var milieu_a := Vector3(cote * a.x, lerpf(a.y, a.z, 0.55), a.w)
			var milieu_b := Vector3(cote * b.x, lerpf(b.y, b.z, 0.55), b.w)
			f.carre(Vector3(0.0, a.y, a.w), Vector3(0.0, b.y, b.w), milieu_b, milieu_a,
				vers + Vector3.DOWN, teinte.darkened(0.2))
			f.carre(milieu_a, milieu_b, Vector3(cote * b.x * 1.08, b.z, b.w),
				Vector3(cote * a.x * 1.08, a.z, a.w), vers, teinte)
		f.carre(Vector3(-a.x, a.z - 0.25, a.w), Vector3(a.x, a.z - 0.25, a.w),
		Vector3(b.x, b.z - 0.25, b.w),
			Vector3(-b.x, b.z - 0.25, b.w), Vector3.UP, BOIS.darkened(0.3))
	# L'étrave qui monte en cou de dragon, et sa tête.
	f.tube(PackedVector3Array([Vector3(0.0, 1.1, 1.45), Vector3(0.0, 2.4, 1.85),
	Vector3(0.0, 3.3, 1.65),
		Vector3(0.0, 3.8,
				1.85)]), PackedFloat32Array([0.16, 0.19, 0.17, 0.15]), 6, BOIS.lightened(0.1))
	f.boule(Vector3(0.0, 3.92, 2.0), Vector3(0.25, 0.24, 0.32), BOIS.lightened(0.14))
	f.boite(_en(0.0, 3.74, 2.32), Vector3(0.28, 0.2, 0.42), BOIS.lightened(0.14), 0.8)
	for cote: float in [-1.0, 1.0]:
		f.tube(PackedVector3Array([Vector3(cote * 0.14, 4.05, 1.85),
		Vector3(cote * 0.26, 4.42, 1.6)]),
			PackedFloat32Array([0.07, 0.01]), 4, IVOIRE)
		f.boule(Vector3(cote * 0.18, 4.0, 2.16), Vector3(0.05, 0.06, 0.05), Color(1.0, 0.8, 0.25))
		# Les boucliers ronds le long du bord.
		for i in 3:
			var place := Transform3D(Basis(Vector3.UP, cote * (1.4 - 0.2 * i)),
				Vector3(cote * (1.45 - 0.2 * i), 1.85 + 0.06 * i, -1.0 + 0.72 * i))
			f.boule(Vector3.ZERO, Vector3(0.36, 0.36, 0.08), Color(0.72, 0.2, 0.17) if i % 2 == 0
				else Color(0.9, 0.72, 0.3), 0.0, true, place)
	f.cone(Vector3(0.0, 1.8, -0.7), 0.13, 0.1, 2.4, 6, BOIS)
	f.boite(Transform3D(Basis(Vector3.BACK, 0.35), Vector3(-0.2, 3.5, -0.7)),
	Vector3(2.2, 0.12, 0.12), BOIS)
	# La glace qui le tient : des blocs de chaque côté et derrière.
	glace.boite(_en(-1.9, 0.0, -0.4, 0.2, 0.08), Vector3(2.2, 2.6, 2.8), GLACE_CLAIRE, 0.75)
	glace.boite(_en(1.9, 0.0, -0.5, -0.25, -0.1), Vector3(2.3, 2.2, 2.6), GLACE_SOMBRE, 0.75)
	glace.boite(_en(0.0, 0.0, -1.2, 0.05), Vector3(4.6, 3.3, 1.2), GLACE_CLAIRE, 0.8)
	glace.boite(_en(-3.0, 0.0, 0.2, 0.5, 0.2), Vector3(1.1, 1.6, 1.4), GLACE_SOMBRE, 0.5)
	glace.boite(_en(3.0, 0.0, 0.3, -0.4, -0.2), Vector3(1.0, 1.9, 1.3), GLACE_CLAIRE, 0.5)


# Un guerrier du Nord figé en plein geste : la hache levée, ou le bouclier devant lui.
static func _guerrier(f: FormesDecor, hache: bool) -> void:
	var tunique := Color(0.5, 0.2, 0.18) if hache else Color(0.2, 0.34, 0.5)
	var peau := Color(0.84, 0.64, 0.5)
	for cote: float in [-1.0, 1.0]:
		f.cone(Vector3(cote * 0.16, 0.08, 0.06 * cote), 0.13, 0.14, 0.6, 6, BOIS)
	f.cone(Vector3(0.0, 0.62, 0.0), 0.34, 0.36, 0.7, 7, tunique)
	f.boite(_en(0.0, 0.9, 0.0), Vector3(0.7, 0.1, 0.6), BOIS)
	f.boule(Vector3(0.0, 1.36, 0.0), Vector3(0.42, 0.22, 0.32), POIL, 0.1)
	f.boule(Vector3(0.0, 1.68, 0.02), Vector3(0.24, 0.26, 0.25), peau, 0.0, true)
	f.boule(Vector3(0.0, 1.55, 0.16), Vector3(0.18, 0.2, 0.12), Color(0.8, 0.5, 0.2), 0.1)
	f.cone(Vector3(0.0, 1.76, 0.0), 0.27, 0.06, 0.26, 7, Color(0.6, 0.62, 0.68))
	for cote: float in [-1.0, 1.0]:
		f.tube(PackedVector3Array([Vector3(cote * 0.22, 1.86, 0.0),
		Vector3(cote * 0.38, 2.06, 0.0)]),
			PackedFloat32Array([0.06, 0.01]), 4, IVOIRE)
	if hache:
		f.tube(PackedVector3Array([Vector3(0.36, 1.32, 0.0), Vector3(0.55, 1.62, 0.12),
				Vector3(0.42, 1.98, 0.16)]),
			PackedFloat32Array([0.11, 0.1, 0.08]), 5, tunique)
		f.tube(PackedVector3Array([Vector3(0.5, 1.75, 0.2), Vector3(0.3, 2.3, 0.12)]),
			PackedFloat32Array([0.04, 0.04]), 5, BOIS)
		f.boite(_en(0.26, 2.12, 0.14, 0.2), Vector3(0.36, 0.26, 0.06), Color(0.72, 0.76, 0.84))
		f.tube(PackedVector3Array([Vector3(-0.36, 1.3, 0.0), Vector3(-0.5, 0.95, 0.2)]),
			PackedFloat32Array([0.11, 0.09]), 5, tunique)
	else:
		f.boule(Vector3(-0.12, 1.05, 0.44), Vector3(0.42, 0.42, 0.08), Color(0.72, 0.2, 0.17), 0.0,
				true)
		f.boule(Vector3(-0.12, 1.05, 0.5), Vector3(0.12, 0.12, 0.08), Color(0.72, 0.76, 0.84))
		f.tube(PackedVector3Array([Vector3(0.36, 1.3, 0.0), Vector3(0.52, 0.95, 0.12)]),
			PackedFloat32Array([0.11, 0.09]), 5, tunique)
