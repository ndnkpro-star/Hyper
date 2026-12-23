# pattes_veuve.gd
# Les 12 PATTES de la Veuve de minuit (étape 506) : des aiguilles d'horloge, une par heure. Aucune
# animation : c'est le jeu qui les fait marcher.
# - Chaque pied reste planté dans le sol pendant que le corps avance. Quand il est trop loin de sa
#   place, la patte fait un pas (jamais deux voisines en même temps). C'est ce qui donne la marche
#   d'une vraie araignée, dans tous les sens, même quand elle tourne ou qu'elle se fait pousser.
# - Un pied qui passe sur un pilier se pose dessus : elle enjambe les obstacles.
# - Chaque patte = deux morceaux (cuisse, patte) et un genou. Connaissant la hanche et le pied, un
#   triangle donne la place du genou (c'est la « cinématique inverse »).
# Les numéros : 0 = juste après midi (la tête), puis dans le sens d'une montre vue du dessus.
# Un seul dessin par morceau pour les 12 pattes (MultiMesh). Ce nœud est posé à l'origine du monde.
class_name PattesVeuve
extends Node3D

enum Posture { AU_SOL, EN_L_AIR, AU_MUR, LEVEES, RECROQUEVILLEES }
enum Mode { MARCHE, MENACE, FRAPPE, PLANTEE }

## Longueur (m) des deux morceaux, de la hanche au genou, puis du genou à la pointe.
const CUISSE: float = 2.3
const PATTE: float = 4.1
## Les hanches : distance au milieu du corps (m) et hauteur (m). Les pieds : distance au milieu.
const RAYON_HANCHES: float = 1.95
const HAUTEUR_HANCHES: float = 2.0
const RAYON_PIEDS: float = 5.15
## L'angle de chaque patte avec la tête (degrés), côté droit ; le gauche est le reflet. (Un peu
## serrées, pour laisser la place à la tête devant et au remontoir derrière.)
const ANGLES: Array[float] = [27.0, 53.0, 79.0, 105.0, 131.0, 157.0]
## Un pied fait un pas quand il est à cette distance (m) de sa place ; durée (s) et hauteur (m).
const DISTANCE_DU_PAS: float = 1.15
const DISTANCE_URGENTE: float = 2.6
const DUREE_DU_PAS: float = 0.2
const HAUTEUR_DU_PAS: float = 0.95
const DUREE_FRAPPE: float = 0.07
## Une patte levée redescend si plus personne ne la demande depuis ce temps (s).
const DUREE_MENACE: float = 0.15
## Le plus haut obstacle (m) sur lequel elle pose les pieds (les piliers, pas les grands murs).
const OBSTACLE_MAX: float = 3.2

var materiau: Material = null
var formes: Dictionary = {}
var posture: Posture = Posture.AU_SOL
## 0 = invisibles (repliées dans la montre), 1 = à leur taille.
var deploiement: float = 1.0
## Tout là-haut, au plafond : on ne les dessine pas.
var cachees: bool = false
## Le sol sous le corps (0, ou le dessus d'un pilier) : il se soulève pour passer.
var obstacle_dessous: float = 0.0

var instances: Array[MultiMeshInstance3D] = []
var pieds := PackedVector3Array()
var departs := PackedVector3Array()
var buts := PackedVector3Array()
var hauteurs_sol := PackedFloat32Array()
var avancees := PackedFloat32Array()
var modes: Array[Mode] = []
# Le temps (s) qu'il reste à chaque patte levée ; vers où plie son genou (0 : haut, 1 : dehors).
var rappels := PackedFloat32Array()
var plis := PackedFloat32Array()
# Où est le corps (à plat), pour regarder le sol sous chaque pied.
var place_a_plat := Transform3D.IDENTITY
var tour_de_garde: int = 0
var pret: bool = false


func _ready() -> void:
	top_level = true
	global_transform = Transform3D.IDENTITY
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for i in CorpsVeuve.NOMBRE_DE_PATTES:
		pieds.append(Vector3.ZERO)
		departs.append(Vector3.ZERO)
		buts.append(Vector3.ZERO)
		hauteurs_sol.append(0.0)
		avancees.append(-1.0)
		rappels.append(0.0)
		plis.append(0.0)
		modes.append(Mode.MARCHE)
	for nom: StringName in [&"cuisse", &"patte"]:
		var lot := MultiMesh.new()
		lot.transform_format = MultiMesh.TRANSFORM_3D
		lot.mesh = formes[nom] as Mesh
		lot.instance_count = CorpsVeuve.NOMBRE_DE_PATTES
		var instance := MultiMeshInstance3D.new()
		instance.name = String(nom)
		instance.multimesh = lot
		instance.material_override = materiau
		instance.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(instance)
		instances.append(instance)


