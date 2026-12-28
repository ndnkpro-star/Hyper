# sol_tranche.gd
# LE SOL COUPÉ EN DÉS DE PIERRE (étape 582, coup « Meurtre de corbeaux » de l'arme de jet) : des
# traits de lumière se croisent au sol, puis le sol saute en cubes bien nets, qui restent un
# moment de travers et se renfoncent. Un dessin seulement : rien de solide, le sol n'est pas cassé.
# C'est un EffetPonctuel : sa « taille » est le rayon (m) de la zone coupée ; la coop le recopie.
class_name SolTranche
extends EffetPonctuel

## Le côté d'un dé (m), et le jour entre deux dés.
const COTE: float = 0.52
const JOUR: float = 0.07
## Le temps (s) que mettent les traits à couper, puis un dé à sauter, et à se renfoncer.
const DUREE_COUPE: float = 0.07
const DUREE_SAUT: float = 0.42
const DUREE_FIN: float = 0.5
const COULEUR_TROU := Color(0.07, 0.05, 0.08, 0.95)

# Les formes, faites une seule fois.
static var _de: BoxMesh = null
static var _case: PlaneMesh = null

## La couleur des traits (sans teinte).
@export var couleur_traits: Color = Color(0.95, 0.9, 1.0, 1.0)

var temps: float = 0.0
var des: MultiMesh = null
# Pour chaque dé : sa place, quand il saute, sa hauteur, puis comment il retombe.
var places := PackedVector3Array()
var retards := PackedFloat32Array()
var hauteurs := PackedFloat32Array()
var penches: Array[Basis] = []
var restes := PackedFloat32Array()
var fini_de_sauter: bool = false


static func poser(scene: PackedScene, parent: Node, lieu: Vector3, sens: Vector3, rayon: float,
		couleur: Color) -> EffetPonctuel:
	var effet := EffetPonctuel.creer(scene, parent, lieu, rayon, couleur)
	var a_plat := Vector3(sens.x, 0.0, sens.z)
	if effet != null and a_plat.length() > 0.01:
		# Les coupes sont en biais, comme les vols des corbeaux.
		effet.global_basis = Basis.looking_at(a_plat, Vector3.UP) * Basis(Vector3.UP, PI / 4.0)
	return effet


func _ready() -> void:
	super()
	if _de == null:
		_de = BoxMesh.new()
		_de.size = Vector3(COTE - JOUR, COTE - JOUR, COTE - JOUR)
		_case = PlaneMesh.new()
		_case.size = Vector2(COTE, COTE)
	_choisir_les_des()
	_poser_le_trou()
	_poser_les_des()
	_tracer_les_coupes()


# Une grille, arrondie aux bords, un peu irrégulière.
func _choisir_les_des() -> void:
	var hasard := RandomNumberGenerator.new()
	hasard.seed = 582
	var rangs := ceili(taille / COTE)
	for i in range(-rangs, rangs + 1):
		for j in range(-rangs, rangs + 1):
			var place := Vector3(i * COTE, 0.0, j * COTE)
			var loin := place.length() / maxf(taille, 0.1)
			if loin > 1.0 + hasard.randf_range(-0.16, 0.1):
				continue
			places.append(place)
			retards.append(DUREE_COUPE + loin * 0.1)
			hauteurs.append(lerpf(0.95, 0.3, minf(loin, 1.0)) * hasard.randf_range(0.7, 1.25))
			restes.append(hasard.randf_range(-0.05, 0.16) * (1.2 - loin * 0.6))
			penches.append(Basis(Vector3.RIGHT, hasard.randf_range(-0.22, 0.22))
				* Basis(Vector3.BACK, hasard.randf_range(-0.22, 0.22))
				* Basis(Vector3.UP, hasard.randf_range(-0.12, 0.12)))


