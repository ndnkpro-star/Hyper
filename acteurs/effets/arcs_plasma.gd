# arcs_plasma.gd
# Les éclairs de l'état Plasma (étape 561, demande du 25/12/2026, « comme le super guerrier 2 » d'un
# manga célèbre) : de grands éclairs brisés, bleus au cœur blanc, claquent tout autour du corps, des
# pieds jusqu'au-dessus de la tête. Chacun se montre un court instant, s'éteint, puis revient
# ailleurs : ça crépite sans cacher le héros.
# Nœud de la scène aura_plasma.tscn : il disparaît avec l'état Plasma, et la coop le recopie avec
# l'aura. Un simple dessin : aucune règle du jeu.
# Pour rester léger, les éclairs ne sont jamais refaits : quelques formes sont fabriquées une seule
# fois (partagées), et chaque éclair en choisit une, tournée au hasard. Un dessin par éclair montré.
class_name ArcsPlasma
extends Node3D

## Les formes fabriquées d'avance, et les coudes de chaque éclair.
const NOMBRE_FORMES: int = 12
const COUDES: int = 9
const COTES: int = 3

static var _formes: Array[ArrayMesh] = []
static var _materiau: StandardMaterial3D = null

## Combien d'éclairs à la fois, au plus.
@export var nombre: int = 5
## Un éclair se montre, puis se cache, tant de secondes (au hasard entre les deux).
@export var montre_min: float = 0.05
@export var montre_max: float = 0.12
@export var cache_min: float = 0.04
@export var cache_max: float = 0.2

var arcs: Array[MeshInstance3D] = []
# Le temps (s) avant que chaque éclair change (se montre ou se cache).
var attentes: PackedFloat32Array = []


func _ready() -> void:
	_fabriquer_les_formes()
	for i in nombre:
		var arc := MeshInstance3D.new()
		arc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		arc.visible = false
		add_child(arc)
		arcs.append(arc)
		attentes.append(randf() * cache_max)


func _process(delta: float) -> void:
	for i in arcs.size():
		attentes[i] -= delta
		if attentes[i] > 0.0:
			continue
		var arc := arcs[i]
		if arc.visible:
			arc.visible = false
			attentes[i] = randf_range(cache_min, cache_max)
		else:
			_faire_claquer(arc)
			attentes[i] = randf_range(montre_min, montre_max)


# Une autre forme, tournée au hasard autour du corps, parfois la tête en bas ou un peu plus petite.
func _faire_claquer(arc: MeshInstance3D) -> void:
	arc.mesh = _formes[randi() % _formes.size()]
	arc.rotation.y = randf() * TAU
	arc.scale = Vector3.ONE * randf_range(0.8, 1.1)
	arc.visible = true
	arc.reset_physics_interpolation()


# --- Les formes (faites une seule fois) ---------------------------------------------------------

static func _fabriquer_les_formes() -> void:
	if not _formes.is_empty():
		return
	_materiau = StandardMaterial3D.new()
	_materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_materiau.vertex_color_use_as_albedo = true
	_materiau.vertex_color_is_srgb = true
	_materiau.disable_receive_shadows = true
	GardeMateriaux.garder(_materiau)
	var hasard := RandomNumberGenerator.new()
	hasard.seed = 561
	for i in NOMBRE_FORMES:
		_formes.append(_fabriquer_un_arc(hasard, i))