# Regarder ce qu'il y a sous les pieds : trois pieds par pas de physique, et le corps.
func _physics_process(_delta: float) -> void:
	if not pret or get_tree().paused:
		return
	for i in 3:
		tour_de_garde = (tour_de_garde + 1) % CorpsVeuve.NOMBRE_DE_PATTES
		var ou := place_a_plat * (sens_de(tour_de_garde) * RAYON_PIEDS)
		hauteurs_sol[tour_de_garde] = _hauteur_de_l_obstacle(ou)
	var plus_haut := 0.0
	for ecart: Vector3 in [Vector3.ZERO, Vector3(1.6, 0.0, 0.0), Vector3(-1.6, 0.0, 0.0),
			Vector3(0.0, 0.0, 1.6), Vector3(0.0, 0.0, -1.6)]:
		plus_haut = maxf(plus_haut, _hauteur_de_l_obstacle(place_a_plat.origin + ecart))
	obstacle_dessous = plus_haut


func _hauteur_de_l_obstacle(ou: Vector3) -> float:
	var haut := Vector3(ou.x, place_a_plat.origin.y + OBSTACLE_MAX + 0.5, ou.z)
	var question := PhysicsRayQueryParameters3D.create(haut, haut + Vector3.DOWN * 3.4)
	var reponse := get_world_3d().direct_space_state.intersect_ray(question)
	if reponse.is_empty() or not Projectile.est_un_obstacle(reponse["collider"] as Node3D):
		return 0.0
	var hauteur := (reponse["position"] as Vector3).y - place_a_plat.origin.y
	return hauteur if hauteur <= OBSTACLE_MAX else 0.0


## La direction de la patte n° « i », dans le repère du corps (la tête vers +Z).
static func sens_de(i: int) -> Vector3:
	var a_droite := i < 6
	var angle := deg_to_rad(ANGLES[i] if a_droite else ANGLES[11 - i])
	# (En regardant vers +Z, la droite est -X.)
	return Vector3(sin(angle) * (-1.0 if a_droite else 1.0), 0.0, cos(angle))


# --- Ce que le corps demande --------------------------------------------------------------

## La patte se lève vers ce point : elle va frapper (« elan » : 0 → 1). À redemander à chaque pas,
## sinon elle redescend.
func menacer(i: int, point: Vector3, elan: float) -> void:
	modes[i] = Mode.MENACE
	buts[i] = point
	avancees[i] = elan
	rappels[i] = DUREE_MENACE


## La patte s'abat sur ce point, et y reste plantée.
func planter(i: int, point: Vector3) -> void:
	if modes[i] == Mode.FRAPPE or modes[i] == Mode.PLANTEE:
		return
	modes[i] = Mode.FRAPPE
	departs[i] = pieds[i]
	buts[i] = point
	avancees[i] = 0.0


## Toutes ensemble (minuit, ou elle retombe du plafond).
func planter_toutes(rayon: float) -> void:
	posture = Posture.AU_SOL
	for i in pieds.size():
		modes[i] = Mode.MARCHE
		planter(i, _au_sol(i, place_a_plat * (sens_de(i) * rayon)))


## Chaque patte repart marcher de là où elle est.
func reposer() -> void:
	for i in pieds.size():
		if modes[i] != Mode.MARCHE:
			modes[i] = Mode.MARCHE
			avancees[i] = -1.0


# --- La marche et le dessin ---------------------------------------------------------------

## À chaque image. « corps » : le corps tel qu'on le voit (penché, abaissé) ; « a_plat » : sa place
## au sol et sa direction ; « vitesse » (m/s) ; « taille » : elle rétrécit une fois vaincue.
func suivre(
	delta: float, corps: Transform3D, a_plat: Transform3D, vitesse: Vector3, taille: float
) -> void:
	place_a_plat = a_plat
	if not pret:
		pret = true
		for i in pieds.size():
			pieds[i] = a_plat * (sens_de(i) * RAYON_PIEDS)
	for i in pieds.size():
		if posture == Posture.AU_SOL:
			_bouger_le_pied(i, delta, corps, vitesse)
		else:
			pieds[i] = pieds[i].lerp(_place_en_l_air(i, corps), 1.0 - exp(-16.0 * delta))
			modes[i] = Mode.MARCHE
			avancees[i] = -1.0
		var dehors := 0.0
		if posture == Posture.LEVEES or posture == Posture.RECROQUEVILLEES:
			dehors = 1.0
		elif modes[i] == Mode.MENACE:
			dehors = avancees[i]
		plis[i] = lerpf(plis[i], dehors, 1.0 - exp(-22.0 * delta))
		_dessiner(i, corps, taille)
	visible = deploiement > 0.01 and not cachees


