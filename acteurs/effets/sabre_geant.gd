# sabre_geant.gd
# Le SABRE GÉANT du Ten-Chi-Jin (étape 582, arme de jet) : une lame de lumière, plus longue que
# trois héros, dégainée à l'horizontale de sa gauche à sa droite. Un dessin seulement :
# TechniqueTenChiJin le tient (c'est un enfant du héros : il tourne avec lui) et compte les coups.
class_name SabreGeant
extends Node3D

const HAUTEUR: float = 0.85
## Le balayage (degrés, vu de dessus : 180 = à sa gauche, 90 = devant, 0 = à sa droite).
const ANGLE_DEBUT: float = 205.0
const ANGLE_FIN: float = -25.0
const MORCEAUX: int = 10

static var _lame: ArrayMesh = null

var longueur: float = 5.0
var dessin: MeshInstance3D = null
var acier: StandardMaterial3D = null
var fil: StandardMaterial3D = null


static func creer(parent: Node3D, la_longueur: float, couleur: Color) -> SabreGeant:
	var sabre := SabreGeant.new()
	sabre.longueur = la_longueur
	sabre.position.y = HAUTEUR
	parent.add_child(sabre)
	sabre._dessiner(couleur)
	return sabre


func _dessiner(couleur: Color) -> void:
	if _lame == null:
		_lame = _forme_de_la_lame()
	acier = _matiere(couleur.lerp(Color(0.5, 0.62, 0.9), 0.35))
	fil = _matiere(Color.WHITE)
	dessin = MeshInstance3D.new()
	dessin.mesh = _lame
	dessin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dessin.set_surface_override_material(0, acier)
	dessin.set_surface_override_material(1, fil)
	add_child(dessin)
	degainer(0.0)
	balayer(0.0)


func _matiere(couleur: Color) -> StandardMaterial3D:
	var matiere := StandardMaterial3D.new()
	matiere.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	matiere.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	matiere.cull_mode = BaseMaterial3D.CULL_DISABLED
	matiere.albedo_color = couleur
	matiere.render_priority = 1
	return matiere


## La lame sort (0 = au fourreau, 1 = toute sa longueur).
func degainer(part: float) -> void:
	dessin.visible = part > 0.02
	dessin.scale = Vector3(maxf(longueur * part, 0.01), 1.0, longueur * 0.9)


## Où en est le balayage (0 = à sa gauche, 1 = à sa droite).
func balayer(part: float) -> void:
	rotation.y = deg_to_rad(lerpf(ANGLE_DEBUT, ANGLE_FIN, part))


## La lame s'amincit et s'efface.
func s_effacer(duree: float) -> void:
	var fin := create_tween().set_parallel(true)
	fin.tween_property(dessin, "scale:z", 0.02, duree).set_ease(Tween.EASE_IN)
	fin.tween_property(acier, "albedo_color:a", 0.0, duree)
	fin.tween_property(fil, "albedo_color:a", 0.0, duree)
	fin.chain().tween_callback(queue_free)


# Une lame couchée, longue de 1 (le long de X), un peu courbe, le tranchant du côté où elle va (+Z).
static func _forme_de_la_lame() -> ArrayMesh:
	var forme := ArrayMesh.new()
	for bande: Array in [[-0.034, 0.012], [0.012, 0.022]]:
		var outil := SurfaceTool.new()
		outil.begin(Mesh.PRIMITIVE_TRIANGLES)
		outil.set_normal(Vector3.UP)
		for i in MORCEAUX:
			var points: Array[Vector3] = []
			for bout: int in [i, i + 1]:
				var part := lerpf(0.07, 1.0, float(bout) / MORCEAUX)
				# (Elle se recourbe vers l'arrière, et finit en pointe.)
				var courbe := -0.075 * part * part
				var large := 1.0 - pow(part, 9.0)
				for bord: float in bande:
					points.append(Vector3(part, 0.0, courbe + bord * large))
			for rang: int in [0, 1, 3, 0, 3, 2]:
				outil.add_vertex(points[rang])
		outil.commit(forme)
	return forme
