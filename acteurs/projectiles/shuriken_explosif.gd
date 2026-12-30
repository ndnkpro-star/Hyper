# shuriken_explosif.gd
# Un des DEUX shurikens du coup « Shuriken explosif » (arme de jet, refait à l'étape 563, demande du
# 25/12/2026). TechniqueDoubleShuriken les lance l'un après l'autre :
# - LE PREMIER va sur la cible, s'y plante un court instant, explose et la PROJETTE en arrière ;
# - LE SECOND passe au-dessus d'elle et se plante dans le SOL, derrière l'endroit où elle va se
#   trouver ; il explose 0,3 s après le premier (« Ecart Explosions ») et la projette VERS LE HÉROS.
# Les ennemis pris dans l'explosion sont projetés pareil (en arrière, puis vers le héros).
# Un boss debout ne bouge pas, comme avec tout ce qui projette (ProjectionEnnemi.peut_projeter).
# Le second attend le premier (« premier ») : c'est lui qui dit quand il a explosé.
# « extends Projectile » : il en reprend le vol, l'explosion et la fabrication des coups.
class_name ShurikenExplosif
extends Projectile

enum Phase { VOL, PLANTE, EXPLOSE }

# Le second ne met jamais moins de temps que ça (s) pour aller se planter : on doit le voir.
const VOL_MINIMUM: float = 0.12
# Il est dans le sol au moins ce temps (s) avant d'exploser.
const TEMPS_AU_SOL: float = 0.08
# Il vise le sol à cette distance (m) d'un mur, et il se plante à cette hauteur (m).
const MARGE_MUR: float = 0.3
const HAUTEUR_PLANTE: float = 0.24
# Hauteur (m) du rayon qui cherche les murs derrière la cible.
const HAUTEUR_RAYON: float = 0.6
# Le premier, une fois explosé, n'est plus qu'un chronomètre pour le second : au bout de ce temps
# (s) sans lui (le héros a été coupé entre les deux lancers), il s'en va.
const ATTENTE_MAX: float = 1.5
# Il tourne vers sa cible en vol, au plus de tant de degrés par seconde.
const VIRAGE: float = 140.0
# La cible du second est touchée même si elle déborde un peu (m) de l'explosion.
const MARGE_CIBLE: float = 1.2

## Temps (s) entre le moment où le premier se plante dans sa cible et son explosion.
@export var temps_plante: float = 0.15
## Temps (s) entre les deux explosions.
@export var ecart_explosions: float = 0.3
## Le second se plante à cette distance (m) derrière le corps de la cible.
@export var distance_derriere: float = 0.8
## La hauteur (m) de son vol en cloche.
@export var hauteur_cloche: float = 1.7
## Il ramène la cible devant le héros, à cette distance (m) de lui (de bord à bord), sans la
## projeter de plus de « Projection Max » m.
@export var distance_du_heros: float = 0.35
@export var projection_max: float = 9.0
## La taille du shuriken (1 = un shuriken normal) : gros, pour bien voir le second se planter.
@export var taille: float = 1.8

var phase: Phase = Phase.VOL
# L'ennemi visé, puis celui où il s'est planté (Variant : il peut disparaître à tout moment).
var cible: Variant = null
var decalage: Vector3 = Vector3.ZERO
# Le temps (s) passé dans la phase en cours.
var temps: float = 0.0
# Le second seulement : le premier shuriken, d'où il part et où il va (INF = pas encore calculé),
# son avancée (0 à 1).
var premier: ShurikenExplosif = null
var depart: Vector3 = Vector3.ZERO
var arrivee: Vector3 = Vector3.INF
var avancee: float = 0.0
var temps_de_vol: float = 0.0
# De combien (m) ce coup-ci projette (calculé pour chaque ennemi).
var _projection: float = 0.0


func _ready() -> void:
	super()
	# Retiré quand on change de salle, comme les pièges (voir partie.gd).
	add_to_group(&"pieges")
	if forme != null:
		forme.scale = Vector3.ONE * taille


# Remplace celle du Projectile.
func _physics_process(delta: float) -> void:
	_allumer_la_trainee()
	temps += delta
	if premier != null:
		_avancer_le_second(delta)
	else:
		_avancer_le_premier(delta)


# --- Le premier ---------------------------------------------------------------------------------

func _avancer_le_premier(delta: float) -> void:
	match phase:
		Phase.VOL:
			_faire_tourner_la_forme(delta)
			_virer_vers_la_cible(delta)
			var pas := attaque.vitesse_projectile * delta
			global_position += direction * pas + SolMouvant.vitesse_sous(global_position) * delta
			distance_parcourue += pas
			if distance_parcourue >= attaque.portee_projectile:
				_eclater()
		Phase.PLANTE:
			var ennemi := _ennemi_vise()
			if ennemi != null:
				global_position = ennemi.global_position + decalage
			_palpiter(temps / maxf(temps_plante, 0.01))
			if temps >= temps_plante:
				_eclater()
		Phase.EXPLOSE:
			if temps >= ATTENTE_MAX:
				queue_free()