func _bouger_le_pied(i: int, delta: float, corps: Transform3D, vitesse: Vector3) -> void:
	match modes[i]:
		Mode.MENACE:
			rappels[i] -= delta
			if rappels[i] <= 0.0:
				modes[i] = Mode.MARCHE
				avancees[i] = -1.0
				return
			var hanche := corps * _hanche(i)
			var vers := buts[i] - hanche
			vers.y = 0.0
			var elan := avancees[i]
			var haut := hanche + vers.normalized() * (2.4 - 0.7 * elan) \
				+ Vector3.UP * (1.0 + 2.9 * elan)
			pieds[i] = pieds[i].lerp(haut, 1.0 - exp(-18.0 * delta))
			return
		Mode.FRAPPE:
			avancees[i] = minf(avancees[i] + delta / DUREE_FRAPPE, 1.0)
			pieds[i] = departs[i].lerp(buts[i], avancees[i] * avancees[i])
			if avancees[i] >= 1.0:
				modes[i] = Mode.PLANTEE
			return
		Mode.PLANTEE:
			pieds[i] = buts[i]
			return
	var maison := _au_sol(i, place_a_plat * (sens_de(i) * RAYON_PIEDS))
	if avancees[i] < 0.0:
		var ecart := pieds[i].distance_to(maison)
		if ecart < DISTANCE_DU_PAS or (_voisine_en_l_air(i) and ecart < DISTANCE_URGENTE):
			return
		avancees[i] = 0.0
		departs[i] = pieds[i]
	avancees[i] = minf(avancees[i] + delta / DUREE_DU_PAS, 1.0)
	var arrivee := maison + vitesse * 0.14
	var part := smoothstep(0.0, 1.0, avancees[i])
	pieds[i] = departs[i].lerp(arrivee, part) \
		+ Vector3.UP * sin(PI * avancees[i]) * HAUTEUR_DU_PAS
	if avancees[i] >= 1.0:
		avancees[i] = -1.0


func _au_sol(i: int, point: Vector3) -> Vector3:
	return Vector3(point.x, place_a_plat.origin.y + hauteurs_sol[i], point.z)


func _voisine_en_l_air(i: int) -> bool:
	var nombre := pieds.size()
	for autre: int in [(i + 1) % nombre, (i + nombre - 1) % nombre]:
		if modes[autre] == Mode.MARCHE and avancees[autre] >= 0.0:
			return true
	return false


# Les poses où les pieds ne touchent pas le sol : ils suivent le corps.
func _place_en_l_air(i: int, corps: Transform3D) -> Vector3:
	var sens := sens_de(i)
	match posture:
		Posture.AU_MUR:
			# À plat sur le mur, tout autour de l'horloge (jamais plus bas que le sol).
			var ou := corps * (sens * RAYON_PIEDS + Vector3.UP * 2.4)
			ou.y = maxf(ou.y, place_a_plat.origin.y + 0.05)
			return ou
		Posture.LEVEES:
			# Dressées tout autour d'elle, comme une couronne, prêtes à tomber.
			return corps * (sens * 4.4 + Vector3.UP * 5.6)
		Posture.RECROQUEVILLEES:
			return corps * (sens * 0.9 + Vector3.DOWN * 0.2)
	return corps * (sens * 4.0 + Vector3.DOWN * 0.6)


func _hanche(i: int) -> Vector3:
	return sens_de(i) * RAYON_HANCHES + Vector3.UP * HAUTEUR_HANCHES


# Les deux morceaux, entre la hanche et le pied : le genou est au-dessus.
func _dessiner(i: int, corps: Transform3D, taille: float) -> void:
	var hanche := corps * _hanche(i)
	var pied := pieds[i]
	if taille < 1.0:
		var centre := corps * Vector3(0.0, CorpsVeuve.HAUTEUR_MILIEU, 0.0)
		hanche = centre + (hanche - centre) * taille
		pied = centre + (pied - centre) * taille
	if deploiement < 1.0:
		pied = hanche.lerp(pied, maxf(deploiement, 0.05))
	var grandeur := taille * maxf(deploiement, 0.05)
	var cuisse := CUISSE * grandeur
	var patte := PATTE * grandeur
	var ligne := pied - hanche
	var distance := maxf(ligne.length(), 0.01)
	var sens := ligne / distance
	var utile := clampf(distance, absf(patte - cuisse) + 0.02, patte + cuisse - 0.02)
	var le_long := (cuisse * cuisse - patte * patte + utile * utile) / (2.0 * utile)
	var de_cote := sqrt(maxf(cuisse * cuisse - le_long * le_long, 0.0))
	var haut := (corps.basis * Vector3.UP.lerp(sens_de(i), plis[i])).normalized()
	var pli := haut - sens * haut.dot(sens)
	if pli.length() < 0.05:
		haut = (corps.basis * (sens_de(i) + Vector3.UP * 0.3)).normalized()
		pli = haut - sens * haut.dot(sens)
	pli = pli.normalized()
	var genou := hanche + sens * le_long + pli * de_cote
	_poser(0, i, hanche, genou, pli, CUISSE, grandeur)
	_poser(1, i, genou, pied, pli, PATTE, grandeur)


# Un morceau : sa forme part de son articulation et s'étend vers +Z, le dessus vers +Y.
func _poser(lot: int, i: int, depart: Vector3, arrivee: Vector3, haut: Vector3, longueur: float,
		grosseur: float) -> void:
	var vers := arrivee - depart
	var long := maxf(vers.length(), 0.001)
	var z := vers / long
	var y := (haut - z * haut.dot(z)).normalized()
	var x := y.cross(z)
	var base := Basis(x * grosseur, y * grosseur, z * (long / longueur))
	instances[lot].multimesh.set_instance_transform(i, Transform3D(base, depart))
