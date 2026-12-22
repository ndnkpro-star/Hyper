# fusion_decor.gd
# Colle en UNE seule forme les pièces rares d'une salle qui ont la même matière (étape 452).
# Pourquoi : un arc, une gargouille ou un vitrail ne sont posés qu'une ou deux fois. Un MultiMesh
# par sorte de pièce faisait donc presque un dessin par pièce (trois avec le contour et l'ombre),
# et ce sont les dessins qui coûtent cher. Collées, toutes ces pièces ne font qu'un dessin.
class_name FusionDecor
extends RefCounted

## Le nom de la note posée sur une forme faite en code : ses listes de points (FormesDecor). Les
## relire sur la carte graphique serait lent, surtout dans un navigateur.
const NOTE: StringName = &"listes"

## Les listes de points des formes venues d'un fichier, déjà relues (forme -> listes).
static var _relues: Dictionary = {}

var points := PackedVector3Array()
var normales := PackedVector3Array()
var couleurs := PackedColorArray()
var images := PackedVector2Array()


## Ajoute une copie de cette forme à chacune de ces places.
func ajouter(forme: Mesh, places: Array) -> void:
	var listes := _listes_de(forme)
	var sommets: PackedVector3Array = listes[Mesh.ARRAY_VERTEX]
	for place: Transform3D in places:
		# Une place × une liste : Godot déplace tous les points d'un coup.
		points.append_array(place * sommets)
		normales.append_array(Transform3D(place.basis.orthonormalized(), Vector3.ZERO)
				* (listes[Mesh.ARRAY_NORMAL] as PackedVector3Array))
		couleurs.append_array(listes[Mesh.ARRAY_COLOR])
		images.append_array(listes[Mesh.ARRAY_TEX_UV])


## La forme finie (null si rien n'a été ajouté).
func fermer() -> ArrayMesh:
	if points.is_empty():
		return null
	var listes: Array = []
	listes.resize(Mesh.ARRAY_MAX)
	listes[Mesh.ARRAY_VERTEX] = points
	listes[Mesh.ARRAY_NORMAL] = normales
	listes[Mesh.ARRAY_COLOR] = couleurs
	listes[Mesh.ARRAY_TEX_UV] = images
	var forme := ArrayMesh.new()
	forme.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, listes)
	return forme


# Les quatre listes d'une forme (points, normales, couleurs, image), trois points par triangle.
static func _listes_de(forme: Mesh) -> Array:
	if forme.has_meta(NOTE):
		return forme.get_meta(NOTE) as Array
	if not _relues.has(forme):
		_relues[forme] = _relire(forme)
	return _relues[forme] as Array


# Une forme venue d'un fichier : on la relit une fois, et on déroule ses triangles (dans un
# fichier, deux triangles voisins partagent leurs points).
static func _relire(forme: Mesh) -> Array:
	var source := forme.surface_get_arrays(0)
	var sommets: PackedVector3Array = source[Mesh.ARRAY_VERTEX]
	var ordre := PackedInt32Array()
	if source[Mesh.ARRAY_INDEX] != null:
		ordre = source[Mesh.ARRAY_INDEX]
	else:
		ordre = PackedInt32Array(range(sommets.size()))
	var listes: Array = []
	listes.resize(Mesh.ARRAY_MAX)
	var nouveaux := PackedVector3Array()
	var droites := PackedVector3Array()
	var teintes := PackedColorArray()
	var cases := PackedVector2Array()
	var a_des_normales := source[Mesh.ARRAY_NORMAL] != null
	var a_des_couleurs := source[Mesh.ARRAY_COLOR] != null
	var a_des_images := source[Mesh.ARRAY_TEX_UV] != null
	for i in ordre:
		nouveaux.append(sommets[i])
		droites.append(source[Mesh.ARRAY_NORMAL][i] if a_des_normales else Vector3.UP)
		teintes.append(source[Mesh.ARRAY_COLOR][i] if a_des_couleurs else Color.WHITE)
		cases.append(source[Mesh.ARRAY_TEX_UV][i] if a_des_images else Vector2.ZERO)
	listes[Mesh.ARRAY_VERTEX] = nouveaux
	listes[Mesh.ARRAY_NORMAL] = droites
	listes[Mesh.ARRAY_COLOR] = teintes
	listes[Mesh.ARRAY_TEX_UV] = cases
	return listes
