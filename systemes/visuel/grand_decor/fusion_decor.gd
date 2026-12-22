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
# fichier, deux triangles voisins partagent leurs points). Le SurfaceTool de Godot fait ce travail
# bien plus vite qu'une boucle écrite ici.
static func _relire(forme: Mesh) -> Array:
	var outil := SurfaceTool.new()
	outil.create_from(forme, 0)
	outil.deindex()
	var listes := outil.commit_to_arrays()
	var nombre := (listes[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	# Ce que la forme n'a pas : une valeur neutre (la fusion attend quatre listes complètes).
	if listes[Mesh.ARRAY_NORMAL] == null:
		var droites := PackedVector3Array()
		droites.resize(nombre)
		droites.fill(Vector3.UP)
		listes[Mesh.ARRAY_NORMAL] = droites
	if listes[Mesh.ARRAY_COLOR] == null:
		var teintes := PackedColorArray()
		teintes.resize(nombre)
		teintes.fill(Color.WHITE)
		listes[Mesh.ARRAY_COLOR] = teintes
	if listes[Mesh.ARRAY_TEX_UV] == null:
		var cases := PackedVector2Array()
		cases.resize(nombre)
		listes[Mesh.ARRAY_TEX_UV] = cases
	return listes
