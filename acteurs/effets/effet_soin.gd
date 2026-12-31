# effet_soin.gd
# LE SOIN du héros (atelier 3D, étape 637, idée « la source ») : on voit qu'il reprend de la vie.
# - GROS soin (une fontaine, une potion : PART_GROS de sa vie ou plus) : une source s'ouvre à ses
#   pieds, trois anneaux de lumière montent de ses pieds à sa tête, des croix s'envolent autour.
# - PETIT soin (vol de vie, zone de soin : parfois deux fois par seconde) : un reflet au sol et
#   trois petites croix, jamais plus souvent que ECART_PETITS.
# Rien ne passe jamais devant son visage : les croix montent de chaque côté et derrière lui.
# Trois dessins en tout, quel que soit le nombre de croix ; un seul effet par héros, qu'on relance.
# Un dessin seulement. Posé par Joueur.soigner() ; il disparaît tout seul.
class_name EffetSoin
extends Node3D

const NOM: String = "EffetSoin"
## Un gros soin rend au moins cette part de la vie maximum.
const PART_GROS: float = 0.12
## Le temps (s) entre deux petits soins montrés.
const ECART_PETITS: float = 0.45
## Au-dessus du sol (m) : les dalles des Ruines dépassent de 5 cm.
const SOL: float = 0.075
const VERT := Color(0.24, 0.92, 0.38)
const VERT_CLAIR := Color(0.86, 1.0, 0.84)
const VERT_FONCE := Color(0.03, 0.36, 0.17)
const CROIX_MAX: int = 32
const ANNEAUX_MAX: int = 6
const SOLS_MAX: int = 4
## Les croix d'un gros soin, tout autour de lui : angle (0 = à sa droite de l'écran, 90 = derrière),
## distance (m), hauteur où elle naît (m), taille (m).
const CROIX_GROS: Array[Vector4] = [
	Vector4(-14, 1.20, 0.20, 0.17), Vector4(192, 1.22, 0.35, 0.21), Vector4(10, 1.02, 0.80, 0.23),
	Vector4(172, 1.12, 0.95, 0.18), Vector4(32, 1.10, 1.45, 0.17), Vector4(150, 1.08, 1.50, 0.24),
	Vector4(75, 0.90, 1.85, 0.21), Vector4(112, 0.88, 1.40, 0.15), Vector4(-30, 1.32, 0.05, 0.14),
	Vector4(208, 1.34, 0.10, 0.15),
]
const CROIX_PETIT: Array[Vector4] = [
	Vector4(205, 0.72, 0.75, 0.15), Vector4(18, 0.76, 1.15, 0.18), Vector4(-32, 0.74, 0.30, 0.12),
]

static var _formes: Array[ArrayMesh] = []
static var _matiere: StandardMaterial3D = null

var suivi: Node3D = null
var temps: float = 0.0
var dernier_petit: float = -9.0
var dernier_gros: float = -9.0
var numero: int = 0
# Ce qui vit en ce moment : naissance et durée (s), et ses mesures.
var croix: Array[Dictionary] = []
var anneaux: Array[Dictionary] = []
var sols: Array[Dictionary] = []
var dessins: Array[MultiMesh] = []


## « rendus » : les points de vie vraiment gagnés ; « maximum » : sa vie maximum.
static func montrer(qui: Node3D, rendus: float, maximum: float) -> void:
	if qui == null or not qui.is_inside_tree() or rendus < 0.5:
		return
	var effet := qui.get_node_or_null(NOM) as EffetSoin
	if effet == null:
		effet = EffetSoin.new()
		effet.name = NOM
		effet.suivi = qui
		effet.top_level = true
		effet.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		qui.add_child(effet)
	effet._lancer(rendus >= maximum * PART_GROS)


func _lancer(gros: bool) -> void:
	if gros and temps - dernier_gros > ECART_PETITS:
		dernier_gros = temps
		sols.append({"ne": temps, "vie": 1.15, "taille": 1.48, "force": 1.0})
		for i in 3:
			anneaux.append({"ne": temps + 0.17 * i, "vie": 0.68})
		_semer(CROIX_GROS, 0.10, 0.045, 1.15, 0.78)
	elif not gros and temps - dernier_petit > ECART_PETITS and temps - dernier_gros > 0.6:
		dernier_petit = temps
		sols.append({"ne": temps, "vie": 0.62, "taille": 0.86, "force": 0.55})
		_semer(CROIX_PETIT, 0.0, 0.07, 0.75, 0.62)


