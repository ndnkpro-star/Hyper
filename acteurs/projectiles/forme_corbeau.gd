# forme_corbeau.gd
# Le DESSIN d'un corbeau tranchant (étape 582, coup « Meurtre de corbeaux » de l'arme de jet) : un
# oiseau tout en arêtes, comme découpé au couteau, noir aux bords violets. Il bat des ailes (sur
# place, ou très vite quand il file), ou les replie en lame.
# C'est le nœud « Forme » de sa scène : en coop, les autres téléphones le recopient avec ce script.
class_name FormeCorbeau
extends Node3D

const NOIR := Color(0.09, 0.07, 0.14)
const VIOLET := Color(0.55, 0.36, 1.0)
const OEIL := Color(1.0, 0.3, 0.25)
## Envergure (m) d'une aile.
const AILE: float = 0.62

# Les formes, faites une seule fois pour tous les corbeaux.
static var _corps: ArrayMesh = null
static var _aile: ArrayMesh = null
static var _oeil: SphereMesh = null
static var _noir: StandardMaterial3D = null
static var _violet: StandardMaterial3D = null
static var _rouge: StandardMaterial3D = null

## Battements d'ailes par seconde sur place, puis en vol.
@export var battements: float = 4.0
@export var battements_en_vol: float = 9.0

# Vrai quand il file sur sa cible : les ailes en arrière, comme une lame.
var file: bool = false
var temps: float = 0.0
var aile_gauche: Node3D = null
var aile_droite: Node3D = null


func _ready() -> void:
	if _corps == null:
		_faire_les_formes()
	_ajouter(_corps, self)
	aile_gauche = _ajouter_une_aile(-1.0)
	aile_droite = _ajouter_une_aile(1.0)
	for cote: float in [-1.0, 1.0]:
		var oeil := _ajouter(_oeil, self)
		oeil.material_override = _rouge
		oeil.position = Vector3(cote * 0.07, 0.07, -0.36)
	# (Chacun son rythme : ils ne battent pas des ailes tous ensemble.)
	temps = float(get_instance_id() % 97) * 0.13


func _process(delta: float) -> void:
	temps += delta * (battements_en_vol if file else battements)
	var battement := sin(temps * TAU)
	var leve := 0.25 + 0.75 * battement if not file else 0.12 + 0.3 * battement
	# En vol, les ailes sont rabattues vers l'arrière.
	var recul := 0.62 if file else 0.12
	if aile_gauche != null:
		aile_gauche.rotation = Vector3(0.0, recul, -leve)
	if aile_droite != null:
		aile_droite.rotation = Vector3(0.0, -recul, leve)


func _ajouter(forme: Mesh, parent: Node3D) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = forme
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
	return instance


# L'aile gauche est la droite, retournée. (Le pivot tient sa rotation, la forme son envers.)
func _ajouter_une_aile(cote: float) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = Vector3(cote * 0.06, 0.06, -0.05)
	add_child(pivot)
	var forme := _ajouter(_aile, pivot)
	forme.scale.x = cote
	return pivot


static func _faire_les_formes() -> void:
	_noir = _matiere(NOIR, Color(0.2, 0.12, 0.4), 0.5)
	_violet = _matiere(VIOLET, VIOLET, 1.4)
	_rouge = _matiere(OEIL, OEIL, 2.0)
	_oeil = SphereMesh.new()
	_oeil.radius = 0.022
	_oeil.height = 0.044
	_oeil.radial_segments = 6
	_oeil.rings = 3
	_corps = _forme_du_corps()
	_aile = _forme_de_l_aile()


static func _matiere(couleur: Color, lueur: Color, force: float) -> StandardMaterial3D:
	var materiau := StandardMaterial3D.new()
	materiau.albedo_color = couleur
	materiau.cull_mode = BaseMaterial3D.CULL_DISABLED
	materiau.emission_enabled = true
	materiau.emission = lueur
	materiau.emission_energy_multiplier = force
	StyleToon.rendre_toon(materiau)
	return materiau


