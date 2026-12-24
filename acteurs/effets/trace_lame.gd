# trace_lame.gd
# La TRACE d'un coup d'épée (étape 520, les nouveaux coups de l'épée) : un grand croissant de
# lumière qui suit la lame et s'efface derrière elle. L'arc est dessiné dans le plan X (devant) /
# Y (haut) de ce nœud : c'est celui qui pose l'effet qui le tourne (son orientation passe aussi en
# coop : c'est un EffetPonctuel, avec sa scène).
#   TraceLame.poser(scene, parent, centre, base, taille, couleur)
# Les scènes sont dans acteurs/effets/sorts/ : trace_bond (du haut vers l'avant), trace_lune (demi-
# cercle au-dessus de la tête), trace_croix (une branche du X), trace_grace (l'épée qui se plante).
class_name TraceLame
extends EffetPonctuel

const SHADER: Shader = preload("res://systemes/visuel/trace_lame.gdshader")
const MORCEAUX: int = 22

# Les formes, faites une fois par sorte de trace (partagées).
static var _croissants: Dictionary = {}

@export_group("Trace")
## D'où part la lame et où elle arrive (degrés ; 0 = droit devant, 90 = au-dessus de la tête).
@export var angle_debut: float = 120.0
@export var angle_fin: float = -25.0
## Rayon de l'arc (m, pour une taille de 1) et épaisseur du croissant en son milieu.
@export var rayon: float = 1.0
@export var epaisseur: float = 0.45
## Temps (s) que met la lame à parcourir l'arc, puis la trace à s'effacer.
@export var duree_coup: float = 0.1
@export var duree_effacement: float = 0.2
## Longueur de la queue (1 = tout l'arc) : la trace s'efface derrière la lame.
@export var queue: float = 0.9
## Temps (s) pendant lequel la trace entière reste là avant de s'effacer (le X).
@export var tenue: float = 0.0


static func poser(scene: PackedScene, parent: Node, centre: Vector3, base: Basis,
		nouvelle_taille: float, couleur: Color) -> EffetPonctuel:
	var effet := EffetPonctuel.creer(scene, parent, centre, nouvelle_taille, couleur)
	if effet != null:
		effet.global_basis = base.orthonormalized()
	return effet


func _ready() -> void:
	super()
	var croissant := MeshInstance3D.new()
	croissant.mesh = _croissant()
	croissant.scale = Vector3.ONE * taille
	croissant.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var materiau := ShaderMaterial.new()
	materiau.shader = SHADER
	materiau.render_priority = 2
	materiau.set_shader_parameter("couleur", teinte if teinte.a > 0.0 else Color(0.8, 0.9, 1.0))
	materiau.set_shader_parameter("avance", 0.0)
	materiau.set_shader_parameter("queue", queue)
	croissant.material_override = materiau
	add_child(croissant)
	var animation := croissant.create_tween()
	animation.tween_property(materiau, "shader_parameter/avance", 1.0, duree_coup) \
		.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	if tenue > 0.0:
		animation.tween_interval(tenue)
	animation.tween_property(materiau, "shader_parameter/avance", 1.05 + queue, duree_effacement)


# Un croissant : épais au milieu, pointu aux deux bouts, de angle_debut à angle_fin.
func _croissant() -> ArrayMesh:
	var cle := "%d|%d|%.2f|%.2f" % [int(angle_debut), int(angle_fin), rayon, epaisseur]
	if _croissants.has(cle):
		return _croissants[cle] as ArrayMesh
	var points := PackedVector3Array()
	var normales := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for i in MORCEAUX + 1:
		var part := float(i) / MORCEAUX
		var angle := deg_to_rad(lerpf(angle_debut, angle_fin, part))
		var sens := Vector3(cos(angle), sin(angle), 0.0)
		# (La pointe de la lame va plus loin que sa garde : le croissant est plus gros vers la fin.)
		var gros := pow(sin(PI * pow(part, 0.75)), 0.7) * epaisseur
		points.append(sens * (rayon - gros))
		points.append(sens * rayon)
		for bord in 2:
			normales.append(Vector3.BACK)
			uvs.append(Vector2(part, bord))
		if i < MORCEAUX:
			var n := i * 2
			indices.append_array([n, n + 1, n + 3, n, n + 3, n + 2])
	var listes := []
	listes.resize(Mesh.ARRAY_MAX)
	listes[Mesh.ARRAY_VERTEX] = points
	listes[Mesh.ARRAY_NORMAL] = normales
	listes[Mesh.ARRAY_TEX_UV] = uvs
	listes[Mesh.ARRAY_INDEX] = indices
	var forme := ArrayMesh.new()
	forme.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, listes)
	_croissants[cle] = forme
	return forme
