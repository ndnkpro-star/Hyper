# sablier_attente.gd
# Le petit SABLIER au-dessus d'une pièce de l'Échiquier qui attend son tour (étape 510) : l'effet du
# statut « Attend son tour » (scene_pendant). Il tourne doucement sur lui-même. Une seule forme
# et un seul matériau pour tous : un dessin par pièce.
class_name SablierAttente
extends MeshInstance3D

const COULEUR := Color(0.98, 0.85, 0.52)
## Au-dessus de la hauteur des textes de son porteur (m).
const AU_DESSUS: float = 0.5
const TOURS_PAR_SECONDE: float = 0.35

static var _forme: ArrayMesh = null
static var _materiau: StandardMaterial3D = null

var temps: float = 0.0
var hauteur: float = 2.6


func _enter_tree() -> void:
	mesh = _la_forme()
	material_override = _le_materiau()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var porteur := get_parent()
	if porteur != null and porteur.get(&"statuts") is Statuts:
		hauteur = (porteur.get(&"statuts") as Statuts).hauteur_textes + AU_DESSUS
	position = Vector3.UP * hauteur


func _process(delta: float) -> void:
	temps += delta
	rotation.y = temps * TAU * TOURS_PAR_SECONDE
	position.y = hauteur + 0.06 * sin(temps * 3.0)
	scale = Vector3.ONE * minf(temps / 0.2, 1.0)


# Deux cônes tête-bêche entre deux petits plateaux, collés en une seule forme.
static func _la_forme() -> ArrayMesh:
	if _forme != null:
		return _forme
	var outil := SurfaceTool.new()
	outil.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sens: float in [-1.0, 1.0]:
		outil.append_from(_cylindre(0.03, 0.15, 0.19), 0, Transform3D(
			Basis(Vector3.RIGHT, 0.0 if sens < 0.0 else PI), Vector3.UP * 0.095 * sens))
		outil.append_from(_cylindre(0.2, 0.2, 0.05), 0,
			Transform3D(Basis.IDENTITY, Vector3.UP * 0.215 * sens))
	_forme = outil.commit()
	return _forme


static func _cylindre(haut: float, bas: float, longueur: float) -> CylinderMesh:
	var forme := CylinderMesh.new()
	forme.top_radius = haut
	forme.bottom_radius = bas
	forme.height = longueur
	forme.radial_segments = 10
	forme.rings = 1
	return forme


static func _le_materiau() -> StandardMaterial3D:
	if _materiau == null:
		_materiau = StandardMaterial3D.new()
		_materiau.albedo_color = COULEUR
		_materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		StyleToon.habiller(_materiau)
		GardeMateriaux.garder(_materiau)
	return _materiau