# Le corps en fuseau (tête vers -Z), le bec et la queue en éventail.
static func _forme_du_corps() -> ArrayMesh:
	var outil := SurfaceTool.new()
	outil.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nez := Vector3(0.0, 0.05, -0.42)
	var haut := Vector3(0.0, 0.14, -0.12)
	var bas := Vector3(0.0, -0.09, -0.1)
	var gauche := Vector3(-0.11, 0.03, -0.12)
	var droite := Vector3(0.11, 0.03, -0.12)
	var arriere := Vector3(0.0, 0.03, 0.3)
	for face: Array in [
		[nez, haut, droite], [nez, gauche, haut], [nez, droite, bas], [nez, bas, gauche],
		[arriere, droite, haut], [arriere, haut, gauche], [arriere, bas, droite],
		[arriere, gauche, bas],
		# La queue : trois plumes pointues.
		[Vector3(0.0, 0.04, 0.2), Vector3(-0.2, 0.05, 0.56), Vector3(-0.07, 0.04, 0.48)],
		[Vector3(0.0, 0.04, 0.2), Vector3(-0.07, 0.04, 0.48), Vector3(0.07, 0.04, 0.48)],
		[Vector3(0.0, 0.04, 0.2), Vector3(0.07, 0.04, 0.48), Vector3(0.2, 0.05, 0.56)],
	]:
		_face(outil, face)
	var forme := outil.commit()
	outil.clear()
	outil.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Le bec, long et tranchant.
	var pointe := Vector3(0.0, 0.02, -0.68)
	var bec_haut := Vector3(0.0, 0.1, -0.36)
	var bec_gauche := Vector3(-0.05, 0.03, -0.36)
	var bec_droite := Vector3(0.05, 0.03, -0.36)
	for face: Array in [
		[pointe, bec_haut, bec_droite], [pointe, bec_gauche, bec_haut],
		[pointe, bec_droite, bec_gauche],
	]:
		_face(outil, face)
	outil.commit(forme)
	forme.surface_set_material(0, _noir)
	forme.surface_set_material(1, _violet)
	return forme


# L'aile droite, vue de dessus : un bord d'attaque violet, et des plumes en dents de scie.
static func _forme_de_l_aile() -> ArrayMesh:
	var outil := SurfaceTool.new()
	outil.begin(Mesh.PRIMITIVE_TRIANGLES)
	var racine := Vector3(0.0, 0.0, -0.12)
	var coude := Vector3(AILE * 0.5, 0.03, -0.2)
	var bout := Vector3(AILE, 0.0, 0.02)
	var plumes: Array[Vector3] = [
		Vector3(0.0, 0.0, 0.2), Vector3(AILE * 0.2, 0.0, 0.32), Vector3(AILE * 0.3, 0.0, 0.18),
		Vector3(AILE * 0.5, 0.0, 0.34), Vector3(AILE * 0.6, 0.0, 0.16),
		Vector3(AILE * 0.82, 0.0, 0.32), bout,
	]
	for i in plumes.size() - 1:
		var depuis := racine if i < 2 else coude
		_face(outil, [depuis, plumes[i], plumes[i + 1]])
	_face(outil, [racine, coude, plumes[2]])
	var forme := outil.commit()
	outil.clear()
	outil.begin(Mesh.PRIMITIVE_TRIANGLES)
	var avant := Vector3(0.0, 0.012, -0.05)
	_face(outil, [racine + avant, coude + avant, coude])
	_face(outil, [racine + avant, coude, racine])
	_face(outil, [coude + avant, bout + avant * 1.4, bout])
	_face(outil, [coude + avant, bout, coude])
	outil.commit(forme)
	forme.surface_set_material(0, _noir)
	forme.surface_set_material(1, _violet)
	return forme


# Une facette plate : ses trois points ont la même normale.
static func _face(outil: SurfaceTool, points: Array) -> void:
	var a: Vector3 = points[0]
	var b: Vector3 = points[1]
	var c: Vector3 = points[2]
	outil.set_normal((c - a).cross(b - a).normalized())
	for point: Vector3 in [a, b, c]:
		outil.add_vertex(point)
