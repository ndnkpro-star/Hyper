# technique_harpon.gd
# Harpon de lame (étape 520, épée) : le héros LANCE son épée, retenue par une chaîne, droit devant
# lui jusqu'à 7 m. Le premier ennemi touché prend le coup et il est RAMENÉ jusqu'au héros ; puis
# l'épée revient dans sa main. Un boss debout est touché, mais ne bouge pas (étourdi, il vient).
# Les murs arrêtent l'épée.
# Étape 529 : le dernier ennemi que le héros vient de PROJETER avec son arme passe avant tous les
# autres, s'il est à portée : le héros se tourne vers lui, où qu'il soit, et la lame ne s'arrête pas
# sur ceux qui sont devant lui.
# Étape 540 : la chaîne part de la MAIN du héros (l'os de sa main droite) : son animation le fait
# se retourner et tirer la chaîne par-dessus son épaule.
class_name TechniqueHarpon
extends TechniqueEpee

enum Phase { ATTENTE, ALLER, RETOUR, FINI }

const HAUTEUR_LAME: float = 1.05
## L'ennemi ramené s'arrête à cette distance (m) du héros, de bord à bord.
const MARGE_ARRIVEE: float = 0.35
## Près du héros (moins que ces mètres), la lame rejoint peu à peu sa main.
const DISTANCE_RETOUR_EN_MAIN: float = 1.4

## Portée (m) et largeur (m, de chaque côté) de la lame.
@export var portee_lance: float = 7.0
@export var rayon_lame: float = 0.45
## La part du coup (phase active) passée à l'aller ; le reste, au retour.
@export var part_aller: float = 0.42
## Aide à la visée : il se tourne vers un ennemi dans ce cône (degrés).
@export var angle_visee: float = 80.0
## Combien de temps (s) il se souvient de l'ennemi qu'il a projeté.
@export var memoire_projection: float = 2.5

var phase: Phase = Phase.ATTENTE
var harpon: LameHarpon = null
var direction: Vector3 = Vector3.FORWARD
var parcouru: float = 0.0
var limite: float = 7.0
# L'ennemi que le héros vient de projeter (null : personne, le 1er touché est pris).
var proie: Ennemi = null
# Où en était la lame quand elle repart vers la main.
var depart_retour: float = 0.0
var part_retour: float = 0.0
# Le squelette du héros et l'os de sa main droite (-1 : pas de modèle, on prend un point fixe).
var squelette: Skeleton3D = null
var os_de_la_main: int = -1


func commencer() -> void:
	_viser()
	_chercher_la_main()


# Vers l'ennemi qu'il vient de projeter ; sinon, vers celui qui est devant lui.
func _viser() -> void:
	proie = _dernier_projete()
	var cible := proie if proie != null else ennemi_devant(portee_lance, angle_visee)
	if cible != null:
		tourner_vers(cible.global_position)


func _dernier_projete() -> Ennemi:
	var ennemi := ProjectionEnnemi.dernier_projete(joueur, memoire_projection)
	if ennemi == null:
		return null
	var vers := _au_sol(ennemi.global_position - joueur.global_position).length()
	return ennemi if vers <= portee_lance + Attaque.rayon_de(ennemi) else null


func frapper() -> void:
	_viser()
	direction = _au_sol(joueur.direction_regard()).normalized()
	limite = _distance_libre()
	harpon = LameHarpon.new()
	joueur.add_child(harpon)
	_montrer_l_epee(false)
	phase = Phase.ALLER
	_placer()


func _physics_process(_delta: float) -> void:
	if phase == Phase.ATTENTE or phase == Phase.FINI or combat.technique != self:
		return
	var part := 1.0
	if combat.etat == CombatJoueur.Etat.ACTIVE:
		part = combat._progression(attaque.duree_active)
	if phase == Phase.ALLER:
		var nouveau := minf(portee_lance * part / part_aller, limite)
		var touche := _ennemi_sur_la_lame(parcouru, nouveau)
		parcouru = nouveau
		if touche != null:
			_harponner(touche)
		elif parcouru >= limite or part >= part_aller:
			_revenir(part)
	elif phase == Phase.RETOUR:
		var retour := clampf((part - part_retour) / maxf(1.0 - part_retour, 0.01), 0.0, 1.0)
		parcouru = depart_retour * (1.0 - retour * retour)
		if retour >= 1.0:
			_finir()
			return
	_placer()


