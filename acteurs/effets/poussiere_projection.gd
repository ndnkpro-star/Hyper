# poussiere_projection.gd
# LA POUSSIÈRE du héros projeté par une poussée (atelier 3D, 30/12/2026, idée « le panache ») : elle
# montre d'où il vient et la distance qu'il a parcourue.
# - Un gros nuage là où il a été frappé, de grosses bouffées rondes tout le long du chemin (elles
#   naissent sous ses pieds au fur et à mesure, de plus en plus hautes), les deux dernières à ses
#   talons ; quelques gravillons. Le début du chemin s'efface en premier.
# - Debout : ses pieds laissent deux fins sillons.
# - Couché (il roule, en travers du chemin) : la traînée est aussi large que lui, de la tête aux
#   pieds. Épaisse là où il touche le sol, presque rien pendant qu'il rebondit ; à chaque choc, un
#   nuage tout le long du corps et trois éraflures au sol ; un dernier quand il retombe, un poing
#   au sol.
# - Elle suit sa VRAIE place : 6 m, 12 m, ou moins s'il heurte un mur.
# Trois dessins en tout, quel que soit le nombre de bouffées. Un dessin seulement : aucun dégât.
# Posée par ProjectionJoueur, chez soi et chez les coéquipiers ; elle disparaît toute seule.
class_name PoussiereProjection
extends Node3D

const FICHIER: String = "res://modeles/effets/sorts/poussiere_projection.glb"
## Une bouffée tous les tant de mètres, et au plus tant de bouffées et de gravillons.
const ECART: float = 0.36
const BOUFFEES_MAX: int = 96
const CAILLOUX_MAX: int = 24
## Le temps (s) d'une bouffée : elle gonfle, elle tient, elle s'efface en rétrécissant.
const GONFLE: float = 0.10
const VIE: float = 1.05
const EFFACE: float = 0.45
## Au-dessus du sol (m) : les dalles des Ruines dépassent de 5 cm.
const SOL: float = 0.07
## Les deux sillons : l'écart des pieds (m, de chaque côté du chemin), la largeur, la couleur, et
## le temps (s) avant qu'ils s'effacent, puis pour s'effacer.
const PIEDS: float = 0.25
const LARGE_SILLON: float = 0.085
const COULEUR_SILLON := Color(0.13, 0.09, 0.06, 0.55)
const TENUE_SILLON: float = 0.9
const FONTE_SILLON: float = 0.6
## Couché : de la tête aux pieds (m, vers le côté des pieds ; mesuré sur l'animation, à sa taille du
## jeu), et les endroits qui frottent : la tête, la hanche, les pieds.
const TETE: float = -1.35
const BOTTES: float = 0.70
const FROTTE: Array[float] = [-1.0, -0.15, 0.55]
const ECART_COUCHE: float = 0.29
## Il retombe accroupi : le milieu de son corps, vers l'avant (m).
const RECU: float = 0.42

static var _bouffee: Mesh = null
static var _caillou: Mesh = null
static var _matiere: StandardMaterial3D = null

var suivi: Node3D = null
var couche: bool = false
# D'où il part, et jusqu'où il doit aller (m).
var depart: Vector3 = Vector3.ZERO
var distance: float = 6.0
var parcouru: float = 0.0
var semees: int = 0
var fini: bool = false
var temps: float = 0.0
# Chaque bouffée : sa place, sa taille, son tour, sa naissance (s), sa dérive (m/s).
var bouffees: Array[Dictionary] = []
var cailloux: Array[Dictionary] = []
var nuage: MultiMesh = null
var gravier: MultiMesh = null
var sillons: MeshInstance3D = null
var chemin := PackedVector3Array()
# Couché : quand il touche le sol (s), et la dernière fois.
var chocs: Array[float] = []
var dernier_choc: float = 0.0
var eraflures := PackedVector3Array()
var matiere_sillons: StandardMaterial3D = null


# « qui » : le héros (ou un coéquipier), au moment où il est frappé ; « longueur » : la distance (m)
# prévue ; « au_sol » : il roule, couché.
static func creer(qui: Node3D, longueur: float, au_sol: bool) -> PoussiereProjection:
	if qui == null or not qui.is_inside_tree() or not _charger():
		return null
	var poussiere := PoussiereProjection.new()
	poussiere.name = "PoussiereProjection"
	poussiere.suivi = qui
	poussiere.distance = maxf(longueur, 0.5)
	poussiere.couche = au_sol
	poussiere.top_level = true
	poussiere.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var parent: Node = qui.get_parent() if qui.get_parent() != null else qui.get_tree().current_scene
	parent.add_child(poussiere)
	poussiere.global_transform = Transform3D.IDENTITY
	poussiere._commencer()
	return poussiere


