# feu_au_sol.gd
# LE FEU D'UNE ZONE, À SA FORME (étape 615, demande du 30/12/2026) : le feu de l'atelier 3D (lave,
# croûtes noires, flammes au cœur jaune) est dessiné en rond. Celui-ci remplit n'importe quelle
# zone : un RECTANGLE (le rayon du Plasma), un ROND, ou un rond coupé par les murs de la salle (le
# sol de l'Embrasement niveau 3).
# On lui dit sa forme AVANT de l'ajouter : ajouter_un_rectangle(), ajouter_un_rond(). Il prend feu
# tout seul, puis s'éteint avec s_eteindre().
# Léger : 2 dessins par zone, quelle que soit sa taille (le sol, et toutes ses flammes à la fois).
# Un simple dessin : aucune règle du jeu.
class_name FeuAuSol
extends Node3D

const SHADER_SOL: Shader = preload("res://acteurs/effets/feu_au_sol.gdshader")
const SHADER_FLAMMES: Shader = preload("res://acteurs/effets/flammes_au_sol.gdshader")
## Les matières du sol : leurs couleurs (celles du feu de l'atelier) sont dans le shader, au même
## numéro. (Pas dans les couleurs des sommets : Godot les assombrit, la lave devenait rouge.)
const LAVE: int = 0
const DANGER: int = 1
const CROUTE: int = 2
const SORTES_DE_CROUTES: int = 3
## Les deux matières d'une flamme.
const ROUGE: int = 0
const JAUNE: int = 1
## Le liseré rouge d'un feu d'ENNEMI (celui-là brûle le héros), et sa largeur (m).
const LARGEUR_DANGER: float = 0.13
## Une flamme : sa hauteur (m), et ses étages (hauteur de 0 à 1, rayon en m, penchée sur le côté).
const HAUTEUR_FLAMME: float = 0.9
const ETAGES: Array[Vector3] = [
	Vector3(0.0, 0.1, 0.0), Vector3(0.17, 0.165, 0.03), Vector3(0.4, 0.14, 0.055),
	Vector3(0.68, 0.075, 0.02)
]
const COTES_FLAMME: int = 5
## Le nombre de flammes et de croûtes par mètre carré, et leur nombre au plus par zone.
const FLAMMES_PAR_M2: float = 0.95
const CROUTES_PAR_M2: float = 1.0
const FLAMMES_MAX: int = 130
const CROUTES_MAX: int = 170
## Dans toute la salle, au plus tant de flammes : au-delà, les nouvelles zones en ont moins.
const FLAMMES_EN_TOUT: int = 480
const DUREE_NAISSANCE: float = 0.3
## Le bord de la lave ondule d'autant (m), avec un point tous les PAS_DU_BORD m.
const ONDULATION: float = 0.12
const PAS_DU_BORD: float = 0.32
const HAUTEUR_CROUTE: float = 0.014
## Les croûtes se touchent presque, comme une boue séchée : la largeur (m) des fissures où l'on voit
## la lave, et celle du bord tout autour.
const FISSURE: float = 0.13
const BORD_DE_LAVE: float = 0.17
## Sa hauteur (m) : au-dessus des dalles des Ruines, mais sous les zones rouges qui annoncent un
## coup (on doit toujours les voir). Deux feux l'un sur l'autre : chacun est un peu plus haut que
## le précédent (ils ne clignotent pas).
const HAUTEUR: float = 0.045
const RANGS: int = 8
const ECART_DES_RANGS: float = 0.003

static var _forme_flamme: ArrayMesh = null
static var _flammes_allumees: int = 0
static var _rang: int = 0

# Les formes demandées : ["rectangle", Rect2] ou ["rond", centre, rayon, sols (Array de Rect2)].
var recette: Array = []
## Vrai : un feu d'ennemi (entouré d'un liseré rouge).
var hostile: bool = false
## Au plus tant de flammes sur cette zone (une très grande nappe : moins, pour voir le héros).
var flammes_max: int = FLAMMES_MAX
var graine: int = randi()
var vie: float = 0.0
var eteint: bool = false
var duree_fin: float = 0.5
var nombre_de_flammes: int = 0
var matiere_sol := ShaderMaterial.new()
var matiere_flammes := ShaderMaterial.new()

