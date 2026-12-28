# fantome_maudit.gd
# Un FANTÔME de M le Maudit (étape 583, le Bal des faux) : sa silhouette figée, violette et
# transparente, deux yeux rouges et une immense faux. C'est un dessin : la frappe est dans
# FaucheMaudite, qui le fait apparaître, viser, puis traverser la salle d'un trait.
class_name FantomeMaudit
extends Node3D

const TEINTE := Color(0.42, 0.16, 0.72, 0.85)
const YEUX := Color(1.0, 0.12, 0.2)
## Il tient sa faux à cette hauteur (m), dressée puis couchée.
const HAUTEUR_FAUX: float = 1.25
const ANGLE_ARME: float = -1.35
const ANGLE_FIN: float = 2.1
## La faux de l'atelier 3D, et où il la tient : à bout de bras (m, le long du manche).
const FICHIER_FAUX: String = "res://modeles/creatures/faux_maudite.glb"
const BOUT_DE_BRAS: float = 0.8
## À la taille de M (1,27 fois celle des autres) : sinon son grand chapeau la cache.
const GRANDEUR_FAUX: float = 1.25
const OPACITE_FAUX: float = 0.95

var matiere: StandardMaterial3D = null
var matieres_faux: Array[BaseMaterial3D] = []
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
			if forme.name.begins_with("faux_maudite"):
				continue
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
	pivot = Node3D.new()
	pivot.position.y = HAUTEUR_FAUX
	pivot.rotation = Vector3(0.0, ANGLE_ARME, 0.75)
	add_child(pivot)
	# Couchée : le manche part vers la droite, la lame regarde devant.
	var faux := Node3D.new()
	faux.rotation.z = -PI / 2.0
	pivot.add_child(faux)
	var modele := (load(FICHIER_FAUX) as PackedScene).instantiate() as Node3D
	modele.position.y = BOUT_DE_BRAS
	modele.scale = Vector3.ONE * GRANDEUR_FAUX
	# (Dans le fichier, sa lame est vers -X : ici elle doit regarder devant, vers -Z.)
	modele.rotation.y = -PI / 2.0
	faux.add_child(modele)
	for trouve in modele.find_children("*", "MeshInstance3D", true, false):
		var forme := trouve as MeshInstance3D
		forme.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in forme.mesh.get_surface_count():
			# Ses couleurs à elle, transparentes et sans ombre, comme le reste du fantôme.
			var copie := forme.get_active_material(i).duplicate() as BaseMaterial3D
			copie.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			copie.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			copie.disable_receive_shadows = true
			GardeMateriaux.garder(copie)
			forme.set_surface_override_material(i, copie)
			matieres_faux.append(copie)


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
	for matiere_faux in matieres_faux:
		matiere_faux.albedo_color.a = OPACITE_FAUX * part


## La faux se couche et passe devant lui (0 = armée, 1 = le coup est donné).
func faucher(part: float) -> void:
	pivot.rotation = Vector3(0.0, lerpf(ANGLE_ARME, ANGLE_FIN, part), lerpf(0.75, 0.0, part))
