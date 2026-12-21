# silhouette_remanente.gd
# Une SILHOUETTE du héros (étape 435, idées 2b et 10b de docs/EFFETS_SORTS.md) : une image figée
# de son modèle à cet instant, d'une couleur unie qui brille (violet de la Surcharge, de la
# foudre...), laissée derrière lui pendant qu'il court ; elle pâlit et rétrécit, puis disparaît.
# - SilhouetteRemanente.laisser(modele, parent, couleur) la pose (null s'il y en a déjà trop).
# - La pose du squelette est « cuite » (MeshInstance3D.bake_mesh_from_current_skeleton_pose) :
#   une simple forme sans squelette, qui ne bouge plus.
# - Chaque appareil fait les siennes pour SON affichage (son héros, ou la copie d'un coéquipier :
#   Coequipier) : rien ne passe par le réseau.
class_name SilhouetteRemanente
extends Node3D

## Au plus tant de silhouettes à la fois (chacune est une copie du modèle).
const NOMBRE_MAX: int = 10
## Durée de vie (s) d'une silhouette, par défaut.
const DUREE: float = 0.35
## Taille (× celle du héros) d'une silhouette au moment où elle s'efface.
const TAILLE_FIN: float = 0.85
## Le centre de la silhouette, où elle rétrécit : à tant (m) au-dessus des pieds.
const HAUTEUR_CENTRE: float = 0.8

static var nombre: int = 0
# Le matériau de base (gardé par GardeMateriaux), copié pour chaque silhouette (qui pâlit seule).
static var _materiau_base: StandardMaterial3D = null

var materiau: StandardMaterial3D = null
var temps: float = 0.0
var duree: float = DUREE
var opacite: float = 0.5


# Laisse une silhouette du « modele » dans « parent » (la salle), de cette couleur (son « a » =
# l'opacité au départ). « duree_vie » : le temps (s) qu'elle met à s'effacer.
static func laisser(
	modele: ModeleAnime, parent: Node, couleur: Color, duree_vie: float = DUREE
) -> SilhouetteRemanente:
	if modele == null or not is_instance_valid(modele) or not modele.is_visible_in_tree():
		return null
	if parent == null or not parent.is_inside_tree() or nombre >= NOMBRE_MAX:
		return null
	var silhouette := SilhouetteRemanente.new()
	silhouette.name = "SilhouetteRemanente"
	silhouette.duree = maxf(duree_vie, 0.05)
	silhouette.opacite = couleur.a
	silhouette.materiau = _nouveau_materiau(couleur)
	silhouette.top_level = true
	silhouette.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	silhouette.position = modele.global_position + Vector3.UP * HAUTEUR_CENTRE
	parent.add_child(silhouette)
	for forme in modele.formes:
		silhouette._copier(forme)
	return silhouette


static func _nouveau_materiau(couleur: Color) -> StandardMaterial3D:
	if _materiau_base == null:
		_materiau_base = StandardMaterial3D.new()
		_materiau_base.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_materiau_base.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_materiau_base.disable_receive_shadows = true
		GardeMateriaux.garder(_materiau_base)
	var copie := _materiau_base.duplicate() as StandardMaterial3D
	copie.albedo_color = couleur
	return copie


func _enter_tree() -> void:
	nombre += 1


func _exit_tree() -> void:
	nombre -= 1


func _process(delta: float) -> void:
	temps += delta
	var part := clampf(temps / duree, 0.0, 1.0)
	materiau.albedo_color.a = opacite * (1.0 - part)
	scale = Vector3.ONE * lerpf(1.0, TAILLE_FIN, part)
	if part >= 1.0:
		queue_free()


# Une forme du modèle, figée dans sa pose du moment (cuite si elle suit le squelette).
func _copier(forme: MeshInstance3D) -> void:
	if not is_instance_valid(forme) or forme.mesh == null or not forme.is_visible_in_tree():
		return
	var pose: Mesh = forme.mesh
	if forme.skin != null:
		var cuite := forme.bake_mesh_from_current_skeleton_pose()
		if cuite != null:
			pose = cuite
	var copie := MeshInstance3D.new()
	copie.mesh = pose
	copie.material_override = materiau
	copie.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(copie)
	copie.global_transform = forme.global_transform
