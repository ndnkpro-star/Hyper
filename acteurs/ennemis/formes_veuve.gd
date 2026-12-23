# formes_veuve.gd
# Les FORMES PROVISOIRES de la Veuve de minuit (étape 506), faites en code en attendant l'atelier.
# Elles portent les noms de la commande (docs/MODELES_ENNEMIS.md, commande n° 2) et suivent ses
# règles : l'avant (la tête, midi) vers +Z, le dessus vers +Y ; le boîtier, le couvercle,
# l'aiguille, le mécanisme et le sablier ont la même origine (le milieu du boîtier) ; une cuisse
# et une patte partent de leur articulation vers +Z. Chaque forme n'est fabriquée qu'une fois.
class_name FormesVeuve
extends RefCounted

const NOIR := Color(0.17, 0.17, 0.26)
const NOIR_CLAIR := Color(0.3, 0.31, 0.44)
const LAITON := Color(0.93, 0.7, 0.3)
const LAITON_SOMBRE := Color(0.66, 0.45, 0.2)
const CUIVRE := Color(0.76, 0.42, 0.26)
const ACIER := Color(0.7, 0.74, 0.82)
const IVOIRE := Color(0.95, 0.9, 0.78)
const ENCRE := Color(0.1, 0.09, 0.15)
const RUBIS := Color(1.0, 0.1, 0.14)
const RUBIS_CLAIR := Color(1.0, 0.36, 0.34)

static var _formes: Dictionary = {}


static func lire(nom: StringName) -> ArrayMesh:
	if not _formes.has(nom):
		var f := FormesDecor.new()
		match nom:
			&"corps":
				_corps(f)
			&"couvercle":
				_couvercle(f)
			&"aiguille":
				_aiguille(f)
			&"mecanisme":
				_mecanisme(f)
			&"sablier":
				_sablier(f)
			&"tete":
				_tete(f)
			&"yeux":
				_yeux(f)
			&"cuisse":
				_cuisse(f)
			&"patte":
				_patte(f)
		_formes[nom] = f.fermer(null)
	return _formes[nom] as ArrayMesh


## Une forme minuscule à cette hauteur : elle ne se voit pas, elle donne le milieu du corps.
static func repere(hauteur: float) -> ArrayMesh:
	if not _formes.has(&"repere"):
		var f := FormesDecor.new()
		f.boule(Vector3(0.0, hauteur, 0.0), Vector3.ONE * 0.4, NOIR)
		_formes[&"repere"] = f.fermer(null)
	return _formes[&"repere"] as ArrayMesh


## Un petit rouage (ceux qui sautent quand son cadran explose).
static func petit_rouage(rayon: float) -> ArrayMesh:
	if not _formes.has(&"petit_rouage"):
		var f := FormesDecor.new()
		_rouage(f, Vector3.ZERO, rayon, 6, 0.08, Color.WHITE)
		_formes[&"petit_rouage"] = f.fermer(null)
	return _formes[&"petit_rouage"] as ArrayMesh


# Le boîtier de la montre, couché : un gros disque noir cerclé de laiton, bombé dessous.
static func _corps(f: FormesDecor) -> void:
	f.boule(Vector3(0.0, -0.8, 0.0), Vector3(2.05, 0.95, 2.05), NOIR, 0.0, true)
	f.cone(Vector3(0.0, -0.72, 0.0), 2.3, 2.42, 0.72, 28, NOIR)
	f.cone(Vector3(0.0, -0.06, 0.0), 2.52, 2.46, 0.34, 28, LAITON)
	for i in 24:
		var angle := TAU * i / 24.0
		var sens := Vector3(sin(angle), 0.0, cos(angle))
		f.boite(Transform3D(Basis(Vector3.UP, angle), sens * 2.46 + Vector3.DOWN * 0.1),
			Vector3(0.2, 0.42, 0.16), LAITON_SOMBRE)
	# Derrière : la charnière, le remontoir et son anneau.
	f.boite(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.2, -2.24)), Vector3(1.5, 0.34, 0.34),
		LAITON_SOMBRE)
	f.tube(PackedVector3Array([Vector3(0.0, -0.3, -2.3), Vector3(0.0, -0.3, -2.8)]),
		PackedFloat32Array([0.34, 0.34]), 8, LAITON_SOMBRE)
	f.tube(PackedVector3Array([Vector3(0.0, -0.3, -2.75), Vector3(0.0, -0.3, -3.22)]),
		PackedFloat32Array([0.5, 0.5]), 10, LAITON)
	var anneau := PackedVector3Array()
	var grosseurs := PackedFloat32Array()
	for i in 13:
		var angle := TAU * i / 12.0
		anneau.append(Vector3(sin(angle) * 0.62, -0.3, -3.75 + cos(angle) * 0.62))
		grosseurs.append(0.13)
	f.tube(anneau, grosseurs, 6, LAITON)
	# Les 12 rotules des pattes.
	for i in CorpsVeuve.NOMBRE_DE_PATTES:
		var hanche := PattesVeuve.sens_de(i) * 2.0
		f.boule(Vector3(hanche.x, -0.55, hanche.z), Vector3.ONE * 0.36, LAITON)


