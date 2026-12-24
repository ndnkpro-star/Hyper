# impact_chute.gd
# Un corps lourd s'écrase au sol (étape 457 : un ennemi projeté, voir ChuteProjetee) : la poussière
# jaillit en couronne, des éclats de pierre sautent (particules de la scène
# acteurs/effets/sorts/impact_chute.tscn), une onde court au sol (EffetPonctuel), et le sol se
# FISSURE en étoile si l'impact est assez fort ; la fissure s'efface.
# Un effet de taille plus petite que TAILLE_FISSURE (le départ du vol, un choc contre un mur) n'a
# que la poussière et les éclats.
class_name ImpactChute
extends EffetPonctuel

const TAILLE_FISSURE: float = 1.0
## Rayon de la fissure, en part de la taille de l'effet.
const PART_FISSURE: float = 1.15
const NOMBRE_BRANCHES: int = 8
const COULEUR_FISSURE := Color(0.1, 0.07, 0.07, 0.8)
## Sans fiche de décor (hub, salle d'essai) : une poussière beige.
const COULEUR_SANS_DECOR := Color(0.86, 0.79, 0.68)

# La forme de la fissure, faite une seule fois et partagée.
static var _forme_fissure: ArrayMesh = null


## La couleur de la poussière du monde où se trouve « noeud » (DecorMonde.couleur_poussiere).
static func couleur_du_sol(noeud: Node) -> Color:
	var partie := noeud.get_tree().get_first_node_in_group(&"partie")
	var monde: Monde = partie.get(&"monde") as Monde if partie != null else null
	if monde == null or monde.decor == null:
		return COULEUR_SANS_DECOR
	return monde.decor.couleur_poussiere


func _ready() -> void:
	# Un petit impact n'a pas d'onde au sol.
	avec_onde = avec_onde and taille >= TAILLE_FISSURE
	super()
	if taille >= TAILLE_FISSURE:
		_fissurer()


func _fissurer() -> void:
	var fissure := MeshInstance3D.new()
	fissure.mesh = _forme_de_fissure()
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau.albedo_color = COULEUR_FISSURE
	# Sous les cercles des attaques, au-dessus des ombres peintes (voir GrandDecor).
	materiau.render_priority = -15
	fissure.material_override = materiau
	fissure.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fissure.position.y = HAUTEUR_SOL + 0.012 - position.y
	fissure.rotation.y = randf() * TAU
	add_child(fissure)
	var rayon := taille * PART_FISSURE
	fissure.scale = Vector3(rayon * 0.35, 1.0, rayon * 0.35)
	var animation := fissure.create_tween()
	animation.tween_property(fissure, "scale", Vector3(rayon, 1.0, rayon), 0.09) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	animation.tween_interval(maxf(duree - 0.55, 0.05))
	animation.tween_property(materiau, "albedo_color:a", 0.0, 0.42)


# Des branches en zigzag, larges au centre et pointues au bout (rayon 1 m, à plat).
static func _forme_de_fissure() -> ArrayMesh:
	if _forme_fissure != null:
		return _forme_fissure
	var hasard := RandomNumberGenerator.new()
	hasard.seed = 457
	var outil := SurfaceTool.new()
	outil.begin(Mesh.PRIMITIVE_TRIANGLES)
	outil.set_normal(Vector3.UP)
	for i in NOMBRE_BRANCHES:
		var angle := TAU * (i + hasard.randf_range(-0.3, 0.3)) / NOMBRE_BRANCHES
		var longueur := hasard.randf_range(0.6, 1.0)
		_ajouter_une_branche(outil, Vector3.ZERO, angle, longueur, 0.075, hasard)
		# Une petite branche de côté, une fois sur deux.
		if i % 2 == 0:
			var depart := Vector3(cos(angle), 0.0, sin(angle)) * longueur * 0.45
			_ajouter_une_branche(outil, depart, angle + hasard.randf_range(0.5, 0.9),
				longueur * 0.4, 0.04, hasard)
	_forme_fissure = outil.commit()
	return _forme_fissure


static func _ajouter_une_branche(outil: SurfaceTool, depart: Vector3, angle: float,
		longueur: float, largeur: float, hasard: RandomNumberGenerator) -> void:
	var avant := Vector3(cos(angle), 0.0, sin(angle))
	var cote := Vector3(-avant.z, 0.0, avant.x)
	var morceaux := 4
	var milieu := depart
	var demi := largeur / 2.0
	for i in morceaux:
		var part := (i + 1.0) / morceaux
		var suivant := depart + avant * longueur * part
		if i < morceaux - 1:
			suivant += cote * hasard.randf_range(-0.09, 0.09)
		var demi_suivant := largeur / 2.0 * (1.0 - part)
		for point: Vector3 in [
			milieu + cote * demi, suivant + cote * demi_suivant, suivant - cote * demi_suivant,
			milieu + cote * demi, suivant - cote * demi_suivant, milieu - cote * demi,
		]:
			outil.add_vertex(point)
		milieu = suivant
		demi = demi_suivant
