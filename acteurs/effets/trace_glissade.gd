# trace_glissade.gd
# Les deux TRACES DE FREINAGE laissées par la glissade de la Charge du tigre (étape 572) : deux
# bandes sombres, longues de « taille » mètres vers l'avant de ce nœud (-Z), qui s'allongent
# pendant la glissade puis s'effacent. (C'est un EffetPonctuel : la coop le recopie.)
class_name TraceGlissade
extends EffetPonctuel

const COULEUR := Color(0.12, 0.09, 0.08, 0.55)
## L'écart (m) entre ses deux pieds, et la largeur (m) d'une bande.
const ECART: float = 0.34
const LARGEUR: float = 0.13

# La forme d'une bande (longue de 1 m), faite une seule fois.
static var _bande: ArrayMesh = null

## Le temps (s) que met la trace à s'allonger (la durée de la glissade).
@export var duree_glissade: float = 0.3


func _ready() -> void:
	super()
	if _bande == null:
		_bande = _forme_de_bande()
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau.albedo_color = COULEUR
	# Au-dessus des ombres peintes, sous les cercles des attaques (voir GrandDecor).
	materiau.render_priority = -15
	for cote: float in [-0.5, 0.5]:
		var bande := MeshInstance3D.new()
		bande.mesh = _bande
		bande.material_override = materiau
		bande.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bande.position = Vector3(cote * ECART, HAUTEUR_SOL + 0.012 - position.y, 0.0)
		# (Le pied de devant freine un peu plus loin que l'autre.)
		var longueur := taille * (1.0 if cote > 0.0 else 0.82)
		bande.scale = Vector3(1.0, 1.0, longueur * 0.05)
		add_child(bande)
		bande.create_tween().tween_property(bande, "scale:z", longueur, duree_glissade) \
			.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	var effacer := create_tween()
	effacer.tween_interval(maxf(duree - 0.6, 0.1))
	effacer.tween_property(materiau, "albedo_color:a", 0.0, 0.5)


# Une bande de 1 m vers -Z, pointue au départ, large à l'arrivée.
static func _forme_de_bande() -> ArrayMesh:
	var outil := SurfaceTool.new()
	outil.begin(Mesh.PRIMITIVE_TRIANGLES)
	outil.set_normal(Vector3.UP)
	var demi := LARGEUR / 2.0
	var depart := Vector3(0.0, 0.0, 0.0)
	var gauche := Vector3(-demi, 0.0, -0.45)
	var droite := Vector3(demi, 0.0, -0.45)
	var bout_gauche := Vector3(-demi, 0.0, -1.0)
	var bout_droit := Vector3(demi, 0.0, -1.0)
	for point: Vector3 in [
		depart, gauche, droite, gauche, bout_gauche, bout_droit, gauche, bout_droit, droite,
	]:
		outil.add_vertex(point)
	return outil.commit()
