# anneau_etendard.gd
# Le cercle doré autour du Destrier tant qu'il porte son étendard (étape 513) : dedans, les pièces
# noires attaquent plus vite. Une seule forme, partagée, posée à plat au sol.
class_name AnneauEtendard
extends MeshInstance3D

const HAUTEUR: float = 0.04
const EPAISSEUR: float = 0.14

static var _matiere: StandardMaterial3D = null

var rayon: float = 7.0


func _ready() -> void:
	var forme := TorusMesh.new()
	forme.inner_radius = rayon - EPAISSEUR
	forme.outer_radius = rayon
	forme.rings = 48
	forme.ring_segments = 4
	mesh = forme
	if _matiere == null:
		_matiere = StandardMaterial3D.new()
		_matiere.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_matiere.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_matiere.albedo_color = Color(1.0, 0.8, 0.35, 0.4)
	material_override = _matiere
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	position.y = HAUTEUR
	scale = Vector3(1.0, 0.1, 1.0)
