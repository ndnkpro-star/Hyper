# trainee_corbeau.gd
# La FINE TRAÎNÉE d'un corbeau tranchant (atelier 3D, 28/12/2026) : un fil de lumière violet qui
# suit son VRAI chemin, large de quelques centimètres sous la queue et pointu au bout.
# Les six se croisent sur l'ennemi : leurs fils y dessinent une étoile un court instant. Quand le
# corbeau disparaît, le fil finit de s'effacer tout seul.
# Une forme refaite à chaque image (moins de 60 triangles, un dessin), sans transparence : elle
# disparaît en s'amincissant.
class_name TraineeCorbeau
extends MeshInstance3D

## Combien de temps (s) le fil reste derrière lui : à 24 m/s, il fait un peu plus de 4 m.
const DUREE: float = 0.18
## Largeur (m) sous la queue : le bord violet, puis le cœur clair.
const LARGE: float = 0.13
const LARGE_COEUR: float = 0.05
const VIOLET := Color(0.52, 0.24, 1.0)
const COEUR := Color(0.86, 0.74, 1.0)

static var _matiere: StandardMaterial3D = null

var suivi: Node3D = null
var attache: Vector3 = Vector3.ZERO
# Son chemin, du plus ancien au plus récent : les places et leur âge (s).
var places := PackedVector3Array()
var ages := PackedFloat32Array()
var points := PackedVector3Array()
var couleurs := PackedColorArray()


# « suivi » : ce qu'elle suit ; « attache » : d'où elle part, dans son repère (m).
static func creer(quoi: Node3D, depuis: Vector3) -> TraineeCorbeau:
	var scene := quoi.get_tree().current_scene
	if scene == null:
		return null
	if _matiere == null:
		_matiere = StandardMaterial3D.new()
		_matiere.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_matiere.vertex_color_use_as_albedo = true
		_matiere.vertex_color_is_srgb = true
		_matiere.cull_mode = BaseMaterial3D.CULL_DISABLED
	var fil := TraineeCorbeau.new()
	fil.name = "TraineeCorbeau"
	fil.suivi = quoi
	fil.attache = depuis
	fil.top_level = true
	fil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fil.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	fil.mesh = ArrayMesh.new()
	fil.material_override = _matiere
	# (La forme change à chaque image : une boîte fixe et large, au lieu de la recalculer.)
	fil.custom_aabb = AABB(Vector3.ONE * -500.0, Vector3.ONE * 1000.0)
	scene.add_child(fil)
	fil.global_transform = Transform3D.IDENTITY
	fil._avancer(0.0)
	return fil


func _process(delta: float) -> void:
	_avancer(delta)


func _avancer(delta: float) -> void:
	for i in ages.size():
		ages[i] += delta
	if is_instance_valid(suivi) and suivi.is_inside_tree():
		# (Le corbeau grandit en naissant : sa taille ne doit pas changer la place de sa queue.)
		places.append(suivi.global_position + suivi.global_basis.orthonormalized() * attache)
		ages.append(0.0)
	# Le bout du fil glisse entre deux places : sa longueur ne saute pas d'une image à l'autre.
	while ages.size() > 1 and ages[1] >= DUREE:
		places.remove_at(0)
		ages.remove_at(0)
	if ages.size() > 1 and ages[0] > DUREE:
		places[0] = places[0].lerp(places[1], (ages[0] - DUREE) / maxf(ages[0] - ages[1], 0.0001))
		ages[0] = DUREE
	if ages.is_empty() or (not is_instance_valid(suivi) and ages[-1] >= DUREE):
		queue_free()
		return
	_dessiner()


func _dessiner() -> void:
	var forme := mesh as ArrayMesh
	forme.clear_surfaces()
	var camera := get_viewport().get_camera_3d()
	if places.size() < 2 or camera == null:
		return
	points.clear()
	couleurs.clear()
	var face := camera.global_basis.z
	_ruban(LARGE, VIOLET, Vector3.ZERO, face)
	_ruban(LARGE_COEUR, COEUR, face * 0.03, face)
	var listes := []
	listes.resize(Mesh.ARRAY_MAX)
	listes[Mesh.ARRAY_VERTEX] = points
	listes[Mesh.ARRAY_COLOR] = couleurs
	forme.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, listes)


# Une bande qui suit le chemin, tournée vers la caméra, et qui s'amincit avec l'âge.
func _ruban(large: float, couleur: Color, decale: Vector3, face: Vector3) -> void:
	var gauche := Vector3.ZERO
	var droite := Vector3.ZERO
	var dernier := places.size() - 1
	for i in places.size():
		var sens := places[mini(i + 1, dernier)] - places[maxi(i - 1, 0)]
		var cote := (
			sens.cross(face).normalized() * large * 0.5 * pow(maxf(1.0 - ages[i] / DUREE, 0.0), 0.8)
		)
		var g := places[i] + cote + decale
		var d := places[i] - cote + decale
		if i > 0:
			for point: Vector3 in [gauche, droite, d, gauche, d, g]:
				points.append(point)
				couleurs.append(couleur)
		gauche = g
		droite = d