# « Le premier va sur la cible » : il la suit un peu si elle marche.
func _virer_vers_la_cible(delta: float) -> void:
	var ennemi := _ennemi_vise()
	if ennemi == null:
		return
	var vers := _a_plat(ennemi.global_position - global_position)
	if vers.length() < 0.3 or vers.dot(direction) <= 0.0:
		return
	var angle := direction.signed_angle_to(vers.normalized(), Vector3.UP)
	var virage := deg_to_rad(VIRAGE) * delta
	direction = direction.rotated(Vector3.UP, clampf(angle, -virage, virage)).normalized()


# Remplace celle du Projectile : il se plante dans l'ennemi (il explosera un instant après) ; un
# mur le fait éclater tout de suite. Le second passe au-dessus de tout.
func _quand_un_corps_entre(corps: Node3D) -> void:
	if premier != null or phase != Phase.VOL or corps == source:
		return
	if _est_une_cible(corps):
		cible = corps
		decalage = global_position - corps.global_position
		_changer_phase(Phase.PLANTE)
	elif Projectile.est_un_obstacle(corps):
		cible = null
		MurGlace.ebrecher(corps, attaque)
		RempartDalle.ebrecher(corps, attaque, partie)
		MurPierre.ebrecher(corps, attaque, partie)
		CercleDeGlace.bloquer(corps)
		_eclater()


## Dans combien de temps (s) il explose (négatif : c'est fait depuis tant de secondes). Lu par le
## second, pour arriver à l'heure.
func temps_avant_l_explosion() -> float:
	if phase == Phase.EXPLOSE:
		return -temps
	if phase == Phase.PLANTE:
		return maxf(temps_plante - temps, 0.0)
	var reste := attaque.portee_projectile - distance_parcourue
	var ennemi := _ennemi_vise()
	if ennemi == null:
		return maxf(reste, 0.0) / attaque.vitesse_projectile
	var ecart := _a_plat(ennemi.global_position - global_position).length()
	ecart = maxf(ecart - ChocsPhysiques.rayon(ennemi), 0.0)
	return minf(ecart, maxf(reste, 0.0)) / attaque.vitesse_projectile + temps_plante


# --- Le second ----------------------------------------------------------------------------------

func _avancer_le_second(delta: float) -> void:
	# (Le premier disparaît avec la salle : le second aussi.)
	if not is_instance_valid(premier):
		_disparaitre()
		return
	var avant := premier.temps_avant_l_explosion() + ecart_explosions
	if phase == Phase.VOL:
		_voler_en_cloche(delta, avant)
	elif phase == Phase.PLANTE:
		_palpiter(1.0 - avant / maxf(ecart_explosions, 0.01))
	# (À la moitié d'un pas près : l'écart reste bien de 0,3 s.)
	if phase == Phase.PLANTE and avant <= delta * 0.5:
		cible = premier.cible
		_eclater()
		premier.queue_free()
		_disparaitre()


# Il monte, passe au-dessus de la cible et descend se planter derrière elle, à l'heure. Où, quand ?
# On refait le calcul à chaque pas : la cible bouge, et l'explosion du premier la projette.
func _voler_en_cloche(delta: float, avant_l_explosion: float) -> void:
	temps_de_vol += delta
	if forme != null:
		forme.rotate_object_local(Vector3.UP, deg_to_rad(rotation_forme) * delta)
	var voulue := _ou_se_planter()
	if not arrivee.is_finite():
		arrivee = voulue
	arrivee = arrivee.move_toward(voulue, 40.0 * delta)
	var reste := maxf(avant_l_explosion - TEMPS_AU_SOL, VOL_MINIMUM - temps_de_vol)
	avancee += (1.0 - avancee) * clampf(delta / maxf(reste, delta), 0.0, 1.0)
	var point := depart.lerp(arrivee, avancee)
	point.y += hauteur_cloche * 4.0 * avancee * (1.0 - avancee)
	global_position = point
	if avancee >= 0.999:
		_se_planter_dans_le_sol()


func _se_planter_dans_le_sol() -> void:
	_changer_phase(Phase.PLANTE)
	if trainee != null:
		trainee.emitting = false
	# Une lame dans le sol, un peu penché vers l'arrière.
	if forme != null:
		forme.rotation = Vector3(0.0, 0.0, 0.0)
		forme.rotate_object_local(Vector3.RIGHT, deg_to_rad(65.0))
	EffetPonctuel.creer(ChuteProjetee.SCENE_IMPACT, get_parent(),
		Vector3(global_position.x, 0.0, global_position.z), 0.35, ImpactChute.couleur_du_sol(self))


# Derrière la cible (vue du héros), là où elle sera au moment de la 2e explosion : plus loin que là
# où la 1re l'aura projetée, mais jamais dans un mur.
func _ou_se_planter() -> Vector3:
	var ennemi := premier._ennemi_vise()
	var heros := (source as Node3D).global_position if is_instance_valid(source) else depart
	if ennemi == null or ennemi.etat == Ennemi.Etat.MORT:
		if arrivee.is_finite():
			return arrivee
		# Personne : il se plante juste après l'endroit où le premier éclate.
		var bout := premier.attaque.portee_projectile - premier.distance_parcourue
		if premier.phase != Phase.VOL:
			bout = 0.0
		var point := premier.global_position
		return _au_ras_du_sol(point, premier.direction, maxf(bout, 0.0) + distance_derriere)
	var sens := _a_plat(ennemi.global_position - heros)
	sens = sens.normalized() if sens.length() > 0.1 else premier.direction
	var loin := _deplacement_a_venir(ennemi) + ChocsPhysiques.rayon(ennemi) + distance_derriere
	return _au_ras_du_sol(ennemi.global_position, sens, loin)


