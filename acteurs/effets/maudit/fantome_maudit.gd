# fantome_maudit.gd
# Un FANTÔME de M le Maudit (étape 583, le Bal des faux) : sa silhouette figée, violette et
# transparente, deux yeux rouges et une immense faux. C'est un dessin : la frappe est dans
# FaucheMaudite, qui le fait apparaître, viser, puis traverser la salle d'un trait.
class_name FantomeMaudit
extends Node3D

const TEINTE := Color(0.42, 0.16, 0.72, 0.85)
const TEINTE_LAME := Color(1.0, 0.25, 0.5, 0.95)
const TEINTE_MANCHE := Color(0.12, 0.05, 0.16, 0.95)
const YEUX := Color(1.0, 0.12, 0.2)
## Il tient sa faux à cette hauteur (m), dressée puis couchée.
const HAUTEUR_FAUX: float = 1.25
const ANGLE_ARME: float = -1.35
const ANGLE_FIN: float = 2.1
const MORCEAUX: int = 8

static var _lame: ArrayMesh = null
static var _manche: CylinderMesh = null

var matiere: StandardMaterial3D = null
var matiere_lame: StandardMaterial3D = null
var pivot: Node3D = null
var opacite: float = 0.0


# « maudit » : celui dont on copie la pose (null : une simple silhouette).
# « grandeur » : × sa taille.
static func creer(parent: Node, maudit: Ennemi, grandeur: float = 1.0) -> FantomeMaudit:
	var fantome := FantomeMaudit.new()
	fantome.top_level = true
	parent.add_child(fantome)
	fantome._prendre_la_pose(maudit)
	fantome._prendre_la_faux()
	fantome.scale = Vector3.ONE * grandeur
	fantome.changer_l_opacite(0.0)
	return fantome


static func _matiere(couleur: Color) -> StandardMaterial3D:
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau.cull_mode = BaseMaterial3D.CULL_DISABLED
	materiau.disable_receive_shadows = true
	materiau.albedo_color = couleur
	GardeMateriaux.garder(materiau)
	return materiau


func _prendre_la_pose(maudit: Ennemi) -> void:
	matiere = _matiere(TEINTE)
	var modele := maudit.modele_anime if is_instance_valid(maudit) else null
	if modele == null:
		var capsule := CapsuleMesh.new()
		capsule.radius = 0.55
		capsule.height = 2.5
		_ajouter(self, capsule, matiere, Vector3.UP * 1.25)
	else:
		# Ses formes sont copiées à leur place, puis suivent ce nœud.
		global_transform = Transform3D(maudit.global_basis.orthonormalized(), modele.global_position)
		for forme: MeshInstance3D in modele.formes:
			var copie := PoseFigee.new()
			copie.material_override = matiere
			copie.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(copie)
			copie.prendre(forme)
	var oeil := SphereMesh.new()
	oeil.radius = 0.06
	oeil.height = 0.12
	oeil.radial_segments = 8
	oeil.rings = 4
	var rouge := _matiere(YEUX)
	for cote: float in [-0.13, 0.13]:
		_ajouter(self, oeil, rouge, Vector3(cote, 1.62, -0.42))


func _prendre_la_faux() -> void:
	if _lame == null:
		_lame = _forme_de_la_lame()
		_manche = CylinderMesh.new()
		_manche.top_radius = 0.035
		_manche.bottom_radius = 0.045
		_manche.height = 2.9
		_manche.radial_segments = 6
		_manche.rings = 1
	pivot = Node3D.new()
	pivot.position.y = HAUTEUR_FAUX
	pivot.rotation = Vector3(0.0, ANGLE_ARME, 0.75)
	add_child(pivot)
	# Couchée : le manche part vers la droite, la lame regarde devant.
	var faux := Node3D.new()
	faux.rotation.z = -PI / 2.0
	pivot.add_child(faux)
	matiere_lame = _matiere(TEINTE_LAME)
	_ajouter(faux, _manche, _matiere(TEINTE_MANCHE), Vector3.UP * 1.1)
	_ajouter(faux, _lame, matiere_lame, Vector3.ZERO)


func _ajouter(parent: Node3D, forme: Mesh, materiau: Material, place: Vector3) -> void:
	var dessin := MeshInstance3D.new()
	dessin.mesh = forme
	dessin.material_override = materiau
	dessin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dessin.position = place
	parent.add_child(dessin)


func placer(lieu: Vector3, angle: float) -> void:
	global_position = lieu
	rotation = Vector3(0.0, angle, 0.0)


func changer_l_opacite(part: float) -> void:
	opacite = part
	visible = part > 0.01
	matiere.albedo_color.a = TEINTE.a * part
	matiere_lame.albedo_color.a = TEINTE_LAME.a * part


## La faux se couche et passe devant lui (0 = armée, 1 = le coup est donné).
func faucher(part: float) -> void:
	pivot.rotation = Vector3(0.0, lerpf(ANGLE_ARME, ANGLE_FIN, part), lerpf(0.75, 0.0, part))


# Un croissant, au bout du manche, dans le plan Y (manche) / -Z (devant).
static func _forme_de_la_lame() -> ArrayMesh:
	var outil := SurfaceTool.new()
	outil.begin(Mesh.PRIMITIVE_TRIANGLES)
	outil.set_normal(Vector3.RIGHT)
	var pointe := Vector2(1.75, 1.75)
	for i in MORCEAUX:
		var points: Array[Vector3] = []
		for bout: int in [i, i + 1]:
			var part := float(bout) / MORCEAUX
			for bord: Array in [[Vector2(-0.1, 2.62), Vector2(1.0, 2.95)],
					[Vector2(-0.1, 2.3), Vector2(0.85, 2.45)]]:
				var debut := bord[0] as Vector2
				var milieu := bord[1] as Vector2
				var point := debut.lerp(milieu, part).lerp(milieu.lerp(pointe, part), part)
				points.append(Vector3(0.0, point.y, -point.x))
		for rang: int in [0, 1, 3, 0, 3, 2]:
			outil.add_vertex(points[rang])
	return outil.commit()