func _semer(liste: Array[Vector4], attente: float, ecart: float, monte: float, vie: float) -> void:
	numero += 1
	for i in liste.size():
		if croix.size() >= CROIX_MAX:
			return
		var c := liste[i]
		# (Une fois sur deux, le dessin est retourné : deux soins de suite ne se ressemblent pas.)
		var angle := deg_to_rad(c.x if numero % 2 == 1 else 180.0 - c.x)
		croix.append({"ne": temps + attente + ecart * i, "vie": vie, "monte": monte, "taille": c.w,
			"place": Vector3(cos(angle) * c.y, c.z, -sin(angle) * c.y), "tour": 0.22 * sin(i * 2.6)})


func _ready() -> void:
	if _formes.is_empty():
		_formes = [_forme_sol(), _forme_anneau(), _forme_croix()]
		_matiere = StandardMaterial3D.new()
		_matiere.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_matiere.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_matiere.cull_mode = BaseMaterial3D.CULL_DISABLED
		_matiere.vertex_color_use_as_albedo = true
		_matiere.vertex_color_is_srgb = true
	for i in 3:
		var lot := MultiMesh.new()
		lot.transform_format = MultiMesh.TRANSFORM_3D
		lot.use_colors = true
		lot.mesh = _formes[i]
		lot.instance_count = [SOLS_MAX, ANNEAUX_MAX, CROIX_MAX][i]
		lot.visible_instance_count = 0
		var dessin := MultiMeshInstance3D.new()
		dessin.multimesh = lot
		dessin.material_override = _matiere
		dessin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		dessin.custom_aabb = AABB(Vector3(-2.5, -0.5, -2.5), Vector3(5.0, 5.0, 5.0))
		# Le sol, puis les anneaux, puis les croix par-dessus.
		dessin.sorting_offset = float(i)
		add_child(dessin)
		dessins.append(lot)
	_suivre()


func _process(delta: float) -> void:
	temps += delta
	if not is_instance_valid(suivi):
		queue_free()
		return
	_suivre()
	_dessiner()
	if sols.is_empty() and anneaux.is_empty() and croix.is_empty():
		queue_free()


func _suivre() -> void:
	global_transform = Transform3D(Basis.IDENTITY, suivi.global_position)


func _dessiner() -> void:
	sols = _vivants(sols)
	for i in mini(sols.size(), SOLS_MAX):
		var x := _age(sols[i])
		var taille: float = sols[i]["taille"] * (1.0 - 0.72 * pow(1.0 - minf(x / 0.18, 1.0), 3.0))
		var force: float = sols[i]["force"] * minf(x / 0.06, 1.0) * (1.0 - smoothstep(0.55, 1.0, x))
		_poser(0, i, Basis.from_scale(Vector3(taille, 1.0, taille)),
			Vector3.UP * (SOL + 0.004 * i), force)
	dessins[0].visible_instance_count = mini(sols.size(), SOLS_MAX)
	anneaux = _vivants(anneaux)
	for i in mini(anneaux.size(), ANNEAUX_MAX):
		var x := _age(anneaux[i])
		var haut := 0.08 + 2.55 * (1.0 - pow(1.0 - x, 1.7))
		var rayon := lerpf(1.14, 0.94, x)
		var force := smoothstep(0.0, 0.12, x) * (1.0 - smoothstep(0.62, 1.0, x))
		_poser(1, i, Basis.from_scale(Vector3(rayon, 0.42 * (1.0 - 0.45 * x), rayon)),
			Vector3.UP * haut, force if x > 0.0 else 0.0)
	dessins[1].visible_instance_count = mini(anneaux.size(), ANNEAUX_MAX)
	croix = _vivants(croix)
	# Toujours face à la caméra.
	var camera := get_viewport().get_camera_3d()
	var face := camera.global_basis.orthonormalized() if camera != null else Basis.IDENTITY
	for i in mini(croix.size(), CROIX_MAX):
		var c := croix[i]
		var x := _age(c)
		# Elle jaillit un peu trop grande, monte en ralentissant, puis s'efface en rétrécissant.
		var gonfle := 1.22 * (1.0 - pow(1.0 - minf(x / 0.2, 1.0), 3.0)) - 0.22 * smoothstep(0.2, 0.4, x)
		var taille: float = c["taille"] * gonfle * (1.0 - 0.75 * smoothstep(0.65, 1.0, x))
		var place: Vector3 = c["place"] + Vector3.UP * float(c["monte"]) * (1.0 - pow(1.0 - x, 2.0))
		var tournee := face.rotated(face.z, float(c["tour"]))
		_poser(2, i, tournee * Basis.from_scale(Vector3.ONE * maxf(taille, 0.001)), place,
			(1.0 - smoothstep(0.75, 1.0, x)) if x > 0.0 else 0.0)
	dessins[2].visible_instance_count = mini(croix.size(), CROIX_MAX)