# Le couvercle : dehors, le cadran d'émail (la couronne et les repères sont dessinés par le jeu) ;
# dedans, du cuivre rayonnant.
static func _couvercle(f: FormesDecor) -> void:
	f.cone(Vector3(0.0, 0.44, 0.0), 2.1, 2.08, 0.24, 28, LAITON)
	f.cone(Vector3(0.0, 0.66, 0.0), 1.9, 1.88, 0.04, 28, IVOIRE)
	f.cone(Vector3(0.0, 0.4, 0.0), 1.86, 1.86, 0.05, 28, CUIVRE)
	for i in 12:
		var angle := TAU * i / 12.0
		var sens := Vector3(sin(angle), 0.0, cos(angle))
		f.boite(Transform3D(Basis(Vector3.UP, angle), sens * 0.95 + Vector3.UP * 0.33),
			Vector3(0.12, 0.08, 1.2), LAITON_SOMBRE)
	# Le sablier rouge peint au milieu de l'émail : le signe de la veuve noire. (À même l'ivoire :
	# sur un rond noir, l'aiguille noire ne se voyait plus.)
	for cote: float in [-1.0, 1.0]:
		f.triangle(Vector3(0.0, 0.735, 0.0), Vector3(0.46 * cote, 0.735, 0.4),
			Vector3(0.46 * cote, 0.735, -0.4), Vector3.UP, RUBIS)


# Posée sur midi (+Z) : une très grosse flèche noire, qu'on lit d'un téléphone ; sa pointe passe
# sur la couronne, et montre l'heure.
static func _aiguille(f: FormesDecor) -> void:
	f.boite(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.8, 0.1)), Vector3(0.3, 0.08, 1.7), ENCRE)
	var pointe := PackedVector2Array([Vector2(-0.56, 0.0), Vector2(0.0, 0.92), Vector2(0.56, 0.0)])
	f.profil(pointe, 0.08, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0.0, 0.84, 0.84)),
		ENCRE)
	f.cone(Vector3(0.0, 0.76, 0.0), 0.26, 0.2, 0.18, 12, LAITON)


static func _mecanisme(f: FormesDecor) -> void:
	f.cone(Vector3(0.0, 0.26, 0.0), 2.0, 2.0, 0.06, 26, Color(0.4, 0.23, 0.2))
	_rouage(f, Vector3(-1.1, 0.34, -0.95), 0.82, 10, 0.18, LAITON)
	_rouage(f, Vector3(1.15, 0.34, -0.92), 0.74, 9, 0.18, CUIVRE)
	_rouage(f, Vector3(-1.2, 0.34, 0.78), 0.68, 8, 0.18, ACIER)
	_rouage(f, Vector3(1.08, 0.34, 0.9), 0.82, 10, 0.18, LAITON)


static func _rouage(
	f: FormesDecor, place: Vector3, rayon: float, dents: int, epais: float, teinte: Color
) -> void:
	f.cone(place, rayon * 0.84, rayon * 0.84, epais, 14, teinte)
	for i in dents:
		var angle := TAU * i / dents
		var sens := Vector3(sin(angle), 0.0, cos(angle))
		f.boite(Transform3D(Basis(Vector3.UP, angle), place + sens * rayon * 0.88),
			Vector3(rayon * 0.3, epais, rayon * 0.3), teinte)
	f.cone(place + Vector3.UP * epais, rayon * 0.26, rayon * 0.2, 0.08, 8,
		RUBIS if teinte != Color.WHITE else teinte)


