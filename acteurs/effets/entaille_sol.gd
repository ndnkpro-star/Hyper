# entaille_sol.gd
# La GROSSE ENTAILLE du Fend-terre (étape 520, coup de l'épée) : l'épée s'abat et le sol s'ouvre
# devant le héros, sur « taille » mètres : une crevasse sombre aux bords dentelés, brûlante au
# début, des pierres soulevées de chaque côté, et la poussière (particules de la scène
# acteurs/effets/sorts/entaille_sol.tscn). Puis tout s'efface.
# L'entaille part de ce nœud vers son avant (-Z) : c'est un EffetPonctuel, la coop le recopie avec
# son orientation.
class_name EntailleSol
extends EffetPonctuel

const COULEUR_CREVASSE := Color(0.09, 0.06, 0.07, 0.95)
const PIERRES: int = 12
## Largeur (m) de la crevasse au plus large, pour une entaille de 4 m.
const LARGEUR: float = 0.8

# Les formes de la crevasse et de ses bords (longues de 1 m), et la pierre : faites une seule fois.
static var _crevasse: ArrayMesh = null
static var _bords: ArrayMesh = null
static var _pierre: BoxMesh = null

## La couleur des bords brûlants (sans teinte).
@export var couleur_bords: Color = Color(1.0, 0.72, 0.3, 1.0)


static func poser(scene: PackedScene, parent: Node, lieu: Vector3, sens: Vector3,
		longueur: float, couleur: Color) -> EffetPonctuel:
	var effet := EffetPonctuel.creer(scene, parent, lieu, longueur, couleur)
	if effet != null:
		effet.global_basis = Basis.looking_at(sens, Vector3.UP)
	return effet


func _ready() -> void:
	super()
	if _crevasse == null:
		_crevasse = _forme_entaille(1.0)
		_bords = _forme_entaille(1.45)
	var bords := _poser_forme(_bords, _teinter(couleur_bords), 0.0, -16)
	var trou := _poser_forme(_crevasse, COULEUR_CREVASSE, 0.012, -15)
	# Elle s'ouvre d'un coup, de la lame vers le bout.
	for forme: MeshInstance3D in [bords, trou]:
		forme.scale = Vector3(taille * 0.12, 1.0, taille * 0.12)
		forme.create_tween().tween_property(forme, "scale", Vector3(taille / 4.0, 1.0, taille), 0.12) \
			.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	var refroidir := bords.create_tween()
	refroidir.tween_interval(0.25)
	refroidir.tween_property(bords.material_override, "albedo_color:a", 0.0, 0.7)
	var fermer := trou.create_tween()
	fermer.tween_interval(maxf(duree - 0.7, 0.1))
	fermer.tween_property(trou.material_override, "albedo_color:a", 0.0, 0.55)
	_soulever_les_pierres()


func _poser_forme(
		forme: ArrayMesh, couleur: Color, en_plus: float, priorite: int) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = forme
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau.albedo_color = couleur
	# Au-dessus des ombres peintes, sous les cercles des attaques (voir GrandDecor).
	materiau.render_priority = priorite
	instance.material_override = materiau
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# (Au-dessus des dalles des Ruines, posées à 0,05 m, et de leurs ombres peintes.)
	instance.position.y = HAUTEUR_SOL + 0.012 + en_plus - position.y
	add_child(instance)
	return instance


# Les dalles cassées se dressent de chaque côté, puis retombent. (Une seule MultiMesh.)
func _soulever_les_pierres() -> void:
	if _pierre == null:
		_pierre = BoxMesh.new()
		_pierre.size = Vector3(0.42, 0.26, 0.5)
	var toutes := MultiMesh.new()
	toutes.transform_format = MultiMesh.TRANSFORM_3D
	toutes.mesh = _pierre
	toutes.instance_count = PIERRES
	var hasard := RandomNumberGenerator.new()
	hasard.seed = 520
	for i in PIERRES:
		var part := (floorf(i / 2.0) + 0.5) / (PIERRES / 2.0)
		var cote := -1.0 if i % 2 == 0 else 1.0
		var ecart := LARGEUR * taille / 4.0 * (0.62 * sin(PI * minf(part + 0.15, 1.0)) + 0.18)
		var base := Basis(Vector3.BACK, -cote * hasard.randf_range(0.45, 0.95)) \
			* Basis(Vector3.UP, hasard.randf_range(-0.6, 0.6))
		base = base.scaled(Vector3.ONE * hasard.randf_range(0.6, 1.15) * lerpf(1.0, 0.6, part))
		var place := Vector3(cote * ecart, 0.03, -part * taille + hasard.randf_range(-0.12, 0.12))
		toutes.set_instance_transform(i, Transform3D(base, place))
	var pierres := MultiMeshInstance3D.new()
	pierres.multimesh = toutes
	var materiau := StandardMaterial3D.new()
	materiau.albedo_color = ImpactChute.couleur_du_sol(self).darkened(0.35)
	StyleToon.rendre_toon(materiau)
	pierres.material_override = materiau
	pierres.position.y = -0.4 - position.y
	add_child(pierres)
	var mouvement := pierres.create_tween()
	mouvement.tween_property(pierres, "position:y", 0.12 - position.y, 0.1) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	mouvement.tween_interval(maxf(duree - 0.75, 0.1))
	mouvement.tween_property(pierres, "position:y", -0.45 - position.y, 0.5) \
		.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)


# Une longue déchirure dentelée de 1 m vers -Z, large de LARGEUR (× « gros »), pointue aux bouts.
static func _forme_entaille(gros: float) -> ArrayMesh:
	var hasard := RandomNumberGenerator.new()
	hasard.seed = 5201
	var outil := SurfaceTool.new()
	outil.begin(Mesh.PRIMITIVE_TRIANGLES)
	outil.set_normal(Vector3.UP)
	var morceaux := 11
	var avant_gauche := Vector3(0.0, 0.0, 0.02)
	var avant_droite := avant_gauche
	for i in range(1, morceaux + 1):
		var part := float(i) / morceaux
		var milieu := hasard.randf_range(-0.1, 0.1) * sin(PI * part)
		var demi := LARGEUR * 0.5 * gros * pow(sin(PI * pow(part, 0.6)), 0.8)
		demi *= hasard.randf_range(0.65, 1.15)
		if i == morceaux:
			demi = 0.0
			milieu = 0.0
		var gauche := Vector3(milieu - demi, 0.0, -part)
		var droite := Vector3(milieu + demi, 0.0, -part)
		for point: Vector3 in [
			avant_gauche, gauche, droite, avant_gauche, droite, avant_droite,
		]:
			outil.add_vertex(point)
		avant_gauche = gauche
		avant_droite = droite
	return outil.commit()