func _poser(lequel: int, i: int, base: Basis, place: Vector3, force: float) -> void:
	dessins[lequel].set_instance_transform(i, Transform3D(base, place))
	dessins[lequel].set_instance_color(i, Color(1.0, 1.0, 1.0, force))


# De 0 (il naît) à 1 (il est fini) ; négatif : pas encore né.
func _age(quoi: Dictionary) -> float:
	return (temps - float(quoi["ne"])) / float(quoi["vie"])


func _vivants(liste: Array[Dictionary]) -> Array[Dictionary]:
	return liste.filter(func(quoi: Dictionary) -> bool: return _age(quoi) < 1.0)


# --- Les trois formes, de rayon 1 -------------------------------------------------------------

static func _en_forme(points: PackedVector3Array, couleurs: PackedColorArray) -> ArrayMesh:
	var tableaux := []
	tableaux.resize(Mesh.ARRAY_MAX)
	tableaux[Mesh.ARRAY_VERTEX] = points
	tableaux[Mesh.ARRAY_COLOR] = couleurs
	var forme := ArrayMesh.new()
	forme.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tableaux)
	return forme


# Des bandes l'une contre l'autre : chaque bande va d'un cercle (rayon, hauteur) au suivant.
static func _bandes(cercles: Array[Vector2], couleurs: Array[Color], cotes: int) -> ArrayMesh:
	var points := PackedVector3Array()
	var teintes := PackedColorArray()
	for b in cercles.size() - 1:
		for k in cotes:
			var coins := PackedVector3Array()
			for cercle: Vector2 in [cercles[b], cercles[b + 1]]:
				for angle: float in [TAU * k / cotes, TAU * (k + 1) / cotes]:
					coins.append(Vector3(cos(angle) * cercle.x, cercle.y, sin(angle) * cercle.x))
			points.append_array([coins[0], coins[1], coins[2], coins[2], coins[1], coins[3]])
			var a := couleurs[b * 2]
			var z := couleurs[b * 2 + 1]
			teintes.append_array([a, a, z, z, a, z])
	return _en_forme(points, teintes)


# La source : de plus en plus verte vers le bord, un liseré clair, et un fin bord foncé.
static func _forme_sol() -> ArrayMesh:
	return _bandes([Vector2(0.12, 0.0), Vector2(0.88, 0.0), Vector2(0.95, 0.0), Vector2(1.0, 0.0)],
		[Color(VERT, 0.02), Color(VERT, 0.62), Color(VERT_CLAIR, 0.95), Color(VERT_CLAIR, 0.95),
		Color(VERT_FONCE, 0.55), Color(VERT_FONCE, 0.55)], 40)


# Un voile vert qui s'éclaire vers le haut, et sa crête presque blanche.
static func _forme_anneau() -> ArrayMesh:
	return _bandes([Vector2(1.0, 0.0), Vector2(1.01, 0.78), Vector2(1.02, 1.0)],
		[Color(VERT, 0.0), Color(VERT, 0.72), Color(VERT_CLAIR, 0.95), Color(VERT_CLAIR, 0.95)], 40)


# Une croix verte : son bord foncé derrière (sinon elle se perd sur un sol clair), son cœur clair.
static func _forme_croix() -> ArrayMesh:
	var points := PackedVector3Array()
	var teintes := PackedColorArray()
	for couche: Array in [[1.34, 0.36 * 1.34 + 0.09, 0.0, VERT_FONCE], [1.0, 0.36, 0.05, VERT_CLAIR]]:
		var r: float = couche[0]
		var e: float = couche[1]
		for barre: Vector2 in [Vector2(r, e), Vector2(e, r)]:
			var z: float = couche[2]
			var bas_gauche := Vector3(-barre.x, -barre.y, z)
			var haut_droite := Vector3(barre.x, barre.y, z)
			points.append_array([bas_gauche, Vector3(barre.x, -barre.y, z), haut_droite,
				bas_gauche, haut_droite, Vector3(-barre.x, barre.y, z)])
			for i in 6:
				teintes.append(couche[3])
	return _en_forme(points, teintes)