# Le 1er ennemi que la lame rencontre entre ces deux distances du héros.
func _ennemi_sur_la_lame(depuis: float, jusque: float) -> Ennemi:
	var meilleur: Ennemi = null
	var plus_pres := INF
	for ennemi in ennemis_autour(joueur.global_position, portee_lance + rayon_lame):
		# (La proie qu'il vient de projeter : la lame passe à côté des autres.)
		if is_instance_valid(proie) and proie.peut_etre_touche() and ennemi != proie:
			continue
		var vers := _au_sol(ennemi.global_position - joueur.global_position)
		var devant := vers.dot(direction)
		var de_cote := (vers - direction * devant).length()
		var rayon := Attaque.rayon_de(ennemi)
		if de_cote > rayon_lame + rayon or devant < -0.2:
			continue
		var bord := devant - rayon
		if bord <= jusque and devant + rayon >= minf(depuis, 0.3) and bord < plus_pres:
			plus_pres = bord
			meilleur = ennemi
	return meilleur


# Il est pris : le coup, puis la chaîne le tire jusqu'au héros.
func _harponner(ennemi: Ennemi) -> void:
	frapper_ennemi(ennemi, attaque, joueur.global_position)
	var part := combat._progression(attaque.duree_active)
	parcouru = _au_sol(ennemi.global_position - joueur.global_position).length()
	_revenir(part)
	if not is_instance_valid(ennemi) or ennemi.etat == Ennemi.Etat.MORT:
		return
	if not ProjectionEnnemi.peut_projeter(ennemi):
		var bloque := ProtectionEnnemi.est_protege(ennemi)
		ChiffreDegats.afficher_texte(ennemi, "Protégé" if bloque else "Trop lourd", couleur())
		return
	var place := ChocsPhysiques.rayon(ennemi) + ChocsPhysiques.rayon(joueur) + MARGE_ARRIVEE
	var chemin := parcouru - place
	if chemin <= 0.05:
		return
	# La vitesse qui le fait s'arrêter juste devant le héros (voir ProjectionEnnemi._commencer).
	var vitesse := sqrt(2.0 * Ennemi.FREINAGE_RECUL * chemin)
	vitesse /= maxf(1.0 - ennemi.resistance_recul, 0.05)
	var sens := _au_sol(joueur.global_position - ennemi.global_position).normalized()
	ennemi.repousser(sens * vitesse, joueur)


func _revenir(part: float) -> void:
	phase = Phase.RETOUR
	depart_retour = parcouru
	part_retour = part


func _placer() -> void:
	if not is_instance_valid(harpon):
		return
	var droite := direction.cross(Vector3.UP)
	var depart := joueur.global_position + Vector3.UP * HAUTEUR_LAME + droite * 0.28
	var main := _place_de_la_main(depart)
	# La lame vole droit devant lui ; tout près, elle part de sa main et y revient.
	depart = main.lerp(depart, clampf(parcouru / DISTANCE_RETOUR_EN_MAIN, 0.0, 1.0))
	var vrille := parcouru * 5.0
	harpon.placer(main, depart + direction * maxf(parcouru, 0.3), direction, vrille)


func _chercher_la_main() -> void:
	var modele := joueur.modele_anime
	if modele == null or modele.instance_modele == null:
		return
	for trouve in modele.instance_modele.find_children("*", "Skeleton3D", true, false):
		squelette = trouve as Skeleton3D
		os_de_la_main = squelette.find_bone(modele.description.os_main_droite)
		return


func _place_de_la_main(secours: Vector3) -> Vector3:
	if os_de_la_main < 0 or not is_instance_valid(squelette):
		return secours
	return squelette.global_transform * squelette.get_bone_global_pose(os_de_la_main).origin


# La distance (m) avant le 1er mur ou obstacle devant le héros.
func _distance_libre() -> float:
	var haut := Vector3.UP * 0.8
	var depart := joueur.global_position + haut
	var requete := PhysicsRayQueryParameters3D.create(depart, depart + direction * portee_lance)
	var exclus: Array[RID] = [joueur.get_rid()]
	for i in 8:
		requete.exclude = exclus
		var choc := get_world_3d().direct_space_state.intersect_ray(requete)
		if choc.is_empty():
			break
		if Projectile.est_un_obstacle(choc["collider"] as Node3D):
			return depart.distance_to(choc["position"] as Vector3)
		exclus.append(choc["rid"] as RID)
	return portee_lance


# L'épée n'est plus dans la main du héros pendant qu'elle vole.
func _montrer_l_epee(oui: bool) -> void:
	var modele := joueur.modele_anime if is_instance_valid(joueur) else null
	if modele != null:
		modele.montrer_objets(combat.arme.identifiant if oui else "")


func _finir() -> void:
	if phase == Phase.ATTENTE or phase == Phase.FINI:
		return
	phase = Phase.FINI
	if is_instance_valid(harpon):
		harpon.queue_free()
	harpon = null
	_montrer_l_epee(true)


func terminer() -> void:
	_finir()