var _hasard := RandomNumberGenerator.new()
# Le dessin du sol, qui grandit morceau après morceau.
var _points := PackedVector3Array()
var _matieres := PackedVector2Array()
var _replis := PackedVector2Array()
var _indices := PackedInt32Array()


## Un rectangle de feu, vu de dessus (x, et y = l'axe Z), dans le repère de ce nœud.
func ajouter_un_rectangle(zone: Rect2) -> void:
	if zone.size.x > 0.05 and zone.size.y > 0.05:
		recette.append(["rectangle", zone])


## Un rond de feu. « sols » : seulement là où il y a du sol (vide = le rond entier).
func ajouter_un_rond(centre: Vector2, rayon: float, sols: Array[Rect2] = []) -> void:
	# (Une liste simple, sans type : elle voyage telle quelle vers les autres joueurs, en coop.)
	var liste: Array = []
	liste.append_array(sols)
	recette.append(["rond", centre, rayon, liste])


func _ready() -> void:
	_hasard.seed = graine
	position.y += HAUTEUR
	var places := PackedVector2Array()
	for demande: Array in recette:
		if demande[0] == "rectangle":
			places.append_array(_remplir_le_rectangle(demande[1] as Rect2))
		else:
			places.append_array(_remplir_le_rond(demande))
	_poser_le_sol()
	_poser_les_flammes(places)


func _exit_tree() -> void:
	_flammes_allumees -= nombre_de_flammes
	nombre_de_flammes = 0


# Elle s'élargit en naissant, et se referme en s'éteignant ; entre les deux, rien à faire ici
# (les flammes dansent toutes seules, dans leur shader).
func _process(delta: float) -> void:
	var voulue := 0.0 if eteint else 1.0
	if vie == voulue:
		return
	vie = move_toward(vie, voulue, delta / maxf(duree_fin if eteint else DUREE_NAISSANCE, 0.01))
	matiere_sol.set_shader_parameter(&"vie", vie)
	matiere_flammes.set_shader_parameter(&"vie", vie)


func s_eteindre(duree: float) -> void:
	eteint = true
	duree_fin = duree


## Coop : ce qu'il faut pour le refaire chez les autres, puis pour le suivre.
func description() -> Dictionary:
	return {"recette": recette, "graine": graine, "hostile": hostile, "flammes": flammes_max}


static func refaire(reglages: Dictionary) -> FeuAuSol:
	var feu := FeuAuSol.new()
	feu.recette = reglages.get("recette", []) as Array
	feu.graine = int(reglages.get("graine", 0))
	feu.hostile = bool(reglages.get("hostile", false))
	feu.flammes_max = int(reglages.get("flammes", FLAMMES_MAX))
	return feu


func suivre_a_distance(s_eteint: bool) -> void:
	eteint = s_eteint


# --- La forme de la zone ------------------------------------------------------------------------

# La lave et les croûtes d'un rectangle ; rend la place de ses flammes.
func _remplir_le_rectangle(zone: Rect2) -> PackedVector2Array:
	# Le tour, dans l'ordre, un peu en dedans (jamais plus loin que la vraie zone).
	var coins := _coins_de(zone)
	var milieu := zone.get_center()
	var tour := PackedVector2Array()
	for i in 4:
		var depart := coins[i]
		var arrivee := coins[(i + 1) % 4]
		var pas := maxi(ceili(depart.distance_to(arrivee) / PAS_DU_BORD), 2)
		var dedans := (milieu - (depart + arrivee) / 2.0).normalized()
		for k in pas:
			var creux := ONDULATION * _hasard.randf() * (1.6 if k == 0 else 1.0)
			var point := depart.lerp(arrivee, k / float(pas)) + dedans * creux
			# (Les coins sont un peu arrondis.)
			tour.append(point if k > 0 else point.move_toward(milieu, creux))
	var demi := minf(zone.size.x, zone.size.y) / 2.0
	var debut := Vector2(milieu.x, zone.position.y + demi)
	var fin := Vector2(milieu.x, zone.end.y - demi)
	if zone.size.x > zone.size.y:
		debut = Vector2(zone.position.x + demi, milieu.y)
		fin = Vector2(zone.end.x - demi, milieu.y)
	_ajouter_la_lave(tour, debut, fin)
	var places := PackedVector2Array()
	for case: Vector3 in _quadrillage(zone, CROUTES_PAR_M2, CROUTES_MAX, 0.6):
		places.append(Vector2(case.x, case.y))
	var ecart := sqrt(zone.get_area() / places.size())
	_poser_les_croutes(places, ecart, [_coins_de(zone.grow(-minf(BORD_DE_LAVE, demi * 0.3)))])
	places.clear()
	for case: Vector3 in _quadrillage(zone, FLAMMES_PAR_M2, flammes_max, 0.6):
		places.append(Vector2(case.x, case.y))
	return places