# De combien (m) la cible va encore reculer avant la 2e explosion.
func _deplacement_a_venir(ennemi: Ennemi) -> float:
	var reste := premier.temps_avant_l_explosion()
	var duree := ecart_explosions
	# Projetée pour de bon (un pas après l'explosion) : sa vraie vitesse.
	var vitesse := ennemi.recul.length()
	if reste < -0.03:
		duree = maxf(ecart_explosions + reste, 0.0)
	elif ProjectionEnnemi.peut_projeter(ennemi):
		vitesse = sqrt(2.0 * Ennemi.FREINAGE_RECUL * attaque.projection)
		if not ennemi is Boss:
			vitesse *= 1.0 - ennemi.resistance_recul
	else:
		vitesse = 0.0
	duree = minf(duree, vitesse / Ennemi.FREINAGE_RECUL)
	return vitesse * duree - Ennemi.FREINAGE_RECUL * duree * duree / 2.0


# Le point du sol à « loin » m dans ce sens, ou un peu avant le 1er mur.
func _au_ras_du_sol(point: Vector3, sens: Vector3, loin: float) -> Vector3:
	var origine := Vector3(point.x, HAUTEUR_RAYON, point.z)
	var requete := PhysicsRayQueryParameters3D.create(origine, origine + sens * loin)
	var exclus: Array[RID] = []
	for i in 8:
		requete.exclude = exclus
		var choc := get_world_3d().direct_space_state.intersect_ray(requete)
		if choc.is_empty():
			break
		if Projectile.est_un_obstacle(choc["collider"] as Node3D):
			loin = maxf(origine.distance_to(choc["position"]) - MARGE_MUR, 0.0)
			break
		exclus.append(choc["rid"])
	var arrive := origine + sens * loin
	return Vector3(arrive.x, HAUTEUR_PLANTE, arrive.z)


# --- Les explosions -----------------------------------------------------------------------------

func _eclater() -> void:
	a_touche = true
	_changer_phase(Phase.EXPLOSE)
	_exploser()
	_apres_impact(null)
	# Le premier reste, caché, pour dire l'heure au second.
	visible = false
	remove_from_group(GROUPE)


# Remplace celle du Projectile : le premier pousse loin du héros, le second ramène vers lui (le plus
# près possible, sans lui rentrer dedans), où que soit l'explosion.
func _exploser() -> void:
	var heros := (source as Node3D).global_position if is_instance_valid(source) else depart
	for noeud in _cibles_possibles():
		var ennemi := noeud as Node3D
		if ennemi == null or not _est_une_cible(ennemi) or not ennemi.has_method("recevoir_coup"):
			continue
		var portee := attaque.rayon_explosion + Attaque.rayon_de(ennemi)
		if premier != null and is_same(ennemi, cible):
			portee += MARGE_CIBLE
		if _a_plat(ennemi.global_position - global_position).length() > portee:
			continue
		var loin := _a_plat(ennemi.global_position - heros)
		if premier == null:
			_projection = attaque.projection
			_toucher(ennemi, loin if loin.length() > 0.1 else direction)
		else:
			_projection = _jusqu_au_heros(ennemi, loin.length())
			_toucher(ennemi, -loin)
	_afficher_explosion()


# De combien (m) le ramener pour qu'il s'arrête juste devant le héros.
func _jusqu_au_heros(ennemi: Node3D, distance: float) -> float:
	var rayon_heros := ChocsPhysiques.rayon(source) if is_instance_valid(source) else 0.4
	var arret := ChocsPhysiques.rayon(ennemi) + rayon_heros + distance_du_heros
	var reste := minf(distance - arret, projection_max)
	return reste if reste > 0.2 else 0.0


func _creer_coup(sens: Vector3) -> Coup:
	var coup := super(sens)
	coup.projection = _projection
	return coup


# --- Outils -------------------------------------------------------------------------------------

func _changer_phase(nouvelle: Phase) -> void:
	phase = nouvelle
	temps = 0.0


# Planté, il gonfle et palpite de plus en plus vite avant d'éclater.
func _palpiter(part: float) -> void:
	if forme != null:
		var force := clampf(part, 0.0, 1.0)
		var gonfle := 1.0 + 0.35 * force + 0.15 * sin(temps * 70.0) * force
		forme.scale = Vector3.ONE * taille * gonfle


func _ennemi_vise() -> Ennemi:
	return cible as Ennemi if is_instance_valid(cible) else null


static func _a_plat(ecart: Vector3) -> Vector3:
	return Vector3(ecart.x, 0.0, ecart.z)
