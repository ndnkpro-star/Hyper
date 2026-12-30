# gueule_flaque.gd
# LA FLAQUE QUI MORD (atelier 3D, idée « la goutte », choisie par la personne le 30/12/2026) : la
# flaque elle-même se ramasse en grosse goutte, saute hors de l'eau, ouvre une gueule énorme, avale
# la tête de l'ennemi, et retombe en flaque de l'autre côté.
# - Elle part de la vraie flaque, suit sa proie si elle bouge, et retombe là où la vraie flaque a
#   glissé pendant ce temps : on ne voit jamais deux flaques (MorsureFlaque cache l'autre).
# - Les temps : grande ouverte à 0,12 s, elle mord à 0,18 s (les dégâts), elle serre jusqu'à 0,29 s,
#   à plat à 0,46 s.
# - Vue du téléphone, on doit voir sa gueule : elle attaque toujours un peu de notre côté, et roule
#   sur le flanc comme un requin quand elle mord de profil.
# - Elle n'est que lumière, comme la flaque (FlaqueHeros) : mêmes couleurs dans tous les mondes.
# Un dessin seulement (7 en tout) : aucun dégât. Posée par MorsureFlaque ; elle disparaît seule.
class_name GueuleFlaque
extends Node3D

const FICHIER: String = "res://modeles/effets/sorts/flaque_mord.glb"
const OUVERTE: float = 0.12
const MORD: float = 0.18
const SERRE: float = 0.29
const RETOMBE: float = 0.39
const DUREE: float = 0.46
## Le mouvement : [instant (s), place le long du saut (m, 0 = la proie), hauteur du milieu (m), nez
## vers le bas (degrés), ouverture (degrés, chaque moitié), rayon (m), épaisseur (m), queue (m)].
const CLES: Array[Array] = [
	[0.0, -1.15, 0.12, 0.0, 0.0, 0.78, 0.14, 0.0],
	[0.045, -1.25, 0.46, -24.0, 5.0, 0.60, 0.52, 0.15],
	[0.12, -0.80, 1.52, 2.0, 52.0, 0.84, 0.72, 0.85],
	[0.18, 0.0, 1.30, 14.0, 3.0, 0.98, 0.80, 0.60],
	[0.22, 0.03, 1.12, 14.0, 9.0, 1.08, 0.62, 0.30],
	[0.29, 0.03, 1.20, 14.0, 2.0, 0.95, 0.82, 0.35],
	[0.40, 0.70, 0.62, 26.0, 0.0, 0.76, 0.56, 0.70],
	[0.46, 1.0, 0.12, 0.0, 0.0, 0.80, 0.14, 0.0],
]
## Elle se tourne au moins d'autant vers la caméra (qui regarde du bas de l'écran), et roule
## d'autant (degrés) quand elle mord de profil.
const VERS_NOUS: float = 0.42
const ROULIS: float = 40.0
const PERLES: int = 48
const PESANTEUR: float = 13.0
const EAU := Color(0.3, 0.64, 1.0)
const ECUME := Color(0.9, 0.97, 1.0)
## Au-dessus du sol (m) : l'eau de la source et ses ondes sont en dessous.
const SOL: float = 0.10

static var _formes: Dictionary = {}
static var _matiere: StandardMaterial3D = null

var proie: Node3D = null
var flaque: Node3D = null
var taille: float = 1.0
var temps: float = 0.0
# D'où elle saute, où est sa proie, et dans quel sens (au sol).
var depart: Vector3 = Vector3.ZERO
var cible: Vector3 = Vector3.ZERO
var sens: Vector3 = Vector3.BACK
var morceaux: Dictionary = {}
var perles: MultiMesh = null
# Chaque goutte qui vole : place, vitesse, naissance (s), taille, écume ou eau.
var volent: Array[Dictionary] = []
var gerbes: int = 0
var eclatee: bool = false
# La vraie flaque a repris sa place (MorsureFlaque le dit).
var posee: bool = false
var milieu_avant: Vector3 = Vector3.ZERO


# « la_flaque » : la vraie (elle continue de glisser) ; « la_proie » : l'ennemi mordu ; « vers » :
# le sens où elle glisse ; « echelle » : selon la taille de l'ennemi.
static func creer(parent: Node, la_flaque: Node3D, la_proie: Node3D, vers: Vector3,
		echelle: float) -> GueuleFlaque:
	if not _charger():
		return null
	var gueule := GueuleFlaque.new()
	gueule.name = "GueuleFlaque"
	gueule.flaque = la_flaque
	gueule.proie = la_proie
	gueule.taille = echelle
	gueule.top_level = true
	gueule.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	gueule.depart = la_flaque.global_position
	gueule.cible = Vector3(la_proie.global_position.x, gueule.depart.y, la_proie.global_position.z)
	# Elle saute vers sa proie ; si elle est déjà dessous, dans le sens où elle glisse.
	var ecart := gueule.cible - gueule.depart
	var glisse := Vector3(vers.x, 0.0, vers.z).normalized() * 0.5
	var voulu := (ecart + glisse).normalized() if (ecart + glisse).length() > 0.1 else Vector3.RIGHT
	if voulu.z < VERS_NOUS:
		var de_cote := sqrt(1.0 - VERS_NOUS * VERS_NOUS)
		voulu = Vector3(-de_cote if voulu.x < 0.0 else de_cote, 0.0, VERS_NOUS)
	gueule.sens = voulu
	parent.add_child(gueule)
	gueule.global_transform = Transform3D.IDENTITY
	gueule._construire()
	gueule._montrer()
	return gueule