# Le noir entre les dés. (Au-dessus des dalles des Ruines, posées à 0,05 m.)
func _poser_le_trou() -> void:
	var cases := MultiMesh.new()
	cases.transform_format = MultiMesh.TRANSFORM_3D
	cases.mesh = _case
	cases.instance_count = places.size()
	for i in places.size():
		cases.set_instance_transform(i, Transform3D(Basis.IDENTITY, places[i]))
	var trou := MultiMeshInstance3D.new()
	trou.multimesh = cases
	trou.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var matiere := _matiere_plate(COULEUR_TROU, -15)
	trou.material_override = matiere
	trou.position.y = HAUTEUR_SOL + 0.014 - position.y
	add_child(trou)
	var effacer := trou.create_tween()
	effacer.tween_interval(maxf(duree - DUREE_FIN, 0.1))
	effacer.tween_property(matiere, "albedo_color:a", 0.0, DUREE_FIN * 0.9)


func _poser_les_des() -> void:
	des = MultiMesh.new()
	des.transform_format = MultiMesh.TRANSFORM_3D
	des.use_colors = true
	des.mesh = _de
	des.instance_count = places.size()
	var hasard := RandomNumberGenerator.new()
	hasard.seed = 5820
	for i in places.size():
		var ton := hasard.randf_range(0.82, 1.06)
		des.set_instance_color(i, Color(ton, ton, ton))
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = des
	var matiere := StandardMaterial3D.new()
	matiere.vertex_color_use_as_albedo = true
	matiere.albedo_color = ImpactChute.couleur_du_sol(self).darkened(0.18)
	StyleToon.rendre_toon(matiere)
	instance.material_override = matiere
	instance.position.y = -position.y
	add_child(instance)
	_placer_les_des()


# Les traits de lumière, dans les deux sens, un peu plus longs que la zone.
func _tracer_les_coupes() -> void:
	var rangs := ceili(taille / COTE)
	var traits := MultiMesh.new()
	traits.transform_format = MultiMesh.TRANSFORM_3D
	traits.mesh = _case
	traits.instance_count = rangs * 4
	var long := (taille * 2.0 + 2.4) / COTE
	for i in rangs * 2:
		var ecart := (i - rangs + 0.5) * COTE
		# (Les traits du milieu sont les plus longs.)
		var part := 1.0 - 0.45 * absf(ecart) / maxf(taille, 0.1)
		traits.set_instance_transform(i * 2, Transform3D(
			Basis.from_scale(Vector3(0.11, 1.0, long * part)), Vector3(ecart, 0.0, 0.0)))
		traits.set_instance_transform(i * 2 + 1, Transform3D(
			Basis.from_scale(Vector3(long * part, 1.0, 0.11)), Vector3(0.0, 0.0, ecart)))
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = traits
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var matiere := _matiere_plate(couleur_traits.lerp(_teinter(couleur_traits), 0.45), -13)
	instance.material_override = matiere
	instance.position.y = HAUTEUR_SOL + 0.03 - position.y
	add_child(instance)
	var effacer := instance.create_tween()
	effacer.tween_interval(DUREE_COUPE)
	effacer.tween_property(matiere, "albedo_color:a", 0.0, 0.32)


func _matiere_plate(couleur: Color, priorite: int) -> StandardMaterial3D:
	var matiere := StandardMaterial3D.new()
	matiere.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	matiere.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	matiere.albedo_color = couleur
	matiere.render_priority = priorite
	return matiere


func _process(delta: float) -> void:
	temps += delta
	# Entre le saut et la fin, plus rien ne bouge : rien à recalculer.
	if fini_de_sauter and temps < duree - DUREE_FIN:
		return
	fini_de_sauter = temps > DUREE_COUPE + 0.1 + DUREE_SAUT
	_placer_les_des()


func _placer_les_des() -> void:
	if des == null:
		return
	var fin := clampf((temps - duree + DUREE_FIN) / DUREE_FIN, 0.0, 1.0)
	# Le dessus d'un dé au repos est au ras du sol.
	var repos := HAUTEUR_SOL - (COTE - JOUR) * 0.5
	for i in places.size():
		var part := clampf((temps - retards[i]) / DUREE_SAUT, 0.0, 1.0)
		var saut := hauteurs[i] * 4.0 * part * (1.0 - part)
		var place := places[i] + Vector3.UP * (repos + saut + restes[i] * part - 0.75 * fin * fin)
		var penche := Basis.IDENTITY.slerp(penches[i], minf(part * 1.4, 1.0))
		des.set_instance_transform(i, Transform3D(penche, place))