static func _charger() -> bool:
	if _bouffee != null:
		return true
	if not ResourceLoader.exists(FICHIER):
		return false
	var modele := (load(FICHIER) as PackedScene).instantiate()
	for trouve in modele.find_children("*", "MeshInstance3D", true, false):
		var forme := trouve as MeshInstance3D
		if forme.name == "Bouffee":
			_bouffee = forme.mesh
		elif forme.name == "Caillou":
			_caillou = forme.mesh
	modele.free()
	_matiere = StandardMaterial3D.new()
	_matiere.vertex_color_use_as_albedo = true
	_matiere.vertex_color_is_srgb = true
	StyleToon.rendre_toon(_matiere)
	return _bouffee != null and _caillou != null


# Le coup : le nuage du choc, en couronne autour de ses pieds.
func _commencer() -> void:
	depart = suivi.global_position
	nuage = _dessin(_bouffee, BOUFFEES_MAX)
	gravier = _dessin(_caillou, CAILLOUX_MAX)
	for i in 5:
		var angle := TAU * i / 5.0 + 0.35
		var vers := Vector3(cos(angle), 0.0, sin(angle))
		_souffler(depart + vers * 0.42, 0.37 * randf_range(0.85, 1.15), vers * 0.6, 0.15)
	_lancer_des_cailloux(depart, 6)
	chemin.append(depart)
	sillons = MeshInstance3D.new()
	sillons.mesh = ArrayMesh.new()
	matiere_sillons = StandardMaterial3D.new()
	matiere_sillons.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	matiere_sillons.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	matiere_sillons.cull_mode = BaseMaterial3D.CULL_DISABLED
	matiere_sillons.albedo_color = COULEUR_SILLON
	sillons.material_override = matiere_sillons
	sillons.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sillons)


func _dessin(forme: Mesh, combien: int) -> MultiMesh:
	var plusieurs := MultiMesh.new()
	plusieurs.transform_format = MultiMesh.TRANSFORM_3D
	plusieurs.mesh = forme
	plusieurs.instance_count = combien
	plusieurs.visible_instance_count = 0
	var dessin := MultiMeshInstance3D.new()
	dessin.multimesh = plusieurs
	dessin.material_override = _matiere
	dessin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# (Les bouffées changent à chaque image : une boîte large et fixe, au lieu de la recalculer.)
	dessin.custom_aabb = AABB(Vector3.ONE * -500.0, Vector3.ONE * 1000.0)
	add_child(dessin)
	return plusieurs


func _souffler(place: Vector3, taille: float, derive: Vector3, attente: float = 0.0) -> void:
	if bouffees.size() < BOUFFEES_MAX:
		var haut := depart.y + SOL * 0.5 + maxf(place.y - depart.y, 0.0)
		bouffees.append({"place": Vector3(place.x, haut, place.z), "taille": taille,
			"tour": randf() * TAU, "ne": temps, "derive": derive, "attente": attente})


func _lancer_des_cailloux(place: Vector3, combien: int) -> void:
	for i in combien:
		if cailloux.size() >= CAILLOUX_MAX:
			return
		var angle := randf() * TAU
		cailloux.append({"place": place + Vector3.UP * SOL, "ne": temps,
			"taille": randf_range(0.035, 0.07),
			"vitesse": Vector3(cos(angle) * 1.3, randf_range(2.0, 3.6), sin(angle) * 1.3)})


# Il roule : les instants (s) où son corps retombe au sol. Entre deux, il est en l'air.
func annoncer_les_chocs(instants: Array[float]) -> void:
	chocs = instants


# De 0 (il frotte le sol) à 1 (au plus haut de son rebond).
func _en_l_air() -> float:
	var avant := 0.0
	for choc in chocs:
		if temps < choc:
			return sin(PI * clampf((temps - avant) / (choc - avant), 0.0, 1.0))
		avant = choc
	return 0.0