static func _charger() -> bool:
	if not _formes.is_empty():
		return true
	if not ResourceLoader.exists(FICHIER):
		return false
	var modele := (load(FICHIER) as PackedScene).instantiate()
	for trouve in modele.find_children("*", "MeshInstance3D", true, false):
		_formes[String(trouve.name)] = (trouve as MeshInstance3D).mesh
	modele.free()
	_matiere = StandardMaterial3D.new()
	_matiere.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_matiere.vertex_color_use_as_albedo = true
	_matiere.vertex_color_is_srgb = true
	_matiere.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _formes.has("Levre_haut") and _formes.has("Perle")


func _construire() -> void:
	for nom: String in ["Levre_haut", "Levre_bas", "Dents_haut", "Dents_bas", "Queue", "Reste"]:
		var dessin := MeshInstance3D.new()
		dessin.mesh = _formes[nom]
		dessin.material_override = _matiere
		dessin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(dessin)
		morceaux[nom] = dessin
	perles = MultiMesh.new()
	perles.transform_format = MultiMesh.TRANSFORM_3D
	perles.use_colors = true
	perles.mesh = _formes["Perle"]
	perles.instance_count = PERLES
	perles.visible_instance_count = 0
	var dessin_perles := MultiMeshInstance3D.new()
	dessin_perles.multimesh = perles
	dessin_perles.material_override = _matiere
	dessin_perles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dessin_perles.custom_aabb = AABB(Vector3.ONE * -500.0, Vector3.ONE * 1000.0)
	add_child(dessin_perles)


# Le joueur redevient lui-même en pleine morsure : la goutte éclate là où elle est.
func eclater() -> void:
	if eclatee or temps >= DUREE:
		return
	eclatee = true
	gerbes = 3
	_gerbe(cible + Vector3.UP * 1.1 * taille, 22, 0.6, 2.4, 1.0)


func _process(delta: float) -> void:
	temps += delta
	if temps >= DUREE + 0.1:
		posee = true
	if (posee or eclatee) and volent.is_empty():
		queue_free()
		return
	if is_instance_valid(proie):
		cible = Vector3(proie.global_position.x, depart.y, proie.global_position.z)
	_montrer()


# Les réglages de CLES à cet instant, en douceur d'une ligne à l'autre.
func _reglages() -> Array[float]:
	var valeurs: Array[float] = []
	var i := 0
	while i < CLES.size() - 2 and temps > float(CLES[i + 1][0]):
		i += 1
	var part := smoothstep(float(CLES[i][0]), float(CLES[i + 1][0]), temps)
	for k in range(1, 8):
		valeurs.append(lerpf(float(CLES[i][k]), float(CLES[i + 1][k]), part))
	return valeurs


