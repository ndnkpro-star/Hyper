# eclipse_maudite.gd
# L'ÉCLIPSE de M le Maudit (étape 583) : la salle s'éteint, une lune noire grossit au-dessus de lui.
# Il ne reste que quelques ronds de LUMIÈRE au sol... qui s'éteignent un par un. Quand la lune
# tombe, tout ce qui n'est pas dans la dernière lumière est frappé : c'est là qu'il faut être.
# (Elle épargne les alliés du héros : ils ne savent pas où aller. Étourdir ou briser M l'arrête.)
class_name EclipseMaudite
extends FrappeAuSol

const RAYON_LUMIERE: float = 1.8
const HAUTEUR_LUNE: float = 6.2
const RAYON_LUNE: float = 1.9
const CHUTE_LUNE: float = 0.3
## Une lumière qui va s'éteindre vacille pendant ce temps (s).
const VACILLE: float = 0.7
const OR := Color(1.0, 0.9, 0.62)
## Ce qui reste de la lumière de la salle (l'œil voit un dixième de lumière comme un tiers), et le
## voile de nuit posé sur le sol : il s'épaissit jusqu'à la chute.
const NUIT: float = 0.1
const VOILE := Color(0.07, 0.0, 0.13, 0.0)
## Quand la lune tombe, tout le sol s'éclaire de violet, sauf la dernière lumière.
const FORCE_ECLAT: float = 0.75

static var _cone: GradientTexture2D = null

## Les lumières, au sol ; la DERNIÈRE de la liste est celle qui reste.
var lumieres := PackedVector3Array()
var sols: StandardMaterial3D = null
var lune: Node3D = null
var halo: MeshInstance3D = null
# Pour chaque lumière : ses deux matériaux (la colonne, le rond) et ses deux dessins.
var matieres: Array[Array] = []
var dessins: Array[Node3D] = []
var assombrie: bool = false


func _init() -> void:
	couleur = Color(0.6, 0.1, 0.75)
	scene_impact = null
	duree_effacement = 0.8


func reglages_coop() -> Dictionary:
	return {"lumieres": lumieres}


func appliquer_reglages_coop(reglages: Dictionary) -> void:
	lumieres = reglages.get("lumieres", PackedVector3Array()) as PackedVector3Array


func _ready() -> void:
	super()
	# Pas de rond rouge : c'est toute la salle qui est dangereuse.
	disque.visible = false
	remplissage.visible = false
	_couvrir_le_sol()
	_former_la_lune()
	for lieu in lumieres:
		_allumer(lieu)
	assombrie = true
	ObscuriteSalle.assombrir(self, NUIT, 0.7)


func _exit_tree() -> void:
	_rallumer_la_salle(0.4)


func _rallumer_la_salle(duree: float) -> void:
	if assombrie:
		assombrie = false
		ObscuriteSalle.eclaircir(self, duree)


## M a été étourdi ou brisé : la lune se dissout, il ne se passe rien.
func annuler() -> void:
	if a_frappe:
		return
	EffetPonctuel.creer(LanceurSort.SCENE_ECLAT_LANCER, get_parent(), lune.global_position, 3.0,
		OR)
	queue_free()


func _couvrir_le_sol() -> void:
	sols = StandardMaterial3D.new()
	sols.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sols.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sols.disable_receive_shadows = true
	sols.albedo_color = VOILE
	sols.render_priority = -2
	for rectangle in Salle.rectangles_du_sol(self):
		var plan := PlaneMesh.new()
		plan.size = rectangle.size
		var milieu := rectangle.get_center()
		_poser(plan, sols, Vector3(milieu.x, 0.075, milieu.y))


func _poser(forme: Mesh, materiau: Material, lieu: Vector3) -> MeshInstance3D:
	var dessin := MeshInstance3D.new()
	dessin.mesh = forme
	dessin.material_override = materiau
	dessin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dessin.top_level = true
	dessin.position = lieu
	add_child(dessin)
	return dessin


func _former_la_lune() -> void:
	lune = Node3D.new()
	add_child(lune)
	lune.position.y = HAUTEUR_LUNE
	var boule := SphereMesh.new()
	boule.radius = RAYON_LUNE
	boule.height = RAYON_LUNE * 2.0
	boule.radial_segments = 32
	boule.rings = 16
	var noir := StandardMaterial3D.new()
	noir.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	noir.albedo_color = Color(0.02, 0.0, 0.04)
	var corps := MeshInstance3D.new()
	corps.mesh = boule
	corps.material_override = noir
	corps.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lune.add_child(corps)
	# Sa couronne : un anneau de feu violet, toujours face à la caméra.
	var carre := QuadMesh.new()
	carre.size = Vector2.ONE * RAYON_LUNE * 2.0 / MateriauxEffets.PLACE_ANNEAU * 1.06
	halo = MeshInstance3D.new()
	halo.mesh = carre
	halo.material_override = MateriauxEffets.materiau_lumineux(
		MateriauxEffets.image_anneau(), Color(1.0, 0.35, 0.75), true, true)
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lune.add_child(halo)
	lune.scale = Vector3.ONE * 0.05