# Le corps tombe de tout son long : un nuage de chaque côté de lui, et des éraflures.
func _choc(force: float) -> void:
	var sens := _sens()
	var cote := sens.cross(Vector3.UP)
	for i in 8:
		var angle := TAU * (i + 0.5) / 8.0 + randf_range(-0.15, 0.15)
		var le_long := lerpf(TETE, BOTTES, 0.5 + 0.56 * cos(angle))
		var vers := (cote * cos(angle) * 0.5 + sens * sin(angle)).normalized()
		_souffler(suivi.global_position + cote * le_long + sens * sin(angle) * 0.52,
			0.30 * force * randf_range(0.85, 1.2), vers * 0.8 + sens * 0.5)
	_lancer_des_cailloux(suivi.global_position + cote * FROTTE[randi() % FROTTE.size()], 2)
	for place in FROTTE:
		_erafler(suivi.global_position + cote * (place + randf_range(-0.12, 0.12)), sens, cote, force)


# Une éraflure au sol, dans le sens du chemin : fine aux deux bouts.
func _erafler(place: Vector3, sens: Vector3, cote: Vector3, force: float) -> void:
	var long := 0.42 * force * randf_range(0.8, 1.2)
	var milieu := Vector3(place.x, depart.y + SOL, place.z)
	var large := cote * LARGE_SILLON * 0.6
	var avant := milieu + sens * long
	var arriere := milieu - sens * long
	eraflures.append_array([arriere, milieu - large, milieu + large,
		avant, milieu + large, milieu - large])
	_tracer(eraflures)


func _couronne(force: float, rayon: float, milieu: Vector3) -> void:
	for i in 6:
		var angle := TAU * i / 6.0 + randf() * 0.6
		var vers := Vector3(cos(angle), 0.0, sin(angle))
		_souffler(milieu + vers * rayon, 0.25 * force * randf_range(0.85, 1.15), vers * 0.9)
	_lancer_des_cailloux(milieu, 2)


# Il s'est arrêté (ou il a heurté un mur) : les deux grosses bouffées de la fin.
func arreter() -> void:
	if fini:
		return
	if is_instance_valid(suivi):
		var sens := _sens()
		var cote := sens.cross(Vector3.UP)
		if couche:
			# (large : elle ne cache pas le héros qui se relève)
			_couronne(1.05, 0.78, suivi.global_position - sens * RECU)
		else:
			_souffler(suivi.global_position + sens * 0.42 + cote * 0.36, 0.42, sens * 0.35, 0.1)
			_souffler(suivi.global_position + sens * 0.34 - cote * 0.40, 0.37, sens * 0.35, 0.1)
	fini = true


func _sens() -> Vector3:
	var sens := suivi.global_position - depart
	sens.y = 0.0
	return sens.normalized() if sens.length() > 0.01 else Vector3.BACK


func _process(delta: float) -> void:
	temps += delta
	if not fini and is_instance_valid(suivi):
		_suivre()
	elif not is_instance_valid(suivi):
		fini = true
	_dessiner()
	if fini and bouffees.is_empty() and (sillons == null or matiere_sillons.albedo_color.a <= 0.01):
		queue_free()


# Il a avancé : une bouffée tous les ECART mètres, d'un côté puis de l'autre, de plus en plus
# grosse.
func _suivre() -> void:
	var ici := suivi.global_position
	parcouru = Vector2(ici.x - depart.x, ici.z - depart.z).length()
	var sens := _sens()
	var cote := sens.cross(Vector3.UP)
	if couche:
		_suivre_couche(sens, cote)
		return
	while parcouru > 0.35 + ECART * semees and semees < BOUFFEES_MAX - 20:
		var part := clampf((0.35 + ECART * semees) / distance, 0.0, 1.0)
		var a_cote := (1.0 if semees % 2 == 0 else -1.0) * randf_range(0.10, 0.36)
		var haut := part * (0.18 if semees % 3 == 0 else 0.0)
		var place := depart + sens * (0.35 + ECART * semees) + cote * a_cote + Vector3.UP * haut
		_souffler(place, (0.20 + 0.18 * part) * randf_range(0.85, 1.2),
			sens * 0.5 + cote * signf(a_cote) * 0.25)
		if semees % 4 == 1:
			_lancer_des_cailloux(place, 1)
		semees += 1
	if ici.distance_to(chemin[-1]) > 0.12:
		chemin.append(ici)
		_tracer_les_sillons(cote)