func _montrer() -> void:
	var r := _reglages()
	# Sa place : le long du saut, autour de la proie ; au tout début elle est sur la vraie flaque, et
	# à la fin elle retombe là où la vraie flaque est arrivée.
	var place := cible + sens * r[0] * taille
	place = place.lerp(depart, 1.0 - smoothstep(0.0, OUVERTE, temps))
	if is_instance_valid(flaque):
		place = place.lerp(flaque.get_global_transform_interpolated().origin,
			smoothstep(SERRE, DUREE - 0.02, temps))
	# (à plat sur l'eau, elle a la taille de la vraie flaque ; en l'air, celle qu'il faut à sa proie)
	var grandeur := lerpf(1.0, taille, smoothstep(0.02, OUVERTE, temps)
		* (1.0 - smoothstep(SERRE, DUREE, temps)))
	var rayon := r[4] * grandeur
	var epais := r[5] * grandeur
	var haut := maxf(r[1] * grandeur, epais * 0.9 + SOL * 0.5)
	place.y = depart.y + haut
	# Elle mord dans « sens » ; en retombant, elle se tourne vers l'endroit où elle va.
	var cap := atan2(sens.x, sens.z)
	if is_instance_valid(flaque):
		var va := flaque.global_position - cible
		if Vector2(va.x, va.z).length() > 0.3:
			cap = lerp_angle(cap, atan2(va.x, va.z), smoothstep(SERRE - 0.02, RETOMBE, temps))
	var roule := smoothstep(0.03, 0.11, temps) * (1.0 - smoothstep(SERRE - 0.02, RETOMBE, temps))
	var nez := Basis(Vector3.UP, cap) * Basis(Vector3.RIGHT, deg_to_rad(r[2])) \
		* Basis(Vector3.BACK, deg_to_rad(-ROULIS * sens.x * roule))
	var dans_l_air := not posee and not eclatee
	# Les deux moitiés tournent autour d'une charnière, à l'arrière de la gueule.
	var charniere := place - nez.z * rayon * 0.62
	var crocs := 0.42 * grandeur * clampf((temps - 0.04) / 0.05, 0.0, 1.0) \
		* clampf((RETOMBE - temps) / 0.07, 0.0, 1.0)
	for haute: bool in [true, false]:
		var tourne := nez * Basis(Vector3.RIGHT, deg_to_rad(-r[3] if haute else r[3]))
		var lieu := charniere + tourne.z * rayon * 0.62
		var suffixe := "haut" if haute else "bas"
		_poser("Levre_" + suffixe, dans_l_air, tourne, Vector3(rayon, epais, rayon), lieu)
		_poser("Dents_" + suffixe, dans_l_air and crocs > 0.02, tourne,
			Vector3(rayon, crocs, rayon), lieu)
	# La queue : elle traîne du côté d'où elle vient.
	var milieu := place - nez.z * rayon * 0.42
	var fuite := milieu - milieu_avant
	var arriere := -nez.z
	if temps > 0.05 and fuite.length() > 0.02:
		arriere = (arriere * 0.6 - fuite.normalized()).normalized()
	milieu_avant = milieu
	var droit := Vector3.UP if absf(arriere.y) < 0.95 else sens
	_poser("Queue", dans_l_air and r[6] > 0.03, Basis.looking_at(arriere, droit),
		Vector3(epais * 0.86, epais * 0.86, rayon * 0.55 + r[6] * grandeur), milieu)
	# Ce qui reste d'eau là où elle a sauté ; puis l'eau qui s'étale là où elle retombe.
	var arrive := temps > RETOMBE - 0.04
	var reste := 0.8 * smoothstep(RETOMBE - 0.04, DUREE, temps) if arrive \
		else 0.62 * taille * (1.0 - smoothstep(0.05, 0.24, temps))
	var lieu_reste := place if arrive else depart
	_poser("Reste", temps > 0.03 and dans_l_air and reste > 0.03, Basis.IDENTITY,
		Vector3(reste, 1.0, reste), Vector3(lieu_reste.x, depart.y + SOL, lieu_reste.z))
	_gouttes(place)


func _poser(nom: String, visible_ou_non: bool, base: Basis, echelle: Vector3,
		lieu: Vector3) -> void:
	var dessin: MeshInstance3D = morceaux[nom]
	dessin.visible = visible_ou_non
	if visible_ou_non:
		dessin.transform = Transform3D(base * Basis.from_scale(echelle), lieu)


# Les éclaboussures : une couronne quand elle quitte l'eau, une gerbe quand elle mord, une couronne
# quand elle retombe.
func _gouttes(place: Vector3) -> void:
	if gerbes == 0 and temps >= 0.04:
		gerbes = 1
		_gerbe(Vector3(depart.x, depart.y + SOL, depart.z), 14, 0.45, 3.4, 0.75)
	if gerbes == 1 and temps >= MORD:
		gerbes = 2
		_gerbe(cible + sens * 0.3 * taille + Vector3.UP * 1.25 * taille, 18, 0.55, 2.6, 1.0)
	if gerbes == 2 and temps >= RETOMBE + 0.02:
		gerbes = 3
		_gerbe(Vector3(place.x, depart.y + SOL, place.z), 16, 0.5, 3.6, 0.8)
	var restent: Array[Dictionary] = []
	for goutte in volent:
		var age: float = temps - float(goutte["ne"])
		var vitesse: Vector3 = goutte["vitesse"] + Vector3.DOWN * PESANTEUR * age
		var ou: Vector3 = goutte["place"] + goutte["vitesse"] * age \
			+ Vector3.DOWN * 0.5 * PESANTEUR * age * age
		var grosseur: float = float(goutte["taille"]) * (1.0 - smoothstep(0.22, 0.42, age))
		if ou.y < depart.y + SOL * 0.5 or grosseur < 0.02 or restent.size() >= PERLES:
			continue
		# (la pointe en arrière : une goutte qui file)
		var pointe := -vitesse.normalized()
		var cote := pointe.cross(Vector3.FORWARD if absf(pointe.z) < 0.9 else Vector3.RIGHT).normalized()
		var base := Basis(cote, pointe, cote.cross(pointe)) * Basis.from_scale(
			Vector3(1.0, 1.0 + vitesse.length() * 0.09, 1.0) * grosseur)
		perles.set_instance_transform(restent.size(), Transform3D(base, ou))
		perles.set_instance_color(restent.size(), ECUME if goutte["ecume"] else EAU)
		restent.append(goutte)
	volent = restent
	perles.visible_instance_count = restent.size()


func _gerbe(ou: Vector3, combien: int, rayon: float, monte: float, ecarte: float) -> void:
	for i in combien:
		var angle := TAU * (i + randf() * 0.7) / combien
		var vers := Vector3(cos(angle), 0.0, sin(angle))
		volent.append({"place": ou + vers * rayon * taille, "ne": temps, "ecume": i % 3 == 0,
			"taille": randf_range(0.20, 0.38) * taille,
			"vitesse": vers * randf_range(1.6, 3.2) * ecarte + Vector3.UP * monte * randf_range(0.6, 1.15)})