# Un rond de lumière au sol, et la colonne qui tombe du ciel.
func _allumer(lieu: Vector3) -> void:
	if _cone == null:
		var degrade := Gradient.new()
		degrade.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.55)])
		_cone = GradientTexture2D.new()
		_cone.gradient = degrade
		_cone.width = 4
		_cone.height = 64
		_cone.fill_from = Vector2(0.0, 0.0)
		_cone.fill_to = Vector2(0.0, 1.0)
	var colonne := CylinderMesh.new()
	colonne.top_radius = RAYON_LUMIERE * 0.55
	colonne.bottom_radius = RAYON_LUMIERE
	colonne.height = 5.0
	colonne.cap_top = false
	colonne.cap_bottom = false
	colonne.radial_segments = 24
	colonne.rings = 1
	var rayons := MateriauxEffets.materiau_lumineux(_cone, OR, true, false)
	rayons.cull_mode = BaseMaterial3D.CULL_DISABLED
	var rond := CylinderMesh.new()
	rond.top_radius = RAYON_LUMIERE
	rond.bottom_radius = RAYON_LUMIERE
	rond.height = 0.01
	rond.radial_segments = 32
	rond.rings = 1
	var clarte := StandardMaterial3D.new()
	clarte.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	clarte.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	clarte.disable_receive_shadows = true
	clarte.albedo_color = OR
	matieres.append([rayons, clarte])
	dessins.append(_poser(colonne, rayons, lieu + Vector3.UP * 2.55))
	dessins.append(_poser(rond, clarte, Vector3(lieu.x, 0.095, lieu.z)))


# Quand la lumière n° « rang » s'éteint (s) ; la dernière, jamais.
func _extinction(rang: int) -> float:
	var autres := lumieres.size() - 1
	if rang >= autres:
		return INF
	return delai * lerpf(0.38, 0.7, float(rang) / maxf(autres - 1, 1.0))


func _pendant_l_annonce(ecoule: float) -> void:
	var part := clampf(ecoule / maxf(delai, 0.01), 0.0, 1.0)
	sols.albedo_color.a = 0.3 * minf(ecoule / 0.7, 1.0) + 0.38 * part \
		+ 0.04 * sin(ecoule * lerpf(4.0, 18.0, part))
	# La lune grossit, tremble, puis tombe.
	var chute := clampf((ecoule - (delai - CHUTE_LUNE)) / CHUTE_LUNE, 0.0, 1.0)
	lune.scale = Vector3.ONE * (0.05 + 0.95 * ease(minf(part * 1.25, 1.0), 0.6))
	lune.position = Vector3(0.05 * part * sin(ecoule * 41.0), HAUTEUR_LUNE * (1.0 - chute * chute),
		0.05 * part * cos(ecoule * 37.0))
	halo.scale = Vector3.ONE * (1.0 + 0.06 * sin(ecoule * 9.0))
	for i in lumieres.size():
		_eclairer(i, ecoule, _extinction(i))


func _eclairer(rang: int, ecoule: float, fin: float) -> void:
	var force := clampf(ecoule / 0.4, 0.0, 1.0)
	if ecoule >= fin:
		force = 0.0
	elif ecoule > fin - VACILLE:
		force *= 0.3 + 0.7 * absf(sin((fin - ecoule) * 26.0))
	(matieres[rang][0] as StandardMaterial3D).albedo_color.a = 0.75 * force
	(matieres[rang][1] as StandardMaterial3D).albedo_color.a = 0.5 * force
	for dessin: Node3D in [dessins[rang * 2], dessins[rang * 2 + 1]]:
		dessin.visible = force > 0.0


func _frapper() -> void:
	super()
	lune.visible = false
	sols.albedo_color = Color(0.5, 0.12, 0.72, FORCE_ECLAT)
	Ressenti.secouer(1.0)
	EffetPonctuel.creer(FrappePiece.SCENE_CHUTE, get_parent(), global_position, 5.0,
		ImpactChute.couleur_du_sol(self))
	_rallumer_la_salle(0.7)


func _pendant_l_effacement(fin: float) -> void:
	sols.albedo_color.a = FORCE_ECLAT * (1.0 - fin) * (1.0 - fin)
	for i in lumieres.size():
		_eclairer(i, 1.0, INF if i == lumieres.size() - 1 and fin < 0.6 else 0.0)


# Le héros, où qu'il soit, sauf dans la dernière lumière.
func _peut_toucher(cible: Node3D, _marge: float = MARGE_CORPS) -> bool:
	if cible == null or not cible.is_in_group(Ennemi.GROUPE_CIBLES):
		return false
	if cible.has_method("peut_etre_touche") and not cible.call("peut_etre_touche"):
		return false
	return lumieres.is_empty() or not _dans_la_lumiere(cible.global_position, lumieres.size() - 1)


func _dans_la_lumiere(point: Vector3, rang: int) -> bool:
	var ecart := Vector2(point.x - lumieres[rang].x, point.z - lumieres[rang].z)
	return ecart.length() <= RAYON_LUMIERE + 0.25