# Des places réparties dans un rectangle, un peu au hasard (x, y, et z = l'écart entre deux).
# « resserre » : elles restent dans cette part du rectangle (de sa largeur, pas de sa longueur).
func _quadrillage(zone: Rect2, par_m2: float, au_plus: int, resserre: float) -> Array[Vector3]:
	var voulues := clampf(zone.get_area() * par_m2, 1.0, au_plus)
	var ecart := sqrt(zone.get_area() / voulues)
	var colonnes := maxi(roundi(zone.size.x / ecart), 1)
	var rangees := maxi(roundi(zone.size.y / ecart), 1)
	var case := zone.size / Vector2(colonnes, rangees)
	var cote := minf(minf(case.x, case.y), ecart)
	var marge := cote * 0.5 * resserre
	var liste: Array[Vector3] = []
	for i in colonnes:
		for j in rangees:
			var place := zone.position + case * Vector2(i + _hasard.randf_range(0.28, 0.72),
				j + _hasard.randf_range(0.2, 0.8))
			place.x = clampf(place.x, zone.position.x + marge, zone.end.x - marge)
			place.y = clampf(place.y, zone.position.y + marge, zone.end.y - marge)
			liste.append(Vector3(place.x, place.y, cote))
	return liste


# La lave et les croûtes d'un rond (coupé par les bords du sol, s'il y en a) ; rend la place de ses
# flammes.
func _remplir_le_rond(demande: Array) -> PackedVector2Array:
	var centre: Vector2 = demande[1]
	var rayon: float = demande[2]
	var sols: Array = demande[3]
	var tour := PackedVector2Array()
	var pas := maxi(ceili(TAU * rayon / PAS_DU_BORD), 10)
	for i in pas:
		var r := rayon - ONDULATION * _hasard.randf()
		tour.append(centre + Vector2.from_angle(TAU * i / pas) * r)
	if sols.is_empty():
		_ajouter_la_lave(tour, centre, centre)
	for sol: Rect2 in sols:
		for morceau in Geometry2D.intersect_polygons(tour, _coins_de(sol)):
			_ajouter_la_lave(morceau, centre, centre)
	var surface := PI * rayon * rayon
	var nombre := clampi(roundi(surface * CROUTES_PAR_M2), 5, CROUTES_MAX)
	var dedans := rayon - minf(BORD_DE_LAVE, rayon * 0.3)
	var rond := PackedVector2Array()
	for i in 28:
		rond.append(centre + Vector2.from_angle(TAU * i / 28.0) * dedans)
	var limites: Array[PackedVector2Array] = [rond]
	if not sols.is_empty():
		limites.clear()
		for sol: Rect2 in sols:
			limites.append_array(Geometry2D.intersect_polygons(rond, _coins_de(sol)))
	var graines := _spirale(centre, rayon, nombre, [], 0.0)
	_poser_les_croutes(graines, sqrt(surface / nombre), limites)
	nombre = clampi(roundi(surface * FLAMMES_PAR_M2), 3, flammes_max)
	return _spirale(centre, rayon - 0.25, nombre, sols, 0.2)


static func _coins_de(zone: Rect2) -> PackedVector2Array:
	return PackedVector2Array([zone.position, Vector2(zone.end.x, zone.position.y), zone.end,
		Vector2(zone.position.x, zone.end.y)])


# Des places bien réparties dans un rond (la spirale des graines de tournesol), sur le sol.
func _spirale(centre: Vector2, rayon: float, nombre: int, sols: Array, marge: float
) -> PackedVector2Array:
	var places := PackedVector2Array()
	var tour := _hasard.randf() * TAU
	for i in nombre:
		var loin := rayon * sqrt((i + 0.5) / nombre)
		var place := centre + Vector2.from_angle(tour + i * 2.39996) * loin
		var au_sol := sols.is_empty()
		for sol: Rect2 in sols:
			au_sol = au_sol or sol.grow(-marge).has_point(place)
		if au_sol:
			places.append(place)
	return places


