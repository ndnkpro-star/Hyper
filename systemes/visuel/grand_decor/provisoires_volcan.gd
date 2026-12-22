# provisoires_volcan.gd
# Les pièces provisoires du Volcan (voir PiecesProvisoires) : la porte en bouche de lave, et le
# grand volcan de l'horizon.
class_name ProvisoiresVolcan
extends RefCounted

const ROCHE := Color(0.24, 0.17, 0.17)
const ROCHE_CLAIRE := Color(0.36, 0.25, 0.23)
const CROC := Color(0.55, 0.42, 0.36)
const LAVE_VIVE := Color(1.0, 0.72, 0.24)
const LAVE := Color(1.0, 0.45, 0.1)
const LAVE_SOMBRE := Color(0.85, 0.2, 0.05)
## La hauteur (m) du bord du cratère dans le modèle « volcan_lointain ».
const HAUTEUR_CRATERE: float = 13.0


static func creer(nom: String) -> Dictionary:
	var f := FormesDecor.new()
	var lave := FormesDecor.new()
	match nom:
		"porte_volcan":
			_porte(f, lave)
		"volcan_lointain":
			_volcan(f, lave)
		_:
			return {}
	return {"": f, "Lave": lave}


# Une gueule de roche noire, avec des crocs en haut et en bas, et deux yeux de braise.
static func _porte(f: FormesDecor, lave: FormesDecor) -> void:
	var gueule := PackedVector2Array([
		Vector2(-0.95, 0.0), Vector2(-1.0, 1.2), Vector2(-0.88, 2.1),
		Vector2(-0.62, 2.62), Vector2(-0.35, 2.7),
		Vector2(0.35, 2.7), Vector2(0.62, 2.62), Vector2(0.88, 2.1),
		Vector2(1.0, 1.2), Vector2(0.95, 0.0),
		Vector2(1.6, 0.0), Vector2(1.72, 0.7), Vector2(1.5, 1.5), Vector2(1.62, 2.3),
		Vector2(1.2, 2.75),
		Vector2(1.05, 3.45), Vector2(0.6, 3.15), Vector2(0.0, 3.4),
		Vector2(-0.6, 3.15), Vector2(-1.05, 3.45),
		Vector2(-1.2, 2.75), Vector2(-1.62, 2.3), Vector2(-1.5, 1.5),
		Vector2(-1.72, 0.7), Vector2(-1.6, 0.0),
	])
	f.profil(gueule, 0.8, Transform3D.IDENTITY, ROCHE)
	# Le museau : une roche qui avance au-dessus de l'ouverture.
	f.boite(Transform3D(Basis(Vector3.RIGHT, 0.2), Vector3(0.0, 2.72, 0.3)),
	Vector3(1.7, 0.36, 0.6),
		ROCHE_CLAIRE, 0.7)
	for x: float in [-0.62, -0.22, 0.22, 0.62]:
		f.cone(Vector3(x, 2.72, 0.34), 0.13, 0.0, -0.62 if absf(x) > 0.5 else -0.4, 5, CROC)
	for x: float in [-1.02, 1.02]:
		f.cone(Vector3(x, 0.0, 0.5), 0.17, 0.0, 0.72, 5, CROC)
		f.boule(Vector3(x * 1.55, 0.1, 0.4), Vector3(0.36, 0.3, 0.34), ROCHE_CLAIRE, 0.12)
	for cote: float in [-1.0, 1.0]:
		lave.boule(Vector3(cote * 0.62, 3.0, 0.5), Vector3(0.17, 0.09, 0.08), LAVE_VIVE)
		# Des coulées qui descendent de chaque côté.
		lave.tube(PackedVector3Array([
			Vector3(cote * 0.95, 2.5, 0.42), Vector3(cote * 1.1, 1.8, 0.43),
			Vector3(cote * 1.05, 1.1, 0.43),
			Vector3(cote * 1.25, 0.5, 0.42), Vector3(cote * 1.2, 0.02, 0.5)
		]), PackedFloat32Array([0.05, 0.07, 0.05, 0.08, 0.14]), 5, LAVE)
		lave.tube(PackedVector3Array([
			Vector3(cote * 1.4, 2.2, 0.41), Vector3(cote * 1.3, 1.6, 0.42),
			Vector3(cote * 1.42, 0.9, 0.41)
		]), PackedFloat32Array([0.03, 0.05, 0.02]), 4, LAVE_SOMBRE)


static func _volcan(f: FormesDecor, lave: FormesDecor) -> void:
	var cotes := 14
	var anneaux: Array[PackedVector3Array] = []
	var rayons: Array[float] = [15.0, 10.4, 6.6, 4.3, 3.3]
	var hauteurs: Array[float] = [0.0, 3.6, 7.6, 11.0, HAUTEUR_CRATERE]
	for etage in 5:
		var anneau := PackedVector3Array()
		for k in cotes:
			var angle := TAU * k / cotes
			var bosse := 1.0 + 0.1 * sin(k * 2.7 + etage * 1.9)
			var haut := hauteurs[etage] + (0.5 * sin(k * 1.7) if etage == 4 else 0.0)
			anneau.append(Vector3(cos(angle) * rayons[etage] * bosse, haut,
					sin(angle) * rayons[etage] * bosse * 0.8))
		anneaux.append(anneau)
	for etage in 4:
		for k in cotes:
			var s := (k + 1) % cotes
			var a := anneaux[etage][k]
			var c := anneaux[etage + 1][s]
			var teinte := ROCHE.lerp(ROCHE_CLAIRE, 0.5 + 0.5 * sin(k * 3.1 + etage)).darkened(0.4)
			f.carre(a, anneaux[etage][s], c, anneaux[etage + 1][k], (a + c) *
			Vector3(1.0, 0.1, 1.0), teinte)
	# Le cratère : un lac de lave.
	var milieu := Vector3(0.0, HAUTEUR_CRATERE - 0.7, 0.0)
	for k in cotes:
		var a := anneaux[4][k]
		var b := anneaux[4][(k + 1) % cotes]
		lave.triangle_degrade(milieu, a + Vector3.DOWN * 0.25, b + Vector3.DOWN * 0.25, Vector3.UP,
				LAVE_VIVE,
			LAVE, LAVE)
	# Trois rivières de lave sur la pente qu'on voit (+z).
	for depart: float in [3.0, 3.6, 4.3]:
		var chemin: Array[Vector3] = []
		for etage in range(4, -1, -1):
			var place := depart + 0.35 * sin(etage * 2.0 + depart * 5.0)
			var k := int(place) % cotes
			var point := anneaux[etage][k].lerp(anneaux[etage][(k + 1) % cotes],
					place - floorf(place))
			chemin.append(point * Vector3(1.012, 1.0, 1.012) + Vector3(0.0, 0.06, 0.1))
		for i in chemin.size() - 1:
			var large := Vector3.RIGHT * (0.14 + 0.07 * i)
			lave.carre_degrade(chemin[i] - large, chemin[i] + large, chemin[i + 1] + large * 1.3,
				chemin[i + 1] - large * 1.3, Vector3(0.0, 0.5, 1.0), LAVE_VIVE if i == 0 else LAVE,
				LAVE if i < 2 else LAVE_SOMBRE)