# Un éclair qui contourne le corps en montant ou en descendant, avec une ou deux branches. Un sur
# trois est petit : il claque aux pieds, à la taille ou à l'épaule.
static func _fabriquer_un_arc(hasard: RandomNumberGenerator, rang: int) -> ArrayMesh:
	var petit := rang % 3 == 2
	var bas := hasard.randf_range(0.15, 1.3) if petit else hasard.randf_range(0.05, 0.5)
	var haut := bas + hasard.randf_range(0.4, 0.8) if petit else hasard.randf_range(1.7, 2.4)
	var tour := hasard.randf_range(0.8, 1.7) * (1.0 if rang % 2 == 0 else -1.0)
	var rayon := hasard.randf_range(0.55, 0.8)
	var points: PackedVector3Array = []
	for i in COUDES + 1:
		var part := float(i) / COUDES
		var angle := tour * part + hasard.randf_range(-0.16, 0.16)
		# Il s'écarte du corps au milieu, un coude sur deux partant vers l'extérieur.
		var loin := rayon + 0.18 * sin(PI * part) + (0.13 if i % 2 == 0 else -0.07)
		var hauteur := lerpf(bas, haut, part) + hasard.randf_range(-0.09, 0.09)
		points.append(Vector3(cos(angle) * loin, hauteur, sin(angle) * loin))
	var sommets: PackedVector3Array = []
	var couleurs: PackedColorArray = []
	_ajouter_un_trait(sommets, couleurs, points, 0.6 if petit else 1.0)
	for i in (1 if petit else 2):
		var depart := points[hasard.randi_range(2, COUDES - 2)]
		_ajouter_un_trait(sommets, couleurs, _une_branche(hasard, depart), 0.6)
	var listes := []
	listes.resize(Mesh.ARRAY_MAX)
	listes[Mesh.ARRAY_VERTEX] = sommets
	listes[Mesh.ARRAY_COLOR] = couleurs
	var forme := ArrayMesh.new()
	forme.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, listes)
	forme.surface_set_material(0, _materiau)
	return forme


# Une petite branche brisée, vers l'extérieur.
static func _une_branche(hasard: RandomNumberGenerator, depart: Vector3) -> PackedVector3Array:
	var dehors := Vector3(depart.x, 0.0, depart.z).normalized()
	var sens := (dehors + Vector3.UP * hasard.randf_range(-0.9, 0.9)
		+ dehors.cross(Vector3.UP) * hasard.randf_range(-0.8, 0.8)).normalized()
	var points: PackedVector3Array = [depart]
	for i in 3:
		var cote := sens.cross(Vector3.UP if i % 2 == 0 else dehors) * hasard.randf_range(-0.6, 0.6)
		points.append(points[i] + (sens + cote).normalized() * hasard.randf_range(0.11, 0.18))
	return points


# Un trait brisé : un cœur blanc, et autour de lui un halo bleu dont on ne voit que l'arrière (il
# borde le cœur sans le cacher : pas besoin de transparence, donc bien visible sur un sol clair).
static func _ajouter_un_trait(sommets: PackedVector3Array, couleurs: PackedColorArray,
		points: PackedVector3Array, grosseur: float) -> void:
	_ajouter_un_tube(sommets, couleurs, points, 0.024 * grosseur, Color(0.95, 0.99, 1.0), false)
	_ajouter_un_tube(sommets, couleurs, points, 0.062 * grosseur, Color(0.2, 0.58, 1.0), true)


# Un tube à 3 côtés le long des points, plus fin aux deux bouts. « a_l_envers » : ses faces
# regardent vers l'intérieur.
static func _ajouter_un_tube(sommets: PackedVector3Array, couleurs: PackedColorArray,
		points: PackedVector3Array, epaisseur: float, couleur: Color, a_l_envers: bool) -> void:
	var anneaux: Array[PackedVector3Array] = []
	var dernier := points.size() - 1
	for i in points.size():
		var axe := (points[mini(i + 1, dernier)] - points[maxi(i - 1, 0)]).normalized()
		var cote := axe.cross(Vector3.UP if absf(axe.y) < 0.95 else Vector3.RIGHT).normalized()
		var dessus := axe.cross(cote)
		var gros := epaisseur * lerpf(0.25, 1.0, sin(PI * float(i) / dernier))
		var anneau: PackedVector3Array = []
		for k in COTES:
			var angle := TAU * k / COTES
			anneau.append(points[i] + (cote * cos(angle) + dessus * sin(angle)) * gros)
		anneaux.append(anneau)
	for i in dernier:
		for k in COTES:
			var a := anneaux[i][k]
			var b := anneaux[i][(k + 1) % COTES]
			var c := anneaux[i + 1][(k + 1) % COTES]
			var d := anneaux[i + 1][k]
			var ordre: PackedVector3Array = [a, c, b, a, d, c]
			if a_l_envers:
				ordre = [a, b, c, a, c, d]
			sommets.append_array(ordre)
			for n in 6:
				couleurs.append(couleur)