# Couché : les bouffées naissent juste derrière lui, sous la tête, la hanche ou les pieds, chacun
# son tour. Plus il est haut, plus elles sont petites.
func _suivre_couche(sens: Vector3, cote: Vector3) -> void:
	for choc in chocs:
		if choc > dernier_choc and temps >= choc:
			dernier_choc = choc
			# Le premier est le plus fort ; ensuite, il rebondit de moins en moins.
			_choc(lerpf(1.25, 0.8, clampf(choc / chocs[-1], 0.0, 1.0)))
	var frotte := 1.0 - _en_l_air()
	while parcouru - 0.45 > ECART_COUCHE * semees and semees < BOUFFEES_MAX - 14:
		var part := clampf(ECART_COUCHE * semees / distance, 0.0, 1.0)
		var place := depart + sens * (0.25 + ECART_COUCHE * semees) \
			+ cote * (FROTTE[semees * 2 % FROTTE.size()] + randf_range(-0.22, 0.22))
		_souffler(place, (0.19 + 0.10 * part) * lerpf(0.7, 1.35, frotte) * randf_range(0.85, 1.2),
			sens * 0.9)
		if semees % 5 == 1:
			_lancer_des_cailloux(place, 1)
		semees += 1


func _dessiner() -> void:
	var visibles: Array[Dictionary] = []
	for bouffee in bouffees:
		var age: float = temps - float(bouffee["ne"])
		var vie: float = VIE + float(bouffee["attente"])
		if age >= vie:
			continue
		# Elle gonfle d'un coup (un peu trop), puis s'efface en rétrécissant.
		var taille: float = bouffee["taille"]
		if age < GONFLE:
			taille *= lerpf(0.25, 1.15, 1.0 - pow(1.0 - age / GONFLE, 2.0))
		else:
			taille *= lerpf(1.15, 1.0, clampf((age - GONFLE) / 0.12, 0.0, 1.0))
		taille *= 1.0 - smoothstep(vie - EFFACE, vie, age)
		var place: Vector3 = bouffee["place"] + bouffee["derive"] * 0.45 * (1.0 - exp(-age / 0.45)) \
			+ Vector3.UP * 0.22 * age
		var base := Basis(Vector3.UP, float(bouffee["tour"]) + age * 0.6).scaled(
			Vector3.ONE * maxf(taille, 0.001))
		nuage.set_instance_transform(visibles.size(), Transform3D(base, place))
		visibles.append(bouffee)
	bouffees = visibles
	nuage.visible_instance_count = visibles.size()
	var volent: Array[Dictionary] = []
	for caillou in cailloux:
		var age: float = temps - float(caillou["ne"])
		var place: Vector3 = caillou["place"] + caillou["vitesse"] * age \
			+ Vector3.DOWN * 5.5 * age * age
		if place.y < depart.y:
			continue
		var base := Basis(Vector3(0.6, 0.0, 0.8), age * 14.0).scaled(
			Vector3.ONE * float(caillou["taille"]))
		gravier.set_instance_transform(volent.size(), Transform3D(base, place))
		volent.append(caillou)
	cailloux = volent
	gravier.visible_instance_count = volent.size()
	if sillons != null:
		var reste := 1.0 - clampf((temps - TENUE_SILLON) / FONTE_SILLON, 0.0, 1.0)
		matiere_sillons.albedo_color.a = COULEUR_SILLON.a * reste


# Deux rubans plats le long du chemin, fins au départ et à l'arrivée.
func _tracer_les_sillons(cote: Vector3) -> void:
	var points := PackedVector3Array()
	var dernier := chemin.size() - 1
	for pied: float in [PIEDS, -PIEDS]:
		for i in dernier:
			var a := _bords(i, dernier, pied, cote)
			var b := _bords(i + 1, dernier, pied, cote)
			points.append_array([a[0], a[1], b[0], b[0], a[1], b[1]])
	_tracer(points)


func _tracer(points: PackedVector3Array) -> void:
	var tableaux := []
	tableaux.resize(Mesh.ARRAY_MAX)
	tableaux[Mesh.ARRAY_VERTEX] = points
	var forme := sillons.mesh as ArrayMesh
	forme.clear_surfaces()
	forme.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tableaux)


func _bords(i: int, dernier: int, pied: float, cote: Vector3) -> PackedVector3Array:
	var part := i / float(maxi(dernier, 1))
	var large := LARGE_SILLON * clampf(minf(part / 0.12, (1.0 - part) / 0.05 + 0.4), 0.2, 1.0) * 0.5
	var milieu := chemin[i] + cote * (pied + 0.03 * sin(i * 0.9 + pied * 7.0)) + Vector3.UP * SOL
	return PackedVector3Array([milieu - cote * large, milieu + cote * large])