# LE POINT FAIBLE : un gros sablier de rubis, couché, la chose la plus lumineuse du corps. Ses deux
# bouts dorés sont petits : de tous les côtés, on voit du rouge.
static func _sablier(f: FormesDecor) -> void:
	for cote: float in [-1.0, 1.0]:
		f.tube(PackedVector3Array([Vector3(0.0, 0.8, 0.02 * cote), Vector3(0.0, 0.8, 0.62 * cote),
			Vector3(0.0, 0.8, 1.02 * cote)]), PackedFloat32Array([0.16, 0.6, 0.66]), 12,
			RUBIS if cote > 0.0 else RUBIS_CLAIR)
		f.tube(PackedVector3Array([Vector3(0.0, 0.8, 1.0 * cote), Vector3(0.0, 0.8, 1.2 * cote)]),
			PackedFloat32Array([0.44, 0.38]), 12, Color(1.0, 0.78, 0.34))


# La tête : une boule noire, un col de laiton, deux crochets d'acier. (Les yeux à part.)
static func _tete(f: FormesDecor) -> void:
	f.boule(Vector3.ZERO, Vector3(1.05, 0.8, 0.95), NOIR, 0.0, true)
	f.tube(PackedVector3Array([Vector3(0.0, 0.1, -0.62), Vector3(0.0, 0.18, -0.95)]),
		PackedFloat32Array([0.92, 0.98]), 14, LAITON)
	for cote: float in [-1.0, 1.0]:
		f.boule(Vector3(0.4 * cote, -0.3, 0.8), Vector3(0.27, 0.27, 0.3), LAITON)
		f.tube(PackedVector3Array([Vector3(0.4 * cote, -0.3, 0.88), Vector3(0.54 * cote, -0.42, 1.38),
			Vector3(0.42 * cote, -0.85, 1.6), Vector3(0.22 * cote, -1.3, 1.62)]),
			PackedFloat32Array([0.2, 0.19, 0.13, 0.01]), 7, ACIER)


static func _yeux(f: FormesDecor) -> void:
	for cote: float in [-1.0, 1.0]:
		for oeil: Array in [[Vector3(0.27, 0.34, 0.88), 0.23], [Vector3(0.66, 0.34, 0.62), 0.17],
				[Vector3(0.4, 0.68, 0.52), 0.17], [Vector3(0.8, 0.52, 0.25), 0.13]]:
			var ou := oeil[0] as Vector3
			f.boule(Vector3(ou.x * cote, ou.y, ou.z), Vector3.ONE * float(oeil[1]), RUBIS)


# De la hanche au genou : le gros bout d'une aiguille d'horloge.
static func _cuisse(f: FormesDecor) -> void:
	var long := PattesVeuve.CUISSE
	f.boule(Vector3.ZERO, Vector3.ONE * 0.3, LAITON)
	f.tube(PackedVector3Array([Vector3.ZERO, Vector3(0.0, 0.0, long * 0.45),
		Vector3(0.0, 0.0, long)]), PackedFloat32Array([0.17, 0.28, 0.2]), 6, NOIR_CLAIR)
	f.boule(Vector3(0.0, 0.0, long), Vector3.ONE * 0.34, LAITON)


# Du genou au sol : la lame, son anneau de laiton aux deux tiers, puis la pointe en fer de lance.
static func _patte(f: FormesDecor) -> void:
	var long := PattesVeuve.PATTE
	f.tube(PackedVector3Array([Vector3.ZERO, Vector3(0.0, 0.0, long * 0.34),
		Vector3(0.0, 0.0, long * 0.68)]), PackedFloat32Array([0.18, 0.24, 0.11]), 6, NOIR)
	f.tube(PackedVector3Array([Vector3(0.0, 0.0, long * 0.64), Vector3(0.0, 0.0, long * 0.71)]),
		PackedFloat32Array([0.25, 0.25]), 8, LAITON)
	f.tube(PackedVector3Array([Vector3(0.0, 0.0, long * 0.7), Vector3(0.0, 0.0, long * 0.79),
		Vector3(0.0, 0.0, long)]), PackedFloat32Array([0.09, 0.22, 0.01]), 6, ACIER)
