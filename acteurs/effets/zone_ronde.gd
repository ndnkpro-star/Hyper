# zone_ronde.gd
# Une zone ronde au sol, de n'importe quelle taille (étape 579) : comme une ZoneElement, mais son
# dessin s'arrête au bord du sol de la salle (une très grande zone déborderait dans le vide).
# Ex. : le sol en feu laissé par le soleil de l'Embrasement niveau 3 (jusqu'à 10 m de rayon).
# À régler AVANT de l'ajouter : « grandeur », et sa place (« position »).
class_name ZoneRonde
extends ZoneElement

## Le nombre de côtés du cercle dessiné.
const COTES: int = 56
const HAUTEUR: float = 1.6
## Au plus tant de flammes (un rond de 10 m : on doit encore y voir les ennemis).
const FLAMMES_DU_SOL: int = 110

# Son rayon (m), réglé par celui qui la crée.
var grandeur: float = 3.0


func _ready() -> void:
	super()
	var cylindre := CylinderShape3D.new()
	cylindre.radius = grandeur
	cylindre.height = HAUTEUR
	collision.shape = cylindre
	if feu_au_sol == null:
		forme.mesh = _dessin_sur_le_sol()


# Le feu (étape 615) : le rond, coupé par les bords du sol de la salle.
func _donner_la_forme(feu: FeuAuSol) -> void:
	var sols: Array[Rect2] = []
	for sol in Salle.rectangles_du_sol(self):
		sols.append(Rect2(sol.position - Vector2(global_position.x, global_position.z), sol.size))
	feu.flammes_max = FLAMMES_DU_SOL
	feu.ajouter_un_rond(Vector2.ZERO, grandeur, sols)


# Le cercle, coupé par les rectangles du sol (sans salle : le cercle entier).
func _dessin_sur_le_sol() -> ArrayMesh:
	var centre := Vector2(global_position.x, global_position.z)
	var cercle := PackedVector2Array()
	for i in COTES:
		cercle.append(centre + Vector2.from_angle(TAU * i / COTES) * grandeur)
	var morceaux: Array[PackedVector2Array] = []
	for sol in Salle.rectangles_du_sol(self):
		var coins := PackedVector2Array([sol.position, Vector2(sol.end.x, sol.position.y), sol.end,
			Vector2(sol.position.x, sol.end.y)])
		morceaux.append_array(Geometry2D.intersect_polygons(cercle, coins))
	if morceaux.is_empty():
		morceaux.append(cercle)
	var points := PackedVector3Array()
	var normales := PackedVector3Array()
	var indices := PackedInt32Array()
	for morceau in morceaux:
		_ajouter_un_morceau(morceau, centre, points, normales, indices)
	var donnees: Array = []
	donnees.resize(Mesh.ARRAY_MAX)
	donnees[Mesh.ARRAY_VERTEX] = points
	donnees[Mesh.ARRAY_NORMAL] = normales
	donnees[Mesh.ARRAY_INDEX] = indices
	var dessin := ArrayMesh.new()
	dessin.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, donnees)
	return dessin


# Un morceau n'a pas de creux (un cercle coupé par un rectangle) : des triangles en éventail.
static func _ajouter_un_morceau(morceau: PackedVector2Array, centre: Vector2,
		points: PackedVector3Array, normales: PackedVector3Array,
		indices: PackedInt32Array) -> void:
	var premier := points.size()
	var surface := 0.0
	for i in morceau.size():
		surface += morceau[i].cross(morceau[(i + 1) % morceau.size()])
		points.append(Vector3(morceau[i].x - centre.x, 0.0, morceau[i].y - centre.y))
		normales.append(Vector3.UP)
	for i in range(1, morceau.size() - 1):
		# Dans le sens des aiguilles d'une montre vu d'en haut : c'est la face visible.
		indices.append(premier)
		indices.append(premier + (i if surface > 0.0 else i + 1))
		indices.append(premier + (i + 1 if surface > 0.0 else i))