# --- Les dessins --------------------------------------------------------------------------------

# Un morceau de lave (son contour) ; il se replie sur la ligne « debut - fin ». Le feu d'un ennemi
# est d'abord une forme rouge, puis la lave dedans, un peu plus petite : il reste le liseré.
func _ajouter_la_lave(tour: PackedVector2Array, debut: Vector2, fin: Vector2) -> void:
	if not hostile:
		_ajouter_une_nappe(tour, 0.0, LAVE, debut, fin)
		return
	_ajouter_une_nappe(tour, -0.01, DANGER, debut, fin)
	for dedans in Geometry2D.offset_polygon(tour, -LARGEUR_DANGER):
		_ajouter_une_nappe(dedans, 0.0, LAVE, debut, fin)


func _ajouter_une_nappe(tour: PackedVector2Array, hauteur: float, matiere: int, debut: Vector2,
		fin: Vector2) -> void:
	var triangles := Geometry2D.triangulate_polygon(tour)
	var premier := _points.size()
	for point in tour:
		var repli := debut if debut.is_equal_approx(fin) \
			else Geometry2D.get_closest_point_to_segment(point, debut, fin)
		_ajouter_un_point(point, hauteur, matiere, repli)
	for indice in triangles:
		_indices.append(premier + indice)


# Les croûtes noires : autour de chaque place, le morceau qui est plus près d'elle que des autres
# (comme une boue qui sèche), un peu rétréci pour laisser voir la lave dans les fissures.
# « ecart » : la distance moyenne entre deux places ; « limites » : elles ne dépassent pas de là.
func _poser_les_croutes(places: PackedVector2Array, ecart: float,
		limites: Array[PackedVector2Array]) -> void:
	for i in places.size():
		var ici := places[i]
		var croute := _coins_de(Rect2(ici, Vector2.ZERO).grow(ecart * 1.6))
		for k in places.size():
			var vers := places[k] - ici
			var loin := vers.length()
			if k != i and loin < ecart * 2.6 and loin > 0.01:
				croute = _couper(croute, ici, vers / loin, loin / 2.0 - FISSURE / 2.0)
		if croute.size() < 3:
			continue
		var matiere := CROUTE + _hasard.randi() % SORTES_DE_CROUTES
		for limite in limites:
			for morceau in Geometry2D.intersect_polygons(croute, limite):
				_ajouter_une_croute(morceau, matiere)


# Ce qui reste d'une forme quand on enlève tout ce qui est à plus de « loin » m de « depart », dans
# cette direction.
static func _couper(forme: PackedVector2Array, depart: Vector2, sens: Vector2, loin: float
) -> PackedVector2Array:
	var reste := PackedVector2Array()
	for i in forme.size():
		var a := forme[i]
		var b := forme[(i + 1) % forme.size()]
		var trop_a := sens.dot(a - depart) - loin
		var trop_b := sens.dot(b - depart) - loin
		if trop_a <= 0.0:
			reste.append(a)
		if (trop_a < 0.0 and trop_b > 0.0) or (trop_a > 0.0 and trop_b < 0.0):
			reste.append(a.lerp(b, trop_a / (trop_a - trop_b)))
	return reste


# Une croûte ; elle se replie sur son milieu.
func _ajouter_une_croute(tour: PackedVector2Array, matiere: int) -> void:
	var milieu := Vector2.ZERO
	for point in tour:
		milieu += point / tour.size()
	var premier := _points.size()
	_ajouter_un_point(milieu, HAUTEUR_CROUTE, matiere, milieu)
	for i in tour.size():
		_ajouter_un_point(tour[i], HAUTEUR_CROUTE, matiere, milieu)
		_indices.append_array([premier, premier + 1 + i, premier + 1 + (i + 1) % tour.size()])


func _ajouter_un_point(point: Vector2, hauteur: float, matiere: int, repli: Vector2) -> void:
	_points.append(Vector3(point.x, hauteur, point.y))
	_matieres.append(Vector2(matiere, 0.0))
	_replis.append(repli)


func _poser_le_sol() -> void:
	if _indices.is_empty():
		return
	matiere_sol.shader = SHADER_SOL
	_rang = (_rang + 1) % RANGS
	matiere_sol.set_shader_parameter(&"vers_la_camera", _rang * ECART_DES_RANGS)
	matiere_sol.set_shader_parameter(&"vie", vie)
	var sol := MeshInstance3D.new()
	sol.mesh = _dessin(_points, _matieres, _replis, _indices)
	_ajouter_un_dessin(sol, matiere_sol, "Sol")


# Toutes les flammes de la zone : une seule forme, copiée à chaque place.
func _poser_les_flammes(places: PackedVector2Array) -> void:
	var reste := maxi(FLAMMES_EN_TOUT - _flammes_allumees, 0)
	var nombre := mini(places.size(), maxi(ceili(reste / 3.0), 2))
	if nombre <= 0:
		return
	nombre_de_flammes = nombre
	_flammes_allumees += nombre
	matiere_flammes.shader = SHADER_FLAMMES
	matiere_flammes.set_shader_parameter(&"decalage", _hasard.randf() * 50.0)
	matiere_flammes.set_shader_parameter(&"vie", vie)
	var copies := MultiMesh.new()
	copies.transform_format = MultiMesh.TRANSFORM_3D
	copies.mesh = _la_flamme()
	copies.instance_count = nombre
	for i in nombre:
		# (S'il n'y a pas la place pour toutes : une sur deux, une sur trois...)
		var place := places[floori(i * places.size() / float(nombre))]
		var large := _hasard.randf_range(0.85, 1.35)
		var taille := Vector3(large, _hasard.randf_range(0.75, 1.25), large)
		copies.set_instance_transform(i,
			Transform3D(Basis.from_scale(taille), Vector3(place.x, 0.0, place.y)))
	var flammes := MultiMeshInstance3D.new()
	flammes.multimesh = copies
	_ajouter_un_dessin(flammes, matiere_flammes, "Flammes")


func _ajouter_un_dessin(dessin: GeometryInstance3D, matiere: Material, nom: String) -> void:
	dessin.name = nom
	dessin.material_override = matiere
	dessin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dessin)


# La forme d'une flamme (la même pour toutes, faite une fois) : une goutte pointue et penchée,
# rouge, avec son cœur jaune devant.
static func _la_flamme() -> ArrayMesh:
	if _forme_flamme != null:
		return _forme_flamme
	var points := PackedVector3Array()
	var matieres := PackedVector2Array()
	var hauteurs := PackedVector2Array()
	var indices := PackedInt32Array()
	for coeur in 2:
		var part := 1.0 if coeur == 0 else 0.64
		var devant := 0.0 if coeur == 0 else 0.095
		var premier := points.size()
		for etage in ETAGES:
			for i in COTES_FLAMME:
				var angle := TAU * i / COTES_FLAMME
				points.append(Vector3(etage.z + cos(angle) * etage.y * part,
					etage.x * HAUTEUR_FLAMME * part, sin(angle) * etage.y * part + devant))
				hauteurs.append(Vector2(0.0, etage.x * part))
		points.append(Vector3(-0.05, HAUTEUR_FLAMME * part, devant))
		hauteurs.append(Vector2(0.0, part))
		for i in points.size() - premier:
			matieres.append(Vector2(ROUGE if coeur == 0 else JAUNE, 0.0))
		var pointe := points.size() - 1
		for etage in ETAGES.size():
			for i in COTES_FLAMME:
				var a := premier + etage * COTES_FLAMME + i
				var b := premier + etage * COTES_FLAMME + (i + 1) % COTES_FLAMME
				if etage == ETAGES.size() - 1:
					indices.append_array([a, b, pointe])
				else:
					indices.append_array([a, b, b + COTES_FLAMME, a, b + COTES_FLAMME, a + COTES_FLAMME])
	_forme_flamme = _dessin(points, matieres, hauteurs, indices)
	return _forme_flamme


static func _dessin(points: PackedVector3Array, matieres: PackedVector2Array,
		uv: PackedVector2Array, indices: PackedInt32Array) -> ArrayMesh:
	var donnees: Array = []
	donnees.resize(Mesh.ARRAY_MAX)
	donnees[Mesh.ARRAY_VERTEX] = points
	donnees[Mesh.ARRAY_TEX_UV2] = matieres
	donnees[Mesh.ARRAY_TEX_UV] = uv
	donnees[Mesh.ARRAY_INDEX] = indices
	var forme := ArrayMesh.new()
	forme.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, donnees)
	return forme
